//
//  TranslatorPanel.swift
//  terminal-translator
//

import AppKit
import SwiftUI

class TranslatorPanel: NSPanel {

    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.nonactivatingPanel, .borderless], // Raycast-like floating panel
            backing: .buffered,
            defer: false
        )

        self.level = .floating // Stay on top
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.backgroundColor = .clear // Transparent for our custom SwiftUI background
        self.hasShadow = true
        self.isOpaque = false
        self.isMovableByWindowBackground = true

        // Ensure it can accept keyboard input even without being the active app
        self.hidesOnDeactivate = false
    }

    override var canBecomeKey: Bool {
        return true
    }

    override var canBecomeMain: Bool {
        return true
    }
}
