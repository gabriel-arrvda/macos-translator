//
//  PreferencesView.swift
//  terminal-translator
//

import SwiftUI

struct PreferencesView: View {
    @EnvironmentObject var preferences: TranslatorPreferences

    var body: some View {
        TabView {
            // General Tab
            Form {
                Section(header: Text("Appearance").bold()) {
                    Picker("Theme", selection: $preferences.theme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.label).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.bottom, 10)
                }

                Section(header: Text("Translation Style").bold()) {
                    Picker("Default Style", selection: $preferences.translationStyle) {
                        ForEach(TranslationStyle.allCases, id: \.self) { style in
                            Text(style.label).tag(style)
                        }
                    }
                    .pickerStyle(.radioGroup)
                    .padding(.bottom, 10)
                }

                Section(header: Text("Engine").bold()) {
                    Toggle("Prefer Apple Translation (Offline)", isOn: $preferences.preferLocalTranslation)
                        .help("Requires macOS 14.4+ and downloaded language models.")
                }

                Section(header: Text("Behavior").bold()) {
                    Toggle("Close panel on focus loss", isOn: $preferences.closeOnFocusLoss)
                }
            }
            .padding(20)
            .tabItem {
                Label("General", systemImage: "gearshape")
            }

            // API Keys Tab
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Gemini is used as a fallback when offline translation is unavailable or fails.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)

                        SecureField("API Key", text: $preferences.geminiAPIKey)
                            .textFieldStyle(.roundedBorder)

                        if let url = URL(string: "https://aistudio.google.com/app/apikey") {
                            Link("Get an API key from Google AI Studio", destination: url)
                                .font(.system(size: 11))
                                .foregroundColor(.accent)
                        }
                    }
                } header: {
                    Text("Gemini API Key").bold()
                }
            }
            .padding(20)
            .tabItem {
                Label("API", systemImage: "key")
            }
        }
        .frame(width: 450, height: 280)
        .padding()
        .preferredColorScheme(colorScheme)
    }

    private var colorScheme: ColorScheme? {
        switch preferences.theme {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
