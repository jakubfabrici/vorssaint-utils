**Title:** [Feature]: Low Power Mode: re-enable on power source change, and a toggle shortcut

**Feature Area:** Energy and display

### Problem or Motivation
I keep Low Power Mode on most of the time and switch it off in Control Center when I need full performance for a while. After that, macOS never turns it back on by itself: plugging in or unplugging the charger leaves it off until I remember to flip it again. There is also no keyboard shortcut to toggle Low Power Mode, so switching it means opening Control Center or System Settings every time.

### Proposed Solution
A new optional feature in Energy and display, off by default, with two independent options:

1. **Re-enable on power change.** When the charger is unplugged, plugged in, or both (user's choice, both by default), Vorssaint turns Low Power Mode back on. It listens with `IOPSNotificationCreateRunLoopSource` (no polling) and only while this option is on; nothing runs when it is off.
2. **Global shortcut.** A configurable shortcut toggles Low Power Mode on and off and confirms the new state with the usual quick-tool HUD. It also appears as a row in Quick Toggles.

State is read from `ProcessInfo.isLowPowerModeEnabled` and `NSProcessInfoPowerStateDidChange`.

**Permissions.** Changing Low Power Mode needs root (`pmset`). Following the closed-lid pattern, the feature installs its own rule, `/etc/sudoers.d/vorssaint-lowpower`, granted by uid and validated with `visudo`, that allows only `/usr/bin/pmset -a lowpowermode 1` and `/usr/bin/pmset -a lowpowermode 0`. The administrator password is asked once, when the first option is turned on. The rule can be removed from the settings card, and is removed when the feature is uninstalled in the Features hub, by the in-app uninstall and by `Tools/uninstall.sh`. The existing closed-lid rule stays unchanged.

**Dependencies / maintenance.** No new dependencies. Uses only IOKit power-source notifications, `ProcessInfo` and the existing Sudoers, QuickToolHotkey, GlobalShortcut and QuickToolHUD code. Settings take part in settings backup; all locales in `AppLanguage.allCases` get strings.

**Notes.** `pmset -a lowpowermode 1` sets System Settings › Battery › Low Power Mode to "Always". Macs with High Power Mode are out of scope for now; the toggle is on/off only. Related but different: #4561 (low power mode when the lid is closed).

I'm happy to send the PR.
