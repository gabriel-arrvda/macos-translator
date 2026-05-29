//
//  HotkeyManager.swift
//  terminal-translator
//

import AppKit
import Carbon

class HotkeyManager {
    static let shared = HotkeyManager()

    var onHotkeyPressed: (() -> Void)?

    private var hotKeyRef: EventHotKeyRef?

    private init() {
        setupHotKey()
    }

    private func setupHotKey() {
        // Option (⌥) + Space
        let keyCode: UInt32 = 49 // Space
        let modifiers: UInt32 = UInt32(optionKey) // Option

        var hotKeyID = EventHotKeyID()
        hotKeyID.signature = OSType(fourCharCode(from: "TRSL"))
        hotKeyID.id = 1

        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )

        if status == noErr {
            // Install the event handler
            var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { (nextHandler, theEvent, userData) -> OSStatus in
                HotkeyManager.shared.onHotkeyPressed?()
                return noErr
            }, 1, &eventType, nil, nil)
        } else {
            print("Error registering hotkey: \(status)")
        }
    }

    private func fourCharCode(from string: String) -> Int {
        var result: Int = 0
        if let data = string.data(using: .macOSRoman) {
            for (index, byte) in data.enumerated() where index < 4 {
                result = (result << 8) + Int(byte)
            }
        }
        return result
    }
}
