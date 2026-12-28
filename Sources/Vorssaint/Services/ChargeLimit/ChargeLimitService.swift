// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import Combine
import Foundation

/// Keeps the battery at the percentage the user picked.
///
/// macOS holds the limit; the app only hands it over through the protected
/// helper it shares with Fan Control, then checks it again on launch and wake.
/// The limit therefore stays while the app is closed, and is released when the
/// switch goes off, the feature is uninstalled or the app is removed.
final class ChargeLimitService: ObservableObject {
    static let shared = ChargeLimitService()

    static let isSupported = PowerSampler.hasInternalBattery
        && ChargeLimitPolicy.supportsSystem(
            majorVersion: ProcessInfo.processInfo.operatingSystemVersion.majorVersion)

    @Published private(set) var status: ChargeLimitStatus?
    @Published private(set) var failed = false

    private let helper = FanControlService.shared
    private var observers: [(NotificationCenter, NSObjectProtocol)] = []
    private var helperReady: AnyCancellable?
    private var pendingChange: DispatchWorkItem?
    private var requestGeneration = 0

    private init() {}

    private static var wantedLimit: Int? {
        let defaults = UserDefaults.standard
        guard AppFeature.chargeLimit.isAvailable,
              defaults.bool(forKey: DefaultsKey.chargeLimitEnabled) else { return nil }
        return ChargeLimitPolicy.sanitized(defaults.integer(forKey: DefaultsKey.chargeLimitPercent))
    }

    private static var owesRelease: Bool {
        UserDefaults.standard.bool(forKey: DefaultsKey.chargeLimitApplied)
    }

    /// The shared helper must stay registered while a limit is wanted, or
    /// while one is still to be released.
    static var needsHelper: Bool { AppFeature.chargeLimit.isAvailable || owesRelease }

    /// An uninstalled feature is never synced at launch, so a release that
    /// failed back then is retried from here.
    static func recoverIfNeeded() {
        if !AppFeature.chargeLimit.isAvailable, owesRelease { shared.syncWithPreferences() }
    }

    func syncWithPreferences() {
        guard Self.isSupported else { return }
        if Self.wantedLimit != nil || Self.owesRelease {
            startObserving()
            reconcile()
        } else {
            stopObserving()
            leaveHelperIfUnused()
        }
    }

    /// The switch in Settings. Asking for the helper only happens here, on
    /// the user's own action.
    func enabledDidChange() {
        failed = false
        if Self.wantedLimit != nil, helper.accessState != .enabled { helper.authorize() }
        syncWithPreferences()
    }

    /// Dragging the slider passes through many values; only where it rests counts.
    func percentDidChange() {
        pendingChange?.cancel()
        let change = DispatchWorkItem { [weak self] in
            guard let limit = Self.wantedLimit else { return }
            self?.request(limit)
        }
        pendingChange = change
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: change)
    }

    /// Reads what macOS holds and only then changes it if it must.
    func reconcile() {
        send({ $0.chargeLimitStatus(withReply: $1) }) { status in
            if let limit = Self.wantedLimit {
                if status.error == nil, ChargeLimitPolicy.needsApply(limit: limit, status: status) {
                    self.request(limit)
                }
            } else if Self.owesRelease {
                self.request(nil)
            }
        }
    }

    private func request(_ limit: Int?) {
        // Recorded first: a limit whose answer got lost must still be released.
        if limit != nil { UserDefaults.standard.set(true, forKey: DefaultsKey.chargeLimitApplied) }
        send({ $0.setChargeLimit(limit ?? 0, withReply: $1) }) { status in
            guard limit == nil, status.error == nil else { return }
            UserDefaults.standard.removeObject(forKey: DefaultsKey.chargeLimitApplied)
            // The switch may have come back on while this was under way.
            self.syncWithPreferences()
        }
    }

    private func leaveHelperIfUnused() {
        guard !Self.needsHelper, !AppFeature.fanControl.isAvailable else { return }
        helper.syncWithPreferences()
    }

    // MARK: - Helper

    private func send(_ operation: (FanControlXPCProtocol, @escaping (Data) -> Void) -> Void,
                      completion: @escaping (ChargeLimitStatus) -> Void) {
        // While it is not ready, the observer below comes back here.
        guard helper.prepareForChargeLimit() else { return }
        requestGeneration += 1
        let generation = requestGeneration
        let connection = FanControlService.makeConnection()
        connection.activate()
        let finish: (ChargeLimitStatus?) -> Void = { status in
            DispatchQueue.main.async {
                connection.invalidate()
                guard generation == self.requestGeneration else { return }
                self.requestGeneration += 1
                self.status = status
                self.failed = status == nil || status?.error != nil
                if let status { completion(status) }
            }
        }
        guard let proxy = connection.remoteObjectProxyWithErrorHandler({ _ in finish(nil) })
                as? FanControlXPCProtocol else {
            finish(nil)
            return
        }
        operation(proxy) { finish(ChargeLimitPolicy.decode($0)) }
    }

    /// Releases the limit before the app is removed, from a background queue.
    static func releaseForRemoval() -> Bool {
        guard owesRelease else { return true }
        let connection = FanControlService.makeConnection()
        connection.activate()
        defer { connection.invalidate() }
        let semaphore = DispatchSemaphore(value: 0)
        let lock = NSLock()
        var released = false
        let proxy = connection.remoteObjectProxyWithErrorHandler { _ in semaphore.signal() }
            as? FanControlXPCProtocol
        guard let proxy else { return false }
        proxy.setChargeLimit(0) { data in
            lock.withLock {
                if let status = ChargeLimitPolicy.decode(data) { released = status.error == nil }
            }
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 20)
        guard lock.withLock({ released }) else { return false }
        UserDefaults.standard.removeObject(forKey: DefaultsKey.chargeLimitApplied)
        return true
    }

    // MARK: - System state

    private func startObserving() {
        guard observers.isEmpty else { return }
        let workspace = NSWorkspace.shared.notificationCenter
        // Coming back from System Settings is when an approval arrives.
        let events = [(workspace, NSWorkspace.didWakeNotification),
                      (NotificationCenter.default, NSApplication.didBecomeActiveNotification)]
        observers = events.map { center, name in
            (center, center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.reconcile()
            })
        }
        helperReady = helper.$isWorking.removeDuplicates().dropFirst().filter { !$0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                // A refused swap ends here too. Asking again at once would repeat
                // it without end; the next wake or activation does.
                guard !FanControlService.helperAwaitsRegistration else { return }
                self?.reconcile()
            }
    }

    private func stopObserving() {
        pendingChange?.cancel()
        for (center, observer) in observers { center.removeObserver(observer) }
        observers = []
        helperReady = nil
        status = nil
    }
}
