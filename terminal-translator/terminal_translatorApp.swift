//
//  terminal_translatorApp.swift
//  terminal-translator
//

import SwiftUI

@main
struct terminal_translatorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // We only define Settings scene because the main window is managed by AppDelegate
        // to have the exact floating panel behavior we want without a dock icon.
        Settings {
            PreferencesView()
                .environmentObject(appDelegate.preferences)
        }
    }
}
