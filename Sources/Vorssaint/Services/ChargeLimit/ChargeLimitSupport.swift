// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

enum ChargeLimitErrorCode: String, Codable, Error {
    case unsupportedSystem
    case invalidLimit
    case unreadableState
    case notConfirmed
}

/// What the helper read back from macOS.
struct ChargeLimitStatus: Codable, Equatable {
    /// The limit macOS holds, nil while it charges freely.
    var limit: Int?
    /// macOS is charging past the limit once, asked by the user or for
    /// battery maintenance.
    var isChargingToFull = false
    var adapterConnected = false
    var error: ChargeLimitErrorCode?
}

enum ChargeLimitPolicy {
    /// Apple's own slider stops at 80; the agent behind it takes these.
    static let range = 10...99
    static let defaultLimit = 80

    static func sanitized(_ limit: Int) -> Int {
        min(max(limit, range.lowerBound), range.upperBound)
    }

    /// The settings the helper writes are private to macOS and were only
    /// checked on this generation, so any other one is left alone.
    static func supportsSystem(majorVersion: Int) -> Bool { majorVersion == 27 }

    /// Whether a launch or wake must ask for the limit again. A full charge
    /// the user asked for from the battery menu is left to finish while the
    /// adapter is connected.
    static func needsApply(limit: Int, status: ChargeLimitStatus) -> Bool {
        if status.isChargingToFull, status.adapterConnected { return false }
        return status.limit != limit
    }

    static func encode(_ status: ChargeLimitStatus) -> Data {
        (try? JSONEncoder().encode(status)) ?? Data()
    }

    static func decode(_ data: Data) -> ChargeLimitStatus? {
        try? JSONDecoder().decode(ChargeLimitStatus.self, from: data)
    }
}

/// The charge limit as macOS keeps it: once in the preferences of its smart
/// charging agent and once in the agent itself.
protocol ChargeLimitSystem {
    /// The limit the running agent works with, nil when it has none.
    func agentLimit() throws -> Int?
    func savedState() throws -> ChargeLimitSavedState
    func enableAgent() throws
    func disableAgent() throws
    /// Saves the limit and asks the agent to load it.
    func save(limit: Int) throws
    func waitForAgent()
}

enum ChargeLimitSavedState: Equatable {
    case off
    case limited(Int)
    case chargingToFull
}

/// Sets and releases the limit, and only reports what macOS confirms.
struct ChargeLimitController {
    static let confirmationAttempts = 10
    let system: ChargeLimitSystem

    /// The confirmed limit, nil while the saved one and the agent disagree.
    func currentLimit() throws -> Int? {
        guard case .limited(let saved) = try system.savedState(),
              try system.agentLimit() == saved else { return nil }
        return saved
    }

    func apply(_ limit: Int) throws {
        guard ChargeLimitPolicy.range.contains(limit) else { throw ChargeLimitErrorCode.invalidLimit }
        if try currentLimit() == limit { return }
        // Saving alone does not wake an agent that was switched off.
        if try system.agentLimit() == nil { try system.enableAgent() }
        try system.save(limit: limit)
        try confirm { try currentLimit() == limit }
    }

    func release() throws {
        let agentIsOff = try system.agentLimit() == nil
        if agentIsOff {
            if try system.savedState() == .off { return }
            // The agent only clears what was saved while it is on.
            try system.enableAgent()
        }
        try system.disableAgent()
        try confirm {
            if case .limited = try system.savedState() { return false }
            return try system.agentLimit() == nil
        }
    }

    private func confirm(_ condition: () throws -> Bool) throws {
        for attempt in 0..<Self.confirmationAttempts {
            if attempt > 0 { system.waitForAgent() }
            if try condition() { return }
        }
        throw ChargeLimitErrorCode.notConfirmed
    }
}
