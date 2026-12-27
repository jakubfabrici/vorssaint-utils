// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import ApplicationServices
import CoreGraphics
import Foundation

/// Trackpad edge sliders: one finger sliding along the left or right edge of
/// the trackpad changes volume or brightness, and along the bottom edge seeks
/// in the frontmost app's video. Contacts come from `TrackpadTouchService`,
/// so wake, hot-plug and device handling are shared with the middle click and
/// the gestures. Requires Accessibility, for the keys it posts.
final class TrackpadEdgeSliderService {
    static let shared = TrackpadEdgeSliderService()

    private(set) var isRunning = false

    /// Shared by the multitouch thread and the main thread.
    private let stateLock = NSLock()
    private var engine = TrackpadEdgeSliderEngine()
    /// Where the pointer sat when the finger touched down in the edge, put back
    /// on every frame of the touch so a slide never drags it along.
    private var pointerAnchor: CGPoint?
    /// When this service last pressed an arrow key itself, so its own seek
    /// presses never count as typing that blocks the next slide.
    private var lastOwnKeyUptime: TimeInterval = -10

    private init() {
        // Contact callbacks belong only to the login session on screen.
        SessionActivity.shared.onChange { [weak self] _ in
            self?.syncWithPreferences()
        }
    }

    func syncWithPreferences() {
        let defaults = UserDefaults.standard
        let enabled = AppFeature.trackpadEdgeSliders.isAvailable
            && defaults.bool(forKey: DefaultsKey.trackpadEdgeSlidersEnabled)
        stateLock.withLock {
            engine.config = TrackpadEdgeSliderConfig(defaults: defaults)
        }
        // Wiping the trackpad in Cleaning Mode is nothing but stray contacts.
        let cleaning = AppFeature.cleaningMode.isAvailable && CleaningModeManager.shared.isActive
        if SessionActivitySupport.tapShouldRun(
            featureWanted: enabled && !cleaning,
            accessibilityGranted: AXIsProcessTrusted(),
            sessionIsActive: SessionActivity.shared.isActive
        ) {
            start()
        } else {
            stop()
        }
    }

    /// Force-stops regardless of preferences: Cleaning Mode, quit, and before
    /// the app resets its own permissions.
    func suspend() { stop() }

    private func start() {
        guard !isRunning else { return }
        stateLock.withLock {
            engine.reset()
            pointerAnchor = nil
        }
        TrackpadTouchService.shared.subscribe(.edgeSliders, wantsGeometry: true) { [weak self] frame in
            self?.contactFrame(frame)
        }
        isRunning = true
    }

    private func stop() {
        guard isRunning else { return }
        TrackpadTouchService.shared.unsubscribe(.edgeSliders)
        stateLock.withLock {
            engine.reset()
            pointerAnchor = nil
        }
        isRunning = false
    }

    // MARK: - Contact frames (multitouch callback thread)

    private func contactFrame(_ frame: TrackpadTouchFrame) {
        // One finger is all a slide needs; with one down the average position
        // is that finger's.
        let position = frame.count == 1 ? frame.geometry.map { (x: $0.x, y: $0.y) } : nil
        let clicking = CGEventSource.buttonState(.combinedSessionState, button: .left)
            || CGEventSource.buttonState(.combinedSessionState, button: .right)

        stateLock.lock()
        // A press on the edge is a click, not the start of a slide.
        if clicking { engine.cancel() }
        let output = engine.update(fingerCount: frame.count,
                                   position: position,
                                   typedRecently: typedRecentlyLocked(),
                                   flags: CGEventSource.flagsState(.hidSystemState))
        var anchor: CGPoint?
        if output.holdsPointer {
            if pointerAnchor == nil { pointerAnchor = CGEvent(source: nil)?.location }
            anchor = pointerAnchor
        } else {
            pointerAnchor = nil
        }
        stateLock.unlock()

        if let anchor { CGWarpMouseCursorPosition(anchor) }
        if let target = output.target, output.steps != 0 {
            post(target: target, steps: output.steps)
        }
        if output.haptic {
            DispatchQueue.main.async {
                NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
            }
        }
    }

    /// Typing right before a touch means the contact is a palm or a resting
    /// hand, not a deliberate slide. Under `stateLock`.
    private func typedRecentlyLocked() -> Bool {
        let sinceKeyDown = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown)
        guard sinceKeyDown < MiddleClickSupport.tapKeyboardIdle else { return false }
        let now = ProcessInfo.processInfo.systemUptime
        // The last key down was one of our own seek presses.
        return now - lastOwnKeyUptime > sinceKeyDown + 0.05
    }

    // MARK: - Output

    private func post(target: TrackpadEdgeSliderTarget, steps: Int) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.isRunning else { return }
            switch target {
            case .volume, .brightness:
                // The same system-defined events the keyboard's keys send, so
                // macOS applies the change and shows its own indicator. Each
                // press is a quarter step.
                let code = TrackpadEdgeSliderSupport.keyCode(for: target, raising: steps > 0)
                for _ in 0..<abs(steps) {
                    for event in PreciseVolumeKeyEvents.fineStep(code) {
                        event.post(tap: .cghidEventTap)
                    }
                }
            case .seek:
                let key = TrackpadEdgeSliderSupport.seekKeyCode(forward: steps > 0)
                let source = CGEventSource(stateID: .hidSystemState)
                self.stateLock.withLock { self.lastOwnKeyUptime = ProcessInfo.processInfo.systemUptime }
                for _ in 0..<abs(steps) {
                    for down in [true, false] {
                        let event = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: down)
                        // The key held for the slide must not turn the plain
                        // arrow into a shortcut such as ⇧→ or ⌘→.
                        event?.flags.subtract([.maskShift, .maskAlternate, .maskControl, .maskCommand])
                        event?.post(tap: .cghidEventTap)
                    }
                }
            }
        }
    }
}
