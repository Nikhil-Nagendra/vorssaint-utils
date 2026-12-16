// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Carbon.HIToolbox
import Foundation

/// Paste the history window's numbered items without opening the window
/// (#4797). One chosen set of modifiers plus 1 to 9 pastes the item the
/// window's ⌘1 to ⌘9 would paste with the search empty: pinned items first,
/// then the most recent copies.
///
/// The decisions live here, away from the hotkeys and the pasteboard, so the
/// harness can check them without a window server.
enum ClipboardDirectPaste {
    static let slotCount = 9

    /// The row of digits above the letters, by key position. Registering
    /// positions rather than characters keeps 1 to 9 where they are on
    /// layouts that type other characters there (AZERTY, Dvorak).
    static let digitKeyCodes: [Int64] = [
        kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
        kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9,
    ].map(Int64.init)

    static let keypadKeyCodes: [Int64] = [
        kVK_ANSI_Keypad1, kVK_ANSI_Keypad2, kVK_ANSI_Keypad3, kVK_ANSI_Keypad4, kVK_ANSI_Keypad5,
        kVK_ANSI_Keypad6, kVK_ANSI_Keypad7, kVK_ANSI_Keypad8, kVK_ANSI_Keypad9,
    ].map(Int64.init)

    /// The modifier sets on offer. ⌘ alone switches tabs in browsers and
    /// editors, ⌥ alone types characters on many layouts, and ⌃ alone
    /// switches desktops when Mission Control's keys are on, so every choice
    /// pairs two modifiers.
    static let modifierChoices: [GlobalShortcutModifiers] = [
        [.control, .option],
        [.control, .command],
        [.option, .command],
        [.control, .shift],
        [.control, .option, .command],
    ]

    static let defaultModifiers: GlobalShortcutModifiers = [.control, .option]

    /// The role stores slot 1, so the stored value is an ordinary shortcut
    /// and the shared conflict check can read it like any other.
    static let defaultShortcut = GlobalShortcut(keyCode: Int64(kVK_ANSI_1), modifiers: defaultModifiers)

    static func storedShortcut(for modifiers: GlobalShortcutModifiers) -> GlobalShortcut {
        GlobalShortcut(keyCode: Int64(kVK_ANSI_1), modifiers: sanitizedModifiers(modifiers))
    }

    /// Only the offered sets register. Anything else (a hand-edited or
    /// restored value) falls back to the default instead of claiming, say,
    /// plain ⌘1 to ⌘9.
    static func sanitizedModifiers(_ modifiers: GlobalShortcutModifiers) -> GlobalShortcutModifiers {
        modifierChoices.contains(modifiers) ? modifiers : defaultModifiers
    }

    static func modifiers(storedValue: String?) -> GlobalShortcutModifiers {
        guard let storedValue, let shortcut = GlobalShortcut(storageValue: storedValue) else {
            return defaultModifiers
        }
        return sanitizedModifiers(shortcut.modifiers)
    }

    /// Slot (0-based) for a pressed key, top row or keypad.
    static func slot(forKeyCode keyCode: Int64) -> Int? {
        digitKeyCodes.firstIndex(of: keyCode) ?? keypadKeyCodes.firstIndex(of: keyCode)
    }

    /// The nine combinations shown to people and checked for conflicts.
    static func shortcuts(modifiers: GlobalShortcutModifiers) -> [GlobalShortcut] {
        let modifiers = sanitizedModifiers(modifiers)
        return digitKeyCodes.map { GlobalShortcut(keyCode: $0, modifiers: modifiers) }
    }

    /// Everything that registers: the nine above plus their keypad twins.
    static func registeredShortcuts(modifiers: GlobalShortcutModifiers) -> [GlobalShortcut] {
        let modifiers = sanitizedModifiers(modifiers)
        return (digitKeyCodes + keypadKeyCodes).map { GlobalShortcut(keyCode: $0, modifiers: modifiers) }
    }

    /// The item a slot pastes: the window's own order, pinned first. A slot
    /// past the end pastes nothing.
    static func entry<Entry>(atSlot slot: Int, in entries: [Entry]) -> Entry? {
        guard (0..<slotCount).contains(slot), entries.indices.contains(slot) else { return nil }
        return entries[slot]
    }

    /// The app that receives ⌘V: the one in front, as long as it is an
    /// ordinary app and not Vorssaint itself. Otherwise the item is only
    /// copied, the same as a pick from the window opened over such an app.
    static func acceptsPaste(frontmostBundleID: String?, ownBundleID: String?,
                             isRegularApp: Bool, isTerminated: Bool) -> Bool {
        guard isRegularApp, !isTerminated else { return false }
        if let ownBundleID, frontmostBundleID == ownBundleID { return false }
        return ClipboardHistoryPasteTarget.acceptsSyntheticPaste(bundleID: frontmostBundleID)
    }
}
