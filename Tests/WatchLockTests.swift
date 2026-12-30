// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

enum WatchLockTests {
    static func run(_ suite: TestSuite) {
        proximity(suite)
        choices(suite)
        strings(suite)
    }

    private static func proximity(_ suite: TestSuite) {
        func deadline(_ signals: [(Int, TimeInterval)]) -> TimeInterval? {
            var proximity = WatchProximity()
            for (signal, time) in signals { proximity.observe(signal: signal, at: time, weakest: -75) }
            return proximity.deadline(delay: 30)
        }
        suite.expect(deadline([]) == nil, "a watch never heard never locks the Mac")
        suite.expect(deadline([(-90, 1), (-92, 2), (-88, 3), (-91, 4)]) == nil,
                     "a watch that was only ever far, such as one left in another room, never locks the Mac")
        suite.expect(deadline([(-40, 1), (-41, 2), (-42, 3)]) == 33,
                     "a near watch that falls silent locks the Mac one delay after it was last heard")
        suite.expect(deadline([(-40, 1), (-41, 2), (-42, 3), (-88, 4), (-90, 5), (-89, 9)]) == 34,
                     "a watch that turned weak keeps the countdown it started")
        suite.expect(deadline([(-40, 1), (-41, 2), (-42, 3), (-88, 4), (-41, 5), (-90, 6), (-40, 7)]) == 37,
                     "single weak signals beside the Mac never start the countdown")
        suite.expect(deadline([(-40, 1), (-41, 2), (-42, 3), (-88, 4), (-90, 5), (-60, 6), (-91, 7)]) == 34,
                     "one strong signal from afar does not postpone the lock")
        suite.expect(deadline([(-40, 1), (-41, 2), (-42, 3), (-88, 4), (-90, 5), (-50, 6), (-48, 7)]) == 37,
                     "coming back in time postpones the lock")
        suite.expect(deadline([(-40, 1), (-41, 2), (-42, 3), (-88, 20)]) == 33,
                     "the first weak signal after a silence does not restart the countdown")
        suite.expect(deadline([(-40, 1), (-41, 2), (-42, 3), (-43, 20)]) == 50,
                     "a near signal after a silence restarts it")
        suite.expect(deadline([(127, 1), (127, 2), (127, 3)]) == nil, "missing readings are not a near watch")

        var unlocked = WatchProximity()
        for time in 1...3 { unlocked.observe(signal: -40, at: TimeInterval(time), weakest: -75) }
        unlocked.reset()
        unlocked.observe(signal: -40, at: 9, weakest: -75)
        suite.expect(unlocked.deadline(delay: 30) == nil,
                     "after an unlock the watch has to be near again before the Mac can lock")
    }

    private static func choices(_ suite: TestSuite) {
        suite.expect(WatchLockPower.allCases.map { $0.allows(onBattery: true) } == [true, true, false]
                        && WatchLockPower.allCases.map { $0.allows(onBattery: false) } == [true, false, true],
                     "the power choice limits the lock to battery or to external power")
        suite.expect(WatchLockPower.allCases.allSatisfy { $0.allows(onBattery: nil) },
                     "a Mac without a battery ignores a power choice it does not show")
        suite.expect(WatchLockPower.sanitized("x") == .always && WatchLockDistance.sanitized(nil) == .medium
                        && WatchLockSupport.sanitizedDelay(1) == WatchLockSupport.defaultDelay
                        && WatchLockSupport.sanitizedDelay(120) == 120,
                     "unknown saved choices fall back to the defaults")
        suite.expect(WatchLockDistance.near.weakestSignal > WatchLockDistance.medium.weakestSignal
                        && WatchLockDistance.medium.weakestSignal > WatchLockDistance.far.weakestSignal,
                     "a longer distance accepts a weaker signal")
        suite.expect(WatchLockSupport.isAppleNearbyInfo(Data([0x4C, 0x00, 0x10, 0x05, 0x01]))
                        && !WatchLockSupport.isAppleNearbyInfo(Data([0x4C, 0x00, 0x12, 0x02]))
                        && !WatchLockSupport.isAppleNearbyInfo(nil),
                     "Find My tags and other brands are never asked for their model")
        suite.expect(WatchLockSupport.isWatchModel("Watch6,11") && !WatchLockSupport.isWatchModel("iPhone15,4"),
                     "only an Apple Watch is offered, never an iPhone")

        let defaults = Defaults.registeredDefaults
        suite.expect(defaults[DefaultsKey.watchLockEnabled] as? Bool == false
                        && defaults[DefaultsKey.watchLockPower] as? String == WatchLockPower.always.rawValue
                        && !AppFeature.watchLock.installedByDefault,
                     "the Apple Watch lock is opt-in")
        let exported = SettingsBackupSupport.exportKeys()
        suite.expect(exported.contains(DefaultsKey.watchLockDelay) && exported.contains(DefaultsKey.watchLockPower)
                        && !exported.contains(DefaultsKey.watchLockDeviceID)
                        && !exported.contains(DefaultsKey.watchLockDeviceName),
                     "a backup carries the choices but not the watch, which another Mac knows by another id")
    }

    private static func strings(_ suite: TestSuite) {
        for language in AppLanguage.allCases {
            let strings = FeatureStrings.watchLock(language)
            let texts = Mirror(reflecting: strings).children.compactMap { $0.value as? String }
            suite.expect(texts.count == 21 && texts.allSatisfy { !$0.isEmpty },
                         "\(language.rawValue) has every Apple Watch lock text")
            suite.expect(String(format: strings.signalFormat, -42).contains("-42"),
                         "\(language.rawValue) shows the signal")
        }
    }
}
