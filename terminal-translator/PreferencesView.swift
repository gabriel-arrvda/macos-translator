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
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    preferenceCard(title: "Appearance", subtitle: "Control the visual mood of the app") {
                        Picker("Theme", selection: $preferences.theme) {
                            ForEach(AppTheme.allCases, id: \.self) { theme in
                                Text(theme.label).tag(theme)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    preferenceCard(title: "Translation Style", subtitle: "Set the default tone for results") {
                        Picker("Default Style", selection: $preferences.translationStyle) {
                            ForEach(TranslationStyle.allCases, id: \.self) { style in
                                Text(style.label).tag(style)
                            }
                        }
                        .pickerStyle(.radioGroup)
                    }

                    preferenceCard(title: "Engine", subtitle: "Choose the preferred translation route") {
                        Toggle("Prefer Apple Translation (Offline)", isOn: $preferences.preferLocalTranslation)
                            .help("Requires macOS 14.4+ and downloaded language models.")
                    }

                    preferenceCard(title: "Behavior", subtitle: "Adjust how the floating panel reacts") {
                        Toggle("Close panel on focus loss", isOn: $preferences.closeOnFocusLoss)
                    }
                }
                .padding(20)
            }
            .tabItem {
                Label("General", systemImage: "gearshape")
            }

            // API Keys Tab
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    preferenceCard(title: "Gemini API Key", subtitle: "Used when cloud fallback is required") {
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
                }
                .padding(20)
            }
            .tabItem {
                Label("API", systemImage: "key")
            }
        }
        .frame(width: 520, height: 360)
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

    @ViewBuilder
    private func preferenceCard<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.textPrimary)
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.textSecondary)
            }

            content()
        }
        .padding(18)
        .glassCard()
    }
}
