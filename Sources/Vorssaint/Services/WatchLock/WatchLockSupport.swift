// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// When the lock watches for the Apple Watch, by where the Mac's power comes
/// from.
enum WatchLockPower: String, CaseIterable {
    case always, battery, external

    static func sanitized(_ rawValue: String?) -> WatchLockPower {
        rawValue.flatMap(WatchLockPower.init) ?? .always
    }

    /// `onBattery` is nil on a Mac without a battery, where there is nothing
    /// to choose between.
    func allows(onBattery: Bool?) -> Bool {
        guard let onBattery else { return true }
        switch self {
        case .always: return true
        case .battery: return onBattery
        case .external: return !onBattery
        }
    }
}

/// How far the watch may go, as the weakest signal that still counts as near.
/// Walls and the body weaken a signal as distance does, so these are rough
/// steps and not metres.
enum WatchLockDistance: String, CaseIterable {
    case near, medium, far

    static func sanitized(_ rawValue: String?) -> WatchLockDistance {
        rawValue.flatMap(WatchLockDistance.init) ?? .medium
    }

    var weakestSignal: Int {
        switch self {
        case .near: return -65
        case .medium: return -75
        case .far: return -85
        }
    }
}

enum WatchLockSupport {
    /// Seconds. A watch beside the Mac can stay silent for more than six, so
    /// anything shorter would lock in front of its owner.
    static let delays = [15, 30, 60, 120, 300]
    static let defaultDelay = 30

    static func sanitizedDelay(_ seconds: Int) -> Int {
        delays.contains(seconds) ? seconds : defaultDelay
    }

    /// Whether an advertisement can come from an Apple Watch: Apple's company
    /// identifier followed by the Nearby Info message its devices send.
    static func isAppleNearbyInfo(_ manufacturerData: Data?) -> Bool {
        manufacturerData?.starts(with: [0x4C, 0x00, 0x10]) == true
    }

    static func isWatchModel(_ model: String) -> Bool { model.hasPrefix("Watch") }
}

/// Decides when the watch has been away long enough. It locks only after
/// having seen the watch near since the last reset, so a watch left at home or
/// a flat one never locks a Mac again right after it was unlocked.
struct WatchProximity {
    private static let window: TimeInterval = 10
    private var recent: [(signal: Int, time: TimeInterval)] = []
    private var lastNear: TimeInterval?

    /// The middle of the last three signals counts, so neither one weak nor
    /// one strong reading decides alone. Signals from before a silence say
    /// nothing about now, so with fewer left the weaker one counts.
    mutating func observe(signal: Int, at time: TimeInterval, weakest: Int) {
        // Core Bluetooth reports 127 when it has no reading.
        guard signal < 0 else { return }
        recent = (recent + [(signal, time)]).suffix(3).filter { time - $0.time <= Self.window }
        guard recent.count == 3 || lastNear != nil else { return }
        if recent.map(\.signal).sorted()[(recent.count - 1) / 2] >= weakest { lastNear = time }
    }

    /// The moment to lock unless the watch is seen near before it; nil while
    /// it has not been near yet.
    func deadline(delay: TimeInterval) -> TimeInterval? { lastNear.map { $0 + delay } }

    mutating func reset() { self = WatchProximity() }
}
