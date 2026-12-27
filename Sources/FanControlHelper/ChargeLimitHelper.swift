// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Darwin
import Foundation
import IOKit.ps
import notify
import os

/// The macOS smart charging agent, reached through its private client.
///
/// Its own setter raises anything under 80 to 80, so the exact limit goes
/// through the agent's preferences, which belong to root. macOS then holds the
/// limit by itself, with the helper gone and while the Mac sleeps.
private final class SmartChargingAgent: ChargeLimitSystem {
    private typealias ReadLimit = @convention(c) (NSObject, Selector, UnsafeMutableRawPointer?) -> UInt8
    private typealias ReadEnabled = @convention(c) (NSObject, Selector, UnsafeMutableRawPointer?) -> UInt64
    private typealias Switch = @convention(c) (NSObject, Selector, UnsafeMutableRawPointer?) -> Bool
    private typealias IsSupported = @convention(c) (NSObject, Selector) -> Bool

    private static let framework = "/System/Library/PrivateFrameworks/PowerUI.framework/PowerUI"
    private static let domain = "com.apple.smartcharging.topoffprotection" as CFString
    private static let stateKey = "MCLFeatureState" as CFString
    private static let limitKey = "mclLimitValue" as CFString

    private let client: NSObject
    private let readLimit: (Selector, ReadLimit)
    private let readEnabled: (Selector, ReadEnabled)
    private let enable: (Selector, Switch)
    private let disable: (Selector, Switch)

    /// Nil when this macOS lacks the client or shaped its calls differently.
    init?() {
        let version = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
        guard ChargeLimitPolicy.supportsSystem(majorVersion: version),
              dlopen(Self.framework, RTLD_NOW) != nil,
              let type = NSClassFromString("PowerUISmartChargeClient") as? NSObject.Type,
              let client = Self.makeClient(type),
              let supported = Self.method(type, "isMCLSupported", "B@:", as: IsSupported.self),
              supported.1(client, supported.0),
              let readLimit = Self.method(type, "getMCLLimitWithError:", "C@:^@", as: ReadLimit.self),
              let readEnabled = Self.method(type, "isMCLCurrentlyEnabled:", "Q@:^@", as: ReadEnabled.self),
              let enable = Self.method(type, "enableMCL:", "B@:^@", as: Switch.self),
              let disable = Self.method(type, "disableMCL:", "B@:^@", as: Switch.self) else { return nil }
        self.client = client
        self.readLimit = readLimit
        self.readEnabled = readEnabled
        self.enable = enable
        self.disable = disable
    }

    private static func makeClient(_ type: NSObject.Type) -> NSObject? {
        let initializer = NSSelectorFromString("initWithClientName:")
        guard type.instancesRespond(to: initializer),
              let allocated = (type as AnyObject).perform(NSSelectorFromString("alloc"))?
                .takeUnretainedValue() as? NSObject else { return nil }
        return allocated.perform(initializer, with: "Vorssaint" as NSString)?
            .takeUnretainedValue() as? NSObject
    }

    /// A method whose signature, stripped of its stack offsets, is the known one.
    private static func method<T>(_ type: AnyClass, _ name: String, _ signature: String,
                                  as _: T.Type) -> (Selector, T)? {
        let selector = NSSelectorFromString(name)
        guard let method = class_getInstanceMethod(type, selector),
              let encoding = method_getTypeEncoding(method),
              String(cString: encoding).filter({ !$0.isNumber }) == signature else { return nil }
        return (selector, unsafeBitCast(method_getImplementation(method), to: T.self))
    }

    /// Runs a call that reports failure through a trailing `NSError **`.
    private func call<T>(_ body: (UnsafeMutableRawPointer) -> T) throws -> T {
        var error: Unmanaged<NSError>?
        let result = withUnsafeMutablePointer(to: &error) { body(UnsafeMutableRawPointer($0)) }
        if error != nil { throw ChargeLimitErrorCode.unreadableState }
        return result
    }

