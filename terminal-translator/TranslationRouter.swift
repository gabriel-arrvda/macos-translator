//
//  TranslationRouter.swift
//  terminal-translator
//
//  Tries Apple Translation first if preferred.
//  Automatically falls back to Gemini on failure.
//

import Foundation

final class TranslationRouter {

    private let preferences: TranslatorPreferences
    private let localProvider: LocalTranslationProvider
    private let geminiProvider: GeminiTranslationProvider

    init(preferences: TranslatorPreferences) {
        self.preferences = preferences
        self.localProvider = LocalTranslationProvider()
        self.geminiProvider = GeminiTranslationProvider(preferences: preferences)
    }

    func translate(text: String, from: String?, to: String, style: TranslationStyle) async throws -> TranslationResult {

        if preferences.preferLocalTranslation {
            do {
                let text = try await localProvider.translate(text: text, from: from, to: to, style: style)
                return TranslationResult(text: text, provider: "Apple Translation")
            } catch TranslationError.modelNotAvailable {
                // Fallback silently
                print("Local model not available, falling back to Gemini")
            } catch {
                // Ignore other local errors and fallback
            }
        }

        // Gemini Fallback / Default
        let resultText = try await geminiProvider.translate(text: text, from: from, to: to, style: style)
        return TranslationResult(text: resultText, provider: "Gemini")
    }
}
