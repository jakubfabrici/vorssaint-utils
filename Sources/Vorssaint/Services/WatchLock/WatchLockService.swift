// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import CoreBluetooth
import IOKit.ps

/// Locks the Mac once the chosen Apple Watch has been away for the chosen
/// time. It never unlocks: macOS has its own unlocking with Apple Watch.
///
/// It only listens to what the watch already broadcasts, without connecting
/// to it, and macOS keeps the watch's identifier stable for its owner's Mac.
/// Nothing listens while the feature is off, the Mac is locked or asleep, or
/// the power choice rules it out.
final class WatchLockService: NSObject, ObservableObject {
    static let shared = WatchLockService()

    struct Watch: Identifiable, Equatable {
        let id: UUID
        let name: String
    }

    enum Status: Equatable {
        case bluetoothOff, unauthorized, pausedForPower, noSignal, signal(Int)
    }

    /// Watches heard while Settings shows the picker.
    @Published private(set) var nearbyWatches: [Watch] = []
    /// Kept current only while Settings shows it.
    @Published private(set) var status = Status.noSignal

    private var central: CBCentralManager?
    private var proximity = WatchProximity()
    private var lockTimer: Timer?
    private var activity: NSObjectProtocol?
    private var observers: [(center: NotificationCenter, token: NSObjectProtocol)] = []
    private var powerSource: CFRunLoopSource?
    private var observesSession = false

    private var isScreenLocked = false
    private var isAsleep = false
    private var watchesForLock = false

    private var showsSettings = false
    private var statusTimer: Timer?
    private var lastSignal: (value: Int, time: TimeInterval)?
    /// Devices asked for their model while the picker shows. Core Bluetooth
    /// drops a connection nobody retains.
    private var asked: [UUID: CBPeripheral] = [:]
    private var answered = Set<UUID>()

    private override init() { super.init() }

    // MARK: - Preferences

    private var isEnabled: Bool {
        AppFeature.watchLock.isAvailable && UserDefaults.standard.bool(forKey: DefaultsKey.watchLockEnabled)
    }

    private var watchID: UUID? {
        UserDefaults.standard.string(forKey: DefaultsKey.watchLockDeviceID).flatMap(UUID.init)
    }

    private var delay: TimeInterval {
        TimeInterval(WatchLockSupport.sanitizedDelay(UserDefaults.standard.integer(forKey: DefaultsKey.watchLockDelay)))
    }

    private var weakestSignal: Int {
        WatchLockDistance.sanitized(UserDefaults.standard.string(forKey: DefaultsKey.watchLockDistance)).weakestSignal
    }

    private var powerAllows: Bool {
        WatchLockPower.sanitized(UserDefaults.standard.string(forKey: DefaultsKey.watchLockPower))
            .allows(onBattery: SystemInfo.batterySnapshot()?.isOnBattery)
    }

    func syncWithPreferences() {
        proximity.reset()
        if isEnabled { startObserving() } else { stopObserving() }
        update()
    }

    func select(_ watch: Watch) {
        UserDefaults.standard.set(watch.id.uuidString, forKey: DefaultsKey.watchLockDeviceID)
        UserDefaults.standard.set(watch.name, forKey: DefaultsKey.watchLockDeviceName)
        lastSignal = nil
        syncWithPreferences()
    }

    /// Settings looks for watches and shows the signal while it is on screen.
    func setShowsSettings(_ shows: Bool) {
        guard showsSettings != shows else { return }
        showsSettings = shows
        update()
    }

    // MARK: - State

    private func update() {
        watchesForLock = isEnabled && watchID != nil && !isScreenLocked && !isAsleep
            && SessionActivity.shared.isActive && powerAllows
        if !watchesForLock { proximity.reset() }
        scheduleLock()

        if watchesForLock, activity == nil {
            // App Nap would hold the timer back while the Mac is left alone.
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep, reason: "Lock when Apple Watch leaves")
        } else if !watchesForLock, let activity {
            ProcessInfo.processInfo.endActivity(activity)
            self.activity = nil
        }

