//
//  TranslationViewModel.swift
//  terminal-translator
//

import SwiftUI
import AppKit
import Combine

@MainActor
final class TranslationViewModel: ObservableObject {

    // Inputs
    @Published var sourceText: String = ""
    @Published var sourceLanguageID: String = "" // Empty means "Auto Detect"
    @Published var targetLanguageID: String

    // Outputs
    @Published var translatedText: String = ""
    @Published var isTranslating: Bool = false
    @Published var currentError: TranslationError?
    @Published var usedProvider: String = ""

    @Published var translationTrigger: UUID?

    private let preferences: TranslatorPreferences
    private let geminiProvider: GeminiTranslationProvider
    private var debounceCancellable: AnyCancellable?

    init(preferences: TranslatorPreferences) {
        self.preferences = preferences
        self.targetLanguageID = preferences.targetLanguageID
        self.geminiProvider = GeminiTranslationProvider(preferences: preferences)

        // Sync local property -> preferences
        $targetLanguageID
            .dropFirst()
            .assign(to: &preferences.$targetLanguageID)

        // Debounced Auto-translate
        debounceCancellable = Publishers.CombineLatest4($sourceText, $sourceLanguageID, $targetLanguageID, preferences.$translationStyle)
            .dropFirst()
            .debounce(for: .milliseconds(800), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                Task { [weak self] in await self?.translate() }
            }
    }

    func translate() async {
        guard !sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            translatedText = ""
            currentError = nil
            usedProvider = ""
            return
        }

        if preferences.preferLocalTranslation {
            // Signal SwiftUI to run .translationTask
            self.translationTrigger = UUID()
        } else {
            await translateWithGemini()
        }
    }

    func translateWithGemini() async {
        isTranslating = true
        currentError = nil
        usedProvider = ""

        do {
            let resultText = try await geminiProvider.translate(
                text: sourceText,
                from: sourceLanguageID.isEmpty ? nil : sourceLanguageID,
                to: targetLanguageID,
                style: preferences.translationStyle
            )
            self.translatedText = resultText
            self.usedProvider = "Gemini"
        } catch let err as TranslationError {
            self.currentError = err
        } catch {
            self.currentError = .networkError(error.localizedDescription)
        }

        isTranslating = false
    }

    func swapLanguages() {
        guard !sourceLanguageID.isEmpty else { return } // Cannot swap if auto-detect
        let tempId = sourceLanguageID
        sourceLanguageID = targetLanguageID
        targetLanguageID = tempId

        let tempText = sourceText
        sourceText = translatedText
        translatedText = tempText
    }

    func pasteFromClipboard() {
        if let string = NSPasteboard.general.string(forType: .string) {
            sourceText = string
        }
    }

    func copyToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(translatedText, forType: .string)
    }

    func clear() {
        sourceText = ""
        translatedText = ""
        currentError = nil
        usedProvider = ""
    }
}
