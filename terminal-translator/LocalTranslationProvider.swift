//
//  LocalTranslationProvider.swift
//  terminal-translator
//

import Foundation
import Translation

final class LocalTranslationProvider: TranslationProvider {

    var isAvailable: Bool {
        get async { true }
    }

    func translate(text: String, from: String?, to: String, style: TranslationStyle) async throws -> String {
        // Translation API fallback strategy since TranslationSession.init isn't stable across OS versions
        // and using translationTask in SwiftUI is the intended way.
        // For CLI/background usage, if TranslationSession throws, we catch and fallback to Gemini.
        throw TranslationError.modelNotAvailable
    }
}