        let searches = isEnabled && showsSettings
        if !searches { stopAsking() }
        if watchesForLock || searches {
            if let central {
                if !central.isScanning { scan(central) }
            } else {
                central = CBCentralManager(delegate: self, queue: .main,
                                           options: [CBCentralManagerOptionShowPowerAlertKey: false])
            }
        } else if let central {
            if central.state == .poweredOn { central.stopScan() }
            central.delegate = nil
            self.central = nil
            lastSignal = nil
        }

        if searches, statusTimer == nil {
            let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.refreshStatus() }
            RunLoop.main.add(timer, forMode: .common)
            statusTimer = timer
        } else if !searches {
            statusTimer?.invalidate()
            statusTimer = nil
        }
        refreshStatus()
    }

    private func scan(_ central: CBCentralManager) {
        guard central.state == .poweredOn else { return }
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    }

    private func refreshStatus() {
        guard showsSettings else { return }
        let now = ProcessInfo.processInfo.systemUptime
        let current: Status
        if CBCentralManager.authorization == .denied || CBCentralManager.authorization == .restricted {
            current = .unauthorized
        } else if central?.state == .poweredOff {
            current = .bluetoothOff
        } else if !powerAllows {
            current = .pausedForPower
        } else if let lastSignal, now - lastSignal.time < TimeInterval(WatchLockSupport.delays[0]) {
            current = .signal(lastSignal.value)
        } else {
            current = .noSignal
        }
        if status != current { status = current }
    }

    // MARK: - Locking

    /// One timer waits for the current deadline. A watch heard near only moves
    /// the deadline, so the timer looks again when it fires.
    private func scheduleLock() {
        lockTimer?.invalidate()
        lockTimer = nil
        guard watchesForLock, let deadline = proximity.deadline(delay: delay) else { return }
        let timer = Timer(timeInterval: max(0, deadline - ProcessInfo.processInfo.systemUptime),
                          repeats: false) { [weak self] _ in self?.lockIfAway() }
        RunLoop.main.add(timer, forMode: .common)
        lockTimer = timer
    }

    private func lockIfAway() {
        lockTimer = nil
        guard watchesForLock, let deadline = proximity.deadline(delay: delay) else { return }
        guard ProcessInfo.processInfo.systemUptime >= deadline else { return scheduleLock() }
        proximity.reset()
        QuickTogglesService.lockScreenNow()
    }

    // MARK: - Mac state

    private func startObserving() {
        if observers.isEmpty {
            isScreenLocked = (CGSessionCopyCurrentDictionary() as? [String: Any])?["CGSSessionScreenIsLocked"]
                as? Bool ?? false
            isAsleep = false
            let distributed = DistributedNotificationCenter.default()
            observe(distributed, Notification.Name("com.apple.screenIsLocked")) { $0.isScreenLocked = true }
            observe(distributed, Notification.Name("com.apple.screenIsUnlocked")) { $0.isScreenLocked = false }
            let workspace = NSWorkspace.shared.notificationCenter
            observe(workspace, NSWorkspace.willSleepNotification) { $0.isAsleep = true }
            observe(workspace, NSWorkspace.didWakeNotification) { $0.isAsleep = false }
        }
        if !observesSession {
            observesSession = true
            SessionActivity.shared.onChange { [weak self] _ in self?.update() }
        }
        if powerSource == nil, PowerSampler.hasInternalBattery {
            let context = Unmanaged.passUnretained(self).toOpaque()
            powerSource = IOPSNotificationCreateRunLoopSource({ context in
                guard let context else { return }
                let service = Unmanaged<WatchLockService>.fromOpaque(context).takeUnretainedValue()
                // Also called for every percent; only the source matters here.
                service.powerDidChange()
            }, context)?.takeRetainedValue()
            if let powerSource { CFRunLoopAddSource(CFRunLoopGetMain(), powerSource, .commonModes) }
        }
    }

    private func observe(_ center: NotificationCenter, _ name: Notification.Name,
                         _ change: @escaping (WatchLockService) -> Void) {
        let token = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            change(self)
            self.update()
        }
        observers.append((center, token))
    }

    private func stopObserving() {
        for observer in observers { observer.center.removeObserver(observer.token) }
        observers = []
        if let powerSource { CFRunLoopRemoveSource(CFRunLoopGetMain(), powerSource, .commonModes) }
        powerSource = nil
    }

    private func powerDidChange() {
        let canWatch = watchID != nil && !isScreenLocked && !isAsleep && SessionActivity.shared.isActive
        if isEnabled, canWatch, watchesForLock != powerAllows { update() }
    }
}

