//
//  Language.swift
//  terminal-translator
//

import Foundation

struct Language: Identifiable, Hashable, Equatable {
    let id: String   // BCP-47
    let name: String
    let flag: String

    static func == (lhs: Language, rhs: Language) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    // swiftlint:disable line_length
    static let all: [Language] = [
        Language(id: "af",    name: "Afrikaans",               flag: "🇿🇦"),
        Language(id: "ar",    name: "Arabic",                  flag: "🇸🇦"),
        Language(id: "hy",    name: "Armenian",                flag: "🇦🇲"),
        Language(id: "az",    name: "Azerbaijani",             flag: "🇦🇿"),
        Language(id: "be",    name: "Belarusian",              flag: "🇧🇾"),
        Language(id: "bn",    name: "Bengali",                 flag: "🇧🇩"),
        Language(id: "bs",    name: "Bosnian",                 flag: "🇧🇦"),
        Language(id: "bg",    name: "Bulgarian",               flag: "🇧🇬"),
        Language(id: "ca",    name: "Catalan",                 flag: "🏴"),
        Language(id: "zh",    name: "Chinese (Simplified)",    flag: "🇨🇳"),
        Language(id: "zh-TW", name: "Chinese (Traditional)",  flag: "🇹🇼"),
        Language(id: "hr",    name: "Croatian",                flag: "🇭🇷"),
        Language(id: "cs",    name: "Czech",                   flag: "🇨🇿"),
        Language(id: "da",    name: "Danish",                  flag: "🇩🇰"),
        Language(id: "nl",    name: "Dutch",                   flag: "🇳🇱"),
        Language(id: "en",    name: "English",                 flag: "🇬🇧"),
        Language(id: "en-US", name: "English (US)",            flag: "🇺🇸"),
        Language(id: "et",    name: "Estonian",                flag: "🇪🇪"),
        Language(id: "fi",    name: "Finnish",                 flag: "🇫🇮"),
        Language(id: "fr",    name: "French",                  flag: "🇫🇷"),
        Language(id: "ka",    name: "Georgian",                flag: "🇬🇪"),
        Language(id: "de",    name: "German",                  flag: "🇩🇪"),
        Language(id: "el",    name: "Greek",                   flag: "🇬🇷"),
        Language(id: "gu",    name: "Gujarati",                flag: "🇮🇳"),
        Language(id: "he",    name: "Hebrew",                  flag: "🇮🇱"),
        Language(id: "hi",    name: "Hindi",                   flag: "🇮🇳"),
        Language(id: "hu",    name: "Hungarian",               flag: "🇭🇺"),
        Language(id: "is",    name: "Icelandic",               flag: "🇮🇸"),
        Language(id: "id",    name: "Indonesian",              flag: "🇮🇩"),
        Language(id: "ga",    name: "Irish",                   flag: "🇮🇪"),
        Language(id: "it",    name: "Italian",                 flag: "🇮🇹"),
        Language(id: "ja",    name: "Japanese",                flag: "🇯🇵"),
        Language(id: "kn",    name: "Kannada",                 flag: "🇮🇳"),
        Language(id: "kk",    name: "Kazakh",                  flag: "🇰🇿"),
        Language(id: "km",    name: "Khmer",                   flag: "🇰🇭"),
        Language(id: "ko",    name: "Korean",                  flag: "🇰🇷"),
        Language(id: "lv",    name: "Latvian",                 flag: "🇱🇻"),
        Language(id: "lt",    name: "Lithuanian",              flag: "🇱🇹"),
        Language(id: "mk",    name: "Macedonian",              flag: "🇲🇰"),
        Language(id: "ms",    name: "Malay",                   flag: "🇲🇾"),
        Language(id: "ml",    name: "Malayalam",               flag: "🇮🇳"),
        Language(id: "mt",    name: "Maltese",                 flag: "🇲🇹"),
        Language(id: "mr",    name: "Marathi",                 flag: "🇮🇳"),
        Language(id: "mn",    name: "Mongolian",               flag: "🇲🇳"),
        Language(id: "ne",    name: "Nepali",                  flag: "🇳🇵"),
        Language(id: "no",    name: "Norwegian",               flag: "🇳🇴"),
        Language(id: "fa",    name: "Persian",                 flag: "🇮🇷"),
        Language(id: "pl",    name: "Polish",                  flag: "🇵🇱"),
        Language(id: "pt",    name: "Portuguese",              flag: "🇵🇹"),
        Language(id: "pt-BR", name: "Portuguese (Brazil)",     flag: "🇧🇷"),
        Language(id: "ro",    name: "Romanian",                flag: "🇷🇴"),
        Language(id: "ru",    name: "Russian",                 flag: "🇷🇺"),
        Language(id: "sr",    name: "Serbian",                 flag: "🇷🇸"),
        Language(id: "sk",    name: "Slovak",                  flag: "🇸🇰"),
        Language(id: "sl",    name: "Slovenian",               flag: "🇸🇮"),
        Language(id: "es",    name: "Spanish",                 flag: "🇪🇸"),
        Language(id: "sw",    name: "Swahili",                 flag: "🇰🇪"),
        Language(id: "sv",    name: "Swedish",                 flag: "🇸🇪"),
        Language(id: "tl",    name: "Tagalog",                 flag: "🇵🇭"),
        Language(id: "ta",    name: "Tamil",                   flag: "🇮🇳"),
        Language(id: "te",    name: "Telugu",                  flag: "🇮🇳"),
        Language(id: "th",    name: "Thai",                    flag: "🇹🇭"),
        Language(id: "tr",    name: "Turkish",                 flag: "🇹🇷"),
        Language(id: "uk",    name: "Ukrainian",               flag: "🇺🇦"),
        Language(id: "ur",    name: "Urdu",                    flag: "🇵🇰"),
        Language(id: "uz",    name: "Uzbek",                   flag: "🇺🇿"),
        Language(id: "vi",    name: "Vietnamese",              flag: "🇻🇳"),
        Language(id: "cy",    name: "Welsh",                   flag: "🏴󠁧󠁢󠁷󠁬󠁳󠁿"),
    ]
    // swiftlint:enable line_length
}
