// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Carbon.HIToolbox
import Foundation

/// #4797: modifiers plus 1 to 9 paste the history window's numbered items
/// without opening the window.
enum ClipboardDirectPasteTests {
    static func run(_ suite: TestSuite) {
        defaultsAndBackup(suite)
        keysAndSlots(suite)
        modifierChoices(suite)
        sharedConflicts(suite)
        pasteTarget(suite)
        strings(suite)
    }

    private static func defaultsAndBackup(_ suite: TestSuite) {
        let registered = Defaults.registeredDefaults
        suite.expect(registered[DefaultsKey.clipboardDirectPasteEnabled] as? Bool == false,
                     "direct paste is opt-in")
        suite.expect(registered[DefaultsKey.clipboardDirectPasteShortcut] as? String
                     == GlobalShortcut(keyCode: Int64(kVK_ANSI_1), modifiers: [.control, .option]).storageValue,
                     "direct paste starts on Control-Option with the digits")
        let exported = SettingsBackupSupport.exportKeys()
        suite.expect(exported.contains(DefaultsKey.clipboardDirectPasteEnabled)
                     && exported.contains(DefaultsKey.clipboardDirectPasteShortcut),
                     "direct paste preferences travel with settings backup")
    }

    private static func keysAndSlots(_ suite: TestSuite) {
        let topRow = [kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
                      kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9]
        let keypad = [kVK_ANSI_Keypad1, kVK_ANSI_Keypad2, kVK_ANSI_Keypad3, kVK_ANSI_Keypad4,
                      kVK_ANSI_Keypad5, kVK_ANSI_Keypad6, kVK_ANSI_Keypad7, kVK_ANSI_Keypad8,
                      kVK_ANSI_Keypad9]
        suite.expect(topRow.map { ClipboardDirectPaste.slot(forKeyCode: Int64($0)) } == Array(0..<9).map(Optional.some),
                     "the top-row digits 1 to 9 pick slots 1 to 9")
        suite.expect(keypad.map { ClipboardDirectPaste.slot(forKeyCode: Int64($0)) } == Array(0..<9).map(Optional.some),
                     "the keypad digits pick the same slots")
        suite.expect(ClipboardDirectPaste.slot(forKeyCode: Int64(kVK_ANSI_0)) == nil
                     && ClipboardDirectPaste.slot(forKeyCode: Int64(kVK_ANSI_V)) == nil,
                     "0 and letters are not slots")

        let shown = ClipboardDirectPaste.shortcuts(modifiers: [.control, .option])
        let registered = ClipboardDirectPaste.registeredShortcuts(modifiers: [.control, .option])
        suite.expect(shown.count == 9 && Set(shown).count == 9 && shown.allSatisfy { $0.modifiers == [.control, .option] },
                     "nine distinct combinations are shown, all on the chosen modifiers")
        suite.expect(registered.count == 18 && Set(registered).count == 18 && Set(shown).isSubset(of: Set(registered)),
                     "the keypad twins register alongside the top row")

        let pinned = ClipboardHistoryEntry(text: "pinned", pinnedAt: Date())
        let recent = (1...9).map { ClipboardHistoryEntry(text: "recent \($0)") }
        let windowOrder = [pinned] + recent
        suite.expect(ClipboardDirectPaste.entry(atSlot: 0, in: windowOrder) == pinned
                     && ClipboardDirectPaste.entry(atSlot: 1, in: windowOrder) == recent[0],
                     "slots follow the window's order, pinned first, so 1 matches the window's ⌘1")
        suite.expect(ClipboardDirectPaste.entry(atSlot: 8, in: windowOrder) == recent[7],
                     "slot 9 is the window's ninth row")
        suite.expect(ClipboardDirectPaste.entry(atSlot: 9, in: windowOrder) == nil,
                     "there is no tenth slot even with a longer history")
        suite.expect(ClipboardDirectPaste.entry(atSlot: 2, in: [pinned, recent[0]]) == nil
                     && ClipboardDirectPaste.entry(atSlot: -1, in: windowOrder) == nil,
                     "a number past the end of the history pastes nothing")
    }