    func agentLimit() throws -> Int? {
        guard try call({ readEnabled.1(client, readEnabled.0, $0) }) != 0 else { return nil }
        return Int(try call { readLimit.1(client, readLimit.0, $0) })
    }

    func enableAgent() throws {
        guard try call({ enable.1(client, enable.0, $0) }) else { throw ChargeLimitErrorCode.notConfirmed }
    }

    func disableAgent() throws {
        guard try call({ disable.1(client, disable.0, $0) }) else { throw ChargeLimitErrorCode.notConfirmed }
    }

    func savedState() throws -> ChargeLimitSavedState {
        guard synchronize() else { throw ChargeLimitErrorCode.unreadableState }
        let state = CFPreferencesCopyValue(Self.stateKey, Self.domain,
                                           kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        let limit = CFPreferencesCopyValue(Self.limitKey, Self.domain,
                                           kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        switch (state as? Int, limit as? Int) {
        case (nil, _) where state == nil: return .off
        case (0?, _): return .off
        case (1?, let limit?) where (1...100).contains(limit): return .limited(limit)
        case (2?, _): return .chargingToFull
        // A layout this version does not know is never written over.
        default: throw ChargeLimitErrorCode.unreadableState
        }
    }

    func save(limit: Int) throws {
        CFPreferencesSetValue(Self.stateKey, 1 as CFNumber, Self.domain,
                              kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        CFPreferencesSetValue(Self.limitKey, limit as CFNumber, Self.domain,
                              kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        guard synchronize(),
              notify_post("com.apple.smartcharging.defaultschanged") == NOTIFY_STATUS_OK else {
            throw ChargeLimitErrorCode.notConfirmed
        }
    }

    func waitForAgent() { Thread.sleep(forTimeInterval: 0.1) }

    private func synchronize() -> Bool {
        CFPreferencesSynchronize(Self.domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    }
}

/// Answers the app's charge limit calls on a queue of its own, so a slow
/// answer from macOS never holds up the fan watchdog.
final class ChargeLimitHelper {
    private let queue = DispatchQueue(label: "com.vorssaint.charge-limit.helper")
    private let log = Logger(subsystem: FanControlIdentifiers.helperID, category: "ChargeLimit")
    private lazy var agent = SmartChargingAgent()

    func status(reply: @escaping (Data) -> Void) {
        queue.async { reply(ChargeLimitPolicy.encode(self.read(after: { _ in }))) }
    }

    /// Zero releases the limit.
    func setLimit(_ limit: Int, reply: @escaping (Data) -> Void) {
        queue.async {
            reply(ChargeLimitPolicy.encode(self.read { controller in
                if limit == 0 { try controller.release() } else { try controller.apply(limit) }
                self.log.notice("Charge limit set to \(limit, privacy: .public)")
            }))
        }
    }

    private func read(after change: (ChargeLimitController) throws -> Void) -> ChargeLimitStatus {
        var status = ChargeLimitStatus()
        status.adapterConnected = IOPSCopyExternalPowerAdapterDetails()?.takeRetainedValue() != nil
        guard let agent else {
            status.error = .unsupportedSystem
            return status
        }
        let controller = ChargeLimitController(system: agent)
        do {
            try change(controller)
        } catch {
            log.error("Charge limit change failed: \(String(describing: error), privacy: .public)")
            status.error = error as? ChargeLimitErrorCode ?? .notConfirmed
        }
        do {
            status.limit = try controller.currentLimit()
            status.isChargingToFull = try agent.savedState() == .chargingToFull || Self.overridesLimit
        } catch {
            status.error = status.error ?? .unreadableState
        }
        return status
    }

    /// macOS charges to full now and then to keep its battery reading right.
    private static var overridesLimit: Bool {
        var token: Int32 = 0
        guard notify_register_check("com.apple.system.powersources.chargingtofulloverride",
                                    &token) == NOTIFY_STATUS_OK else { return false }
        defer { notify_cancel(token) }
        var state: UInt64 = 0
        return notify_get_state(token, &state) == NOTIFY_STATUS_OK && state != 0
    }
}
