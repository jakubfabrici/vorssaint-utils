// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Runs the production limit sequence against a double of the macOS agent;
/// nothing here touches this Mac's charging.
enum ChargeLimitTests {
    final class Agent: ChargeLimitSystem {
        var limit: Int?
        var saved = ChargeLimitSavedState.off
        /// Waits until a saved limit reaches the agent; nil never does.
        var loadDelay: Int? = 0
        var calls: [String] = []
        private var pending: Int?

        func agentLimit() throws -> Int? { limit }
        func savedState() throws -> ChargeLimitSavedState { saved }
        func enableAgent() throws { calls.append("enable"); limit = 80; saved = .limited(80) }
        func disableAgent() throws { calls.append("disable"); limit = nil; saved = .off }
        func save(limit new: Int) throws {
            calls.append("save \(new)")
            saved = .limited(new)
            pending = new
            load()
        }
        func waitForAgent() {
            calls.append("wait")
            loadDelay = loadDelay.map { $0 - 1 }
            load()
        }
        private func load() {
            if let delay = loadDelay, delay <= 0, let pending { limit = pending }
        }
    }

    private static func error(_ body: () throws -> Void) -> ChargeLimitErrorCode? {
        do { try body(); return nil } catch { return error as? ChargeLimitErrorCode }
    }

    static func run(_ suite: TestSuite) {
        for limit in [10, 60, 73, 99] {
            let agent = Agent()
            let failure = error { try ChargeLimitController(system: agent).apply(limit) }
            suite.expect(failure == nil && agent.limit == limit && agent.calls == ["enable", "save \(limit)"],
                         "any percentage in range reaches macOS exactly (\(limit)), found \(agent.calls)")
        }

        let running = Agent()
        running.limit = 80
        running.saved = .limited(80)
        running.loadDelay = 2
        suite.expect(error { try ChargeLimitController(system: running).apply(60) } == nil
                        && running.calls == ["save 60", "wait", "wait"],
                     "a running agent is not restarted and gets time to load the limit")
        running.calls = []
        suite.expect(error { try ChargeLimitController(system: running).apply(60) } == nil && running.calls.isEmpty,
                     "a limit macOS already holds is not written again")

        let deaf = Agent()
        deaf.loadDelay = nil
        suite.expect(error { try ChargeLimitController(system: deaf).apply(60) } == .notConfirmed,
                     "a limit the agent never loads is reported, not assumed")
        for limit in [0, 9, 100, -1, 1_000] {
            let agent = Agent()
            suite.expect(error { try ChargeLimitController(system: agent).apply(limit) } == .invalidLimit
                            && agent.calls.isEmpty,
                         "a limit out of range never reaches macOS (\(limit))")
        }

        suite.expect(error { try ChargeLimitController(system: running).release() } == nil
                        && running.limit == nil && running.saved == .off,
                     "releasing leaves no limit behind")
        let leftover = Agent()
        leftover.saved = .limited(60)
        suite.expect(error { try ChargeLimitController(system: leftover).release() } == nil
                        && leftover.calls == ["enable", "disable"] && leftover.saved == .off,
                     "a saved limit is cleared even when the agent is off")
        let untouched = Agent()
        suite.expect(error { try ChargeLimitController(system: untouched).release() } == nil
                        && untouched.calls.isEmpty,
                     "releasing nothing changes nothing")

        suite.expect(ChargeLimitPolicy.needsApply(limit: 60, status: .init(limit: 80))
                        && ChargeLimitPolicy.needsApply(limit: 60, status: .init())
                        && !ChargeLimitPolicy.needsApply(limit: 60, status: .init(limit: 60)),
                     "launch and wake only repair a limit that differs")
        suite.expect(!ChargeLimitPolicy.needsApply(limit: 60, status: .init(isChargingToFull: true, adapterConnected: true))
                        && ChargeLimitPolicy.needsApply(limit: 60, status: .init(isChargingToFull: true)),
                     "a requested full charge finishes while plugged in, then the limit returns")
        suite.expect(ChargeLimitPolicy.sanitized(0) == 10 && ChargeLimitPolicy.sanitized(100) == 99
                        && ChargeLimitPolicy.sanitized(60) == 60,
                     "a stored percentage stays in range")
        suite.expect(ChargeLimitPolicy.supportsSystem(majorVersion: 27)
                        && !ChargeLimitPolicy.supportsSystem(majorVersion: 26)
                        && !ChargeLimitPolicy.supportsSystem(majorVersion: 28),
                     "private settings are only written on the macOS they were checked on")
        let status = ChargeLimitStatus(limit: 60, isChargingToFull: true, adapterConnected: true, error: .notConfirmed)
        suite.expect(ChargeLimitPolicy.decode(ChargeLimitPolicy.encode(status)) == status,
                     "a status survives the trip from the helper")

        let exported = SettingsBackupSupport.exportKeys()
        suite.expect(exported.contains(DefaultsKey.chargeLimitEnabled)
                        && exported.contains(DefaultsKey.chargeLimitPercent)
                        && !exported.contains(DefaultsKey.chargeLimitApplied),
                     "the choice travels with a backup, the limit held on this Mac does not")
        suite.expect(!AppFeature.chargeLimit.installedByDefault
                        && AppFeature.chargeLimit.settingsDestination
                            == FeatureSettingsDestination(.energy, sectionAnchor: .chargeLimit),
                     "the limit is opt-in and lives on the Energy page")
        for language in AppLanguage.allCases {
            let text = String(format: FeatureStrings.chargeLimit(language).activeFormat, 60)
            suite.expect(text.contains("60") && text.contains("%") && !text.contains("%%"),
                         "the held limit reads as a percentage in \(language.rawValue)")
        }
    }
}
