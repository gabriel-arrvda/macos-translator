//
//  GeminiTranslationProvider.swift
//  terminal-translator
//

import Foundation

final class GeminiTranslationProvider: TranslationProvider {

    private let preferences: TranslatorPreferences

    init(preferences: TranslatorPreferences) {
        self.preferences = preferences
    }

    var isAvailable: Bool {
        get async { !preferences.geminiAPIKey.isEmpty }
    }

    func translate(text: String, from: String?, to: String, style: TranslationStyle) async throws -> String {
        let apiKey = preferences.geminiAPIKey
        guard !apiKey.isEmpty else { throw TranslationError.apiKeyMissing(provider: "Missing Gemini API key") }

        let targetName = Language.all.first { $0.id == to }?.name ?? to
        let sourceName: String = {
            guard let id = from, !id.isEmpty else { return "the detected source language" }
            return Language.all.first { $0.id == id }?.name ?? id
        }()

        let prompt = """
        Translate the following text from \(sourceName) to \(targetName).
        \(style.promptInstruction)
        Rules:
        - Return ONLY the translated text, nothing else.
        - No explanations, no quotes, no additional commentary.
        - Preserve the original formatting, line breaks, and punctuation style.

        Text to translate:
        \(text)
        """

        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:generateContent?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw TranslationError.networkError("Invalid URL")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "contents": [["parts": [["text": prompt]]]],
            "generationConfig": ["temperature": 0.2, "maxOutputTokens": 8192]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch let urlError as URLError where urlError.code == .notConnectedToInternet {
            throw TranslationError.noInternetConnection
        } catch {
            throw TranslationError.networkError(error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw TranslationError.networkError("Invalid response")
        }
        guard http.statusCode == 200 else {
            if http.statusCode == 400 || http.statusCode == 403 {
                throw TranslationError.apiKeyMissing(provider: "Invalid or unauthorized Gemini API key")
            }
            throw TranslationError.networkError("HTTP \(http.statusCode)")
        }

        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let candidates = json["candidates"] as? [[String: Any]],
            let content   = candidates.first?["content"] as? [String: Any],
            let parts     = content["parts"] as? [[String: Any]],
            let result    = parts.first?["text"] as? String
        else {
            throw TranslationError.networkError("Could not parse Gemini response")
        }

        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