    private static func modifierChoices(_ suite: TestSuite) {
        suite.expect(ClipboardDirectPaste.modifierChoices.allSatisfy { $0.storageTokens.count >= 2 },
                     "every offered set pairs at least two modifiers")
        suite.expect(!ClipboardDirectPaste.modifierChoices.contains([.command])
                     && !ClipboardDirectPaste.modifierChoices.contains([.option])
                     && !ClipboardDirectPaste.modifierChoices.contains([.control]),
                     "plain ⌘, ⌥ or ⌃ with digits is never offered: tabs, typed characters and desktops use them")
        suite.expect(ClipboardDirectPaste.modifiers(storedValue: "command:\(kVK_ANSI_1)") == [.control, .option],
                     "a stored set outside the offered ones falls back to the default instead of claiming ⌘1 to ⌘9")
        suite.expect(ClipboardDirectPaste.modifiers(storedValue: "control+command:\(kVK_ANSI_1)") == [.control, .command],
                     "an offered set is kept")
        suite.expect(ClipboardDirectPaste.modifiers(storedValue: "nonsense") == [.control, .option]
                     && ClipboardDirectPaste.modifiers(storedValue: nil) == [.control, .option],
                     "a missing or broken value reads as the default")
        suite.expect(ClipboardDirectPaste.storedShortcut(for: [.option, .command]).keyCode == Int64(kVK_ANSI_1),
                     "the role stores slot 1, an ordinary shortcut the shared checks can read")
    }

    private static func sharedConflicts(_ suite: TestSuite) {
        let role = GlobalShortcutRole.clipboardDirectPaste
        suite.expect(role.feature == .clipboardHistory
                     && role.requiredEnableKeys == [DefaultsKey.clipboardHistoryEnabled,
                                                    DefaultsKey.clipboardDirectPasteEnabled],
                     "direct paste is live only with the history and its own switch on")
        suite.expect(!role.supportsTakeOver,
                     "direct paste never offers to take a macOS shortcut over")

        let stored: [String: String] = [
            role.storageKey: ClipboardDirectPaste.storedShortcut(for: [.control, .option]).storageValue,
        ]
        func storedValue(_ key: String) -> String? { stored[key] }
        let third = GlobalShortcut(keyCode: Int64(kVK_ANSI_3), modifiers: [.control, .option])
        let keypadThird = GlobalShortcut(keyCode: Int64(kVK_ANSI_Keypad3), modifiers: [.control, .option])
        let on: (String) -> Bool = { _ in true }
        let off: (String) -> Bool = { $0 != DefaultsKey.clipboardDirectPasteEnabled }
        suite.expect(GlobalShortcutRole.conflict(for: third, excluding: .scratchpad, isOn: on,
                                                 isAvailable: { _ in true }, storedValue: storedValue) == role,
                     "recording ⌃⌥3 for another feature is refused while direct paste uses it, not only ⌃⌥1")
        suite.expect(GlobalShortcutRole.conflict(for: keypadThird, excluding: .scratchpad, isOn: on,
                                                 isAvailable: { _ in true }, storedValue: storedValue) == role,
                     "the keypad twin counts as taken too")
        let conflictWhenOff = GlobalShortcutRole.conflict(for: third, excluding: .scratchpad, isOn: off,
                                                          isAvailable: { _ in true }, storedValue: storedValue)
        suite.expect(conflictWhenOff != role,
                     "with direct paste off its digits stay free for other features")

        let defaults = ClipboardDirectPaste.registeredShortcuts(modifiers: ClipboardDirectPaste.defaultModifiers)
        let clashing = GlobalShortcutRole.allCases.filter { $0 != role && defaults.contains($0.defaultShortcut) }
        suite.expect(clashing.isEmpty,
                     "no other feature's default shortcut collides with direct paste's defaults: \(clashing)")
    }

    private static func pasteTarget(_ suite: TestSuite) {
        let own = "com.vorssaint.utils"
        func accepts(_ bundleID: String?, regular: Bool = true, terminated: Bool = false) -> Bool {
            ClipboardDirectPaste.acceptsPaste(frontmostBundleID: bundleID, ownBundleID: own,
                                              isRegularApp: regular, isTerminated: terminated)
        }
        suite.expect(accepts("com.apple.TextEdit"), "an ordinary app in front receives ⌘V")
        suite.expect(!accepts(own), "Vorssaint's own windows only get the copy")
        suite.expect(!accepts("com.example.agent", regular: false),
                     "an app without a Dock icon only gets the copy, as with a window pick")
        suite.expect(!accepts("com.apple.TextEdit", terminated: true), "a quitting app gets no keystroke")
        suite.expect(!accepts("com.microsoft.rdc.macos"),
                     "Windows App keeps its copy-only exception, the same as a window pick")
    }

    private static func strings(_ suite: TestSuite) {
        for language in AppLanguage.allCases {
            let text = ClipboardDirectPasteStrings.localized(language)
            let fields = [text.title, text.caption, text.keys, text.conflictFormat, text.change]
            suite.expect(fields.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty },
                         "direct paste strings are filled in for \(language.rawValue)")
            suite.expect(text.conflictFormat.components(separatedBy: "%@").count == 3,
                         "the conflict line names the keys and the feature in \(language.rawValue)")
        }
    }
}