// MARK: - Bluetooth

extension WatchLockService: CBCentralManagerDelegate, CBPeripheralDelegate {
    private static let deviceInformation = CBUUID(string: "180A")
    private static let modelNumber = CBUUID(string: "2A24")

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        // Bluetooth going away says nothing about where the watch is.
        proximity.reset()
        scheduleLock()
        if central.state == .poweredOn {
            // Always asked again: a scan does not survive Bluetooth going off.
            scan(central)
        } else {
            asked = [:]
            answered = []
        }
        refreshStatus()
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi: NSNumber) {
        let signal = rssi.intValue
        if peripheral.identifier == watchID, signal < 0 {
            let now = ProcessInfo.processInfo.systemUptime
            lastSignal = (signal, now)
            if watchesForLock {
                proximity.observe(signal: signal, at: now, weakest: weakestSignal)
                if lockTimer == nil { scheduleLock() }
            }
        }
        if isEnabled, showsSettings {
            let data = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data
            if WatchLockSupport.isAppleNearbyInfo(data) { consider(peripheral, central) }
        }
    }

    /// macOS names only the owner's devices, and a watch can be renamed, so
    /// its model tells it apart from an iPhone or iPad.
    private func consider(_ peripheral: CBPeripheral, _ central: CBCentralManager) {
        guard peripheral.name?.isEmpty == false, asked[peripheral.identifier] == nil else { return }
        asked[peripheral.identifier] = peripheral
        peripheral.delegate = self
        central.connect(peripheral)
    }

    private func stopAsking() {
        for peripheral in asked.values {
            peripheral.delegate = nil
            if central?.state == .poweredOn { central?.cancelPeripheralConnection(peripheral) }
        }
        asked = [:]
        answered = []
        if !nearbyWatches.isEmpty { nearbyWatches = [] }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([Self.deviceInformation])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        // Its next advertisement tries again.
        asked[peripheral.identifier] = nil
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        if !answered.contains(peripheral.identifier) { asked[peripheral.identifier] = nil }
    }

    private func finish(_ peripheral: CBPeripheral) {
        answered.insert(peripheral.identifier)
        central?.cancelPeripheralConnection(peripheral)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard error == nil else { central?.cancelPeripheralConnection(peripheral); return }
        guard let service = peripheral.services?.first(where: { $0.uuid == Self.deviceInformation }) else {
            finish(peripheral)
            return
        }
        peripheral.discoverCharacteristics([Self.modelNumber], for: service)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard error == nil else { central?.cancelPeripheralConnection(peripheral); return }
        guard let model = service.characteristics?.first(where: { $0.uuid == Self.modelNumber }) else {
            finish(peripheral)
            return
        }
        peripheral.readValue(for: model)
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard error == nil else { central?.cancelPeripheralConnection(peripheral); return }
        finish(peripheral)
        guard let model = characteristic.value.flatMap({ String(data: $0, encoding: .utf8) }),
              WatchLockSupport.isWatchModel(model), let name = peripheral.name,
              !nearbyWatches.contains(where: { $0.id == peripheral.identifier }) else { return }
        nearbyWatches.append(Watch(id: peripheral.identifier, name: name))
    }
}
