//
//  TranslatorPreferences.swift
//  terminal-translator
//

import Foundation
import Combine

enum AppTheme: String, CaseIterable, Codable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

enum CloudProvider: String, CaseIterable, Codable {
    case gemini = "gemini"
    case openai = "openai"
    case anthropic = "anthropic"

    var label: String {
        switch self {
        case .gemini: return "Google Gemini"
        case .openai: return "OpenAI"
        case .anthropic: return "Anthropic"
        }
    }
}

final class TranslatorPreferences: ObservableObject {

    // MARK: - Published Properties

    @Published var selectedCloudProvider: CloudProvider {
        didSet { save(selectedCloudProvider.rawValue, key: Keys.selectedCloudProvider) }
    }

    @Published var geminiAPIKey: String {
        didSet { save(geminiAPIKey, key: Keys.geminiAPIKey) }
    }

    @Published var openAIAPIKey: String {
        didSet { save(openAIAPIKey, key: Keys.openAIAPIKey) }
    }

    @Published var anthropicAPIKey: String {
        didSet { save(anthropicAPIKey, key: Keys.anthropicAPIKey) }
    }

    @Published var theme: AppTheme {
        didSet { save(theme.rawValue, key: Keys.theme) }
    }

    @Published var targetLanguageID: String {
        didSet { save(targetLanguageID, key: Keys.targetLanguageID) }
    }

    @Published var translationStyle: TranslationStyle {
        didSet { save(translationStyle.rawValue, key: Keys.translationStyle) }
    }

    @Published var closeOnFocusLoss: Bool {
        didSet { save(closeOnFocusLoss, key: Keys.closeOnFocusLoss) }
    }

    @Published var preferLocalTranslation: Bool {
        didSet { save(preferLocalTranslation, key: Keys.preferLocal) }
    }

    // MARK: - Init

    init() {
        let d = UserDefaults.standard
        geminiAPIKey        = d.string(forKey: Keys.geminiAPIKey) ?? ""
        openAIAPIKey        = d.string(forKey: Keys.openAIAPIKey) ?? ""
        anthropicAPIKey     = d.string(forKey: Keys.anthropicAPIKey) ?? ""
        targetLanguageID    = d.string(forKey: Keys.targetLanguageID) ?? "pt-BR"
        preferLocalTranslation = d.bool(forKey: Keys.preferLocal)

        if let rawProvider = d.string(forKey: Keys.selectedCloudProvider), let p = CloudProvider(rawValue: rawProvider) {
            selectedCloudProvider = p
        } else {
            selectedCloudProvider = .gemini
        }

        if let rawTheme = d.string(forKey: Keys.theme), let t = AppTheme(rawValue: rawTheme) {
            theme = t
        } else {
            theme = .system
        }

        if let raw = d.string(forKey: Keys.translationStyle),
           let style = TranslationStyle(rawValue: raw) {
            translationStyle = style
        } else {
            translationStyle = .formal
        }

        // Default closeOnFocusLoss = true if never set
        if d.object(forKey: Keys.closeOnFocusLoss) == nil {
            closeOnFocusLoss = true
        } else {
            closeOnFocusLoss = d.bool(forKey: Keys.closeOnFocusLoss)
        }
    }

    // MARK: - Helpers

    private func save(_ value: Any, key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }

    private enum Keys {
        static let selectedCloudProvider = "tt.selectedCloudProvider"
        static let geminiAPIKey      = "tt.geminiAPIKey"
        static let openAIAPIKey      = "tt.openAIAPIKey"
        static let anthropicAPIKey   = "tt.anthropicAPIKey"
        static let targetLanguageID  = "tt.targetLanguageID"
        static let translationStyle  = "tt.translationStyle"
        static let closeOnFocusLoss  = "tt.closeOnFocusLoss"
        static let preferLocal       = "tt.preferLocalTranslation"
        static let theme             = "tt.theme"
    }
}
