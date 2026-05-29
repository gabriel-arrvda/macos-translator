//
//  TranslationService.swift
//  terminal-translator
//

import Foundation

// MARK: - Style

enum TranslationStyle: String, CaseIterable, Codable {
    case formal       = "formal"
    case business     = "business"
    case informal     = "informal"

    var label: String {
        switch self {
        case .formal:       return "Formal"
        case .business:     return "Business"
        case .informal:     return "Informal"
        }
    }

    var promptInstruction: String {
        switch self {
        case .formal:
            return "Use formal, polite language with proper grammar and respectful tone."
        case .business:
            return "Use professional, business-appropriate language suitable for corporate settings."
        case .informal:
            return "Use casual, conversational, and friendly language as if talking to a friend."
        }
    }
}

// MARK: - Result

struct TranslationResult {
    let text: String
    let provider: String
}

// MARK: - Errors

enum TranslationError: LocalizedError {
    case apiKeyMissing(provider: String)
    case modelNotAvailable
    case noInternetConnection
    case networkError(String)
    case unsupportedLanguagePair

    var errorDescription: String? {
        switch self {
        case .apiKeyMissing(let provider): return "\(provider) API key not configured"
        case .modelNotAvailable:      return "On-device translation model not available"
        case .noInternetConnection:   return "No internet connection"
        case .networkError(let msg):  return "Network error: \(msg)"
        case .unsupportedLanguagePair: return "Language pair not supported"
        }
    }

    var suggestion: String {
        switch self {
        case .apiKeyMissing:
            return "Open Preferences (⌘,) and add your API key for the selected provider."
        case .modelNotAvailable:
            return "Download the language model in System Settings › Language & Region, or use Gemini."
        case .noInternetConnection:
            return "Check your internet connection and try again."
        case .networkError:
            return "Check your connection and try again."
        case .unsupportedLanguagePair:
            return "Try selecting a different language pair."
        }
    }
}

// MARK: - Protocol

protocol TranslationProvider {
    var isAvailable: Bool { get async }
    func translate(text: String, from: String?, to: String, style: TranslationStyle) async throws -> String
}
