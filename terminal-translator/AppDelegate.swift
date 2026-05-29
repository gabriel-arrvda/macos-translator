//
//  AppDelegate.swift
//  terminal-translator
//

import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {

    private var statusItem: NSStatusItem!
    private var panel: TranslatorPanel!
    private var preferencesWindowController: NSWindowController?

    let preferences = TranslatorPreferences()
    lazy var viewModel = TranslationViewModel(preferences: preferences)

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Setup Menu Bar Item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "translate", accessibilityDescription: "Translator")
        }
        let menu = NSMenu()
        let openItem = NSMenuItem(title: "Open Translator", action: #selector(togglePanel), keyEquivalent: " ")
        openItem.keyEquivalentModifierMask = .option
        menu.addItem(openItem)
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Preferences...", action: #selector(showPreferences), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu

        // Setup Floating Panel
        let rootView = ContentView()
            .environmentObject(preferences)
            .environmentObject(viewModel)

        let hostingView = NSHostingView(rootView: rootView)

        panel = TranslatorPanel(contentRect: NSRect(x: 0, y: 0, width: 640, height: 520))
        panel.contentView = hostingView
        panel.center()
        panel.delegate = self

        // Setup Hotkey
        HotkeyManager.shared.onHotkeyPressed = { [weak self] in
            self?.togglePanel()
        }

        // Hide dock icon
        NSApp.setActivationPolicy(.accessory)
    }

    @objc func togglePanel() {
        if panel.isVisible && panel.isKeyWindow {
            closePanel()
        } else {
            showPanel()
        }
    }

    private func showPanel() {
        // Clear old state before showing
        viewModel.clear()
        viewModel.pasteFromClipboard()

        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func closePanel() {
        panel.orderOut(nil)
    }

    @objc func showPreferences() {
        if preferencesWindowController == nil {
            let view = PreferencesView().environmentObject(preferences)
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 450, height: 280),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered, defer: false)
            window.center()
            window.title = "Translator Preferences"
            window.contentView = NSHostingView(rootView: view)
            window.isReleasedWhenClosed = false

            preferencesWindowController = NSWindowController(window: window)
        }
        preferencesWindowController?.showWindow(self)
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: - NSWindowDelegate

    func windowDidResignKey(_ notification: Notification) {
        if let window = notification.object as? NSWindow, window == panel {
            if preferences.closeOnFocusLoss {
                closePanel()
            }
        }
    }

    // Handle Escape key to close
    func window(_ window: NSWindow, performKeyEquivalent event: NSEvent) -> Bool {
        if event.keyCode == 53 { // Escape key
            closePanel()
            return true
        }
        return false
    }
}
