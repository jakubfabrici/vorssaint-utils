// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

/// The Apple Watch lock on the Energy page: which watch, how long and how far
/// it may be away, and on which power the lock works.
struct WatchLockCard: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = WatchLockService.shared
    @ObservedObject private var settingsWindow = SettingsWindowVisibility.shared
    @AppStorage(DefaultsKey.watchLockEnabled) private var enabled = false
    @AppStorage(DefaultsKey.watchLockDeviceID) private var watchID = ""
    @AppStorage(DefaultsKey.watchLockDeviceName) private var watchName = ""
    @AppStorage(DefaultsKey.watchLockDelay) private var delay = WatchLockSupport.defaultDelay
    @AppStorage(DefaultsKey.watchLockDistance) private var distance = WatchLockDistance.medium.rawValue
    @AppStorage(DefaultsKey.watchLockPower) private var power = WatchLockPower.always.rawValue
    @State private var isShown = false

    private var strings: WatchLockStrings { FeatureStrings.watchLock(l10n.language) }

    var body: some View {
        SettingsCard {
            SettingsRow(symbol: "applewatch", title: strings.enable, caption: strings.enableCaption) {
                Toggle(strings.enable, isOn: $enabled).labelsHidden()
            }
            if enabled {
                SettingsMenuRow(symbol: nil, title: strings.watchLabel, selection: watchSelection) {
                    if watchID.isEmpty { Text(strings.chooseWatch).tag("") }
                    ForEach(watches) { Text($0.name).tag($0.id.uuidString) }
                }
                statusLine.padding(.leading, settingsRowTextInset)
                SettingsMenuRow(symbol: nil, title: strings.delayLabel, selection: $delay) {
                    ForEach(WatchLockSupport.delays, id: \.self) { seconds in
                        Text(Duration.seconds(seconds).formatted(.units(
                            allowed: [.minutes, .seconds], width: .wide
                        ).locale(Locale(identifier: l10n.language.rawValue))))
                            .tag(seconds)
                    }
                }
                SettingsMenuRow(symbol: nil, title: strings.distanceLabel, selection: $distance) {
                    Text(strings.distanceNear).tag(WatchLockDistance.near.rawValue)
                    Text(strings.distanceMedium).tag(WatchLockDistance.medium.rawValue)
                    Text(strings.distanceFar).tag(WatchLockDistance.far.rawValue)
                }
                if PowerSampler.hasInternalBattery {
                    SettingsMenuRow(symbol: nil, title: strings.powerLabel, selection: $power) {
                        Text(strings.powerAlways).tag(WatchLockPower.always.rawValue)
                        Text(strings.powerBattery).tag(WatchLockPower.battery.rawValue)
                        Text(strings.powerExternal).tag(WatchLockPower.external.rawValue)
                    }
                }
            }
        }
        .onAppear {
            delay = WatchLockSupport.sanitizedDelay(delay)
            distance = WatchLockDistance.sanitized(distance).rawValue
            power = WatchLockPower.sanitized(power).rawValue
            isShown = true
            service.setShowsSettings(settingsWindow.isVisible)
        }
        .onDisappear {
            isShown = false
            service.setShowsSettings(false)
        }
        .onChange(of: settingsWindow.isVisible) { _, visible in service.setShowsSettings(isShown && visible) }
        .onChange(of: enabled) { _, _ in service.syncWithPreferences() }
        .onChange(of: delay) { _, _ in service.syncWithPreferences() }
        .onChange(of: distance) { _, _ in service.syncWithPreferences() }
        .onChange(of: power) { _, _ in service.syncWithPreferences() }
    }

    /// The chosen watch stays listed while it is out of range.
    private var watches: [WatchLockService.Watch] {
        guard let id = UUID(uuidString: watchID), !service.nearbyWatches.contains(where: { $0.id == id }) else {
            return service.nearbyWatches
        }
        return [WatchLockService.Watch(id: id, name: watchName)] + service.nearbyWatches
    }

    private var watchSelection: Binding<String> {
        Binding(get: { watchID }, set: { id in
            if let watch = watches.first(where: { $0.id.uuidString == id }) { service.select(watch) }
        })
    }

    private var statusLine: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(statusText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if service.status == .unauthorized {
                Button(FeatureStrings.fanControl(l10n.language).openSettings) {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Bluetooth") {
                        NSWorkspace.shared.open(url)
                    }
                }
            }
        }
    }

    private var statusText: String {
        switch service.status {
        case .unauthorized: return strings.bluetoothDenied
        case .bluetoothOff: return strings.bluetoothOff
        case _ where watchID.isEmpty: return strings.searching
        case .pausedForPower: return strings.pausedForPower
        case .noSignal: return strings.noSignal
        case .signal(let value): return String(format: strings.signalFormat, value)
        }
    }
}
