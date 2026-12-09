<!-- claude-projects-attribution: {"github_login":"jakubfabrici"} -->
_Requested by **Jakub** · [project thread](https://claude.ai/code/project/chan_01FA7s64JHr5kFmdqR7zvimP?thread=cmsg_01FA7s64JHr5kFmdqR7zvimP6mLnjkyRfzem3ZpG1QDdqb)_

## Summary

Adds an opt-in **Low Power Mode** feature to Energy and display (not installed by default).

- **Turn back on when the power source changes.** After Low Power Mode is turned off in Control Center, macOS leaves it off when the charger is plugged in or unplugged. With this option on, Vorssaint switches it back on when the charger is unplugged, plugged in, or both (a picker, both by default). It listens with `IOPSNotificationCreateRunLoopSource` only while the option is on, ignores charge-level notifications on the same source, and does nothing when Low Power Mode is already on.
- **Global shortcut** (default ⌃⌥⌘B, off until enabled) and a **Quick Toggles row** that switch Low Power Mode and confirm with the quick-tool HUD. State comes from `ProcessInfo.isLowPowerModeEnabled` and `NSProcessInfoPowerStateDidChange`, observed only while the feature is installed.
- **Permission.** Writes need root, so the feature has its own rule, `/etc/sudoers.d/vorssaint-lowpower`, granted by uid, checked with `visudo`, allowing only `/usr/bin/pmset -a lowpowermode 1` and `/usr/bin/pmset -a lowpowermode 0`. The password is asked when the first option is turned on (or from the Allow button in the card); a declined prompt turns the option back off. The rule is removed from the card, when the feature is uninstalled in the hub (never at launch), by the in-app uninstall (same single prompt as the closed-lid rule) and by `Tools/uninstall.sh`. The closed-lid rule is unchanged.
- Settings take part in the backup through registered defaults. Strings for all 15 languages in `LowPowerModeStrings`. Hotkey id 13 (free in the hand-assigned range; 25+ is used by capture tools).

Note: `pmset -a lowpowermode 1` sets System Settings › Battery › Low Power Mode to "Always". Macs with High Power Mode are out of scope; the toggle is on/off only.

## Verification

VERIFICATION_PLACEHOLDER

## Related issues

Refs #ISSUE_NUMBER

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01E8JwzWLDsHCqVsTu9ZM6Vd
