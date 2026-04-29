//
//  Word.swift
//  bestill
//
//  A Hebrew, Aramaic, or Greek word — the third card in the daily
//  triptych. Each one is etymologically rooted: native script, transliteration,
//  meaning, the Scripture reference where it appears, and a one-paragraph
//  story about how it has lived in the tradition.
//

import Foundation

struct Word: Codable, Identifiable, Hashable {
    /// Stable identifier — the transliteration, lowercased.
    /// Set during decode if the JSON omits it (legacy data lacks `id`).
    var id: String { transliteration.lowercased() }

    /// `hebrew`, `aramaic`, or `greek` — drives font and direction choice.
    let script: WordScript

    /// The word in its native script (e.g. "רָפָה").
    let nativeText: String

    /// The transliterated form (e.g. "raphah").
    let transliteration: String

    /// The English meaning (e.g. "to loosen, to let go, to sink").
    let meaning: String

    /// Where it appears in Scripture (e.g. "Psalm 46:10").
    let reference: String

    /// A short historical note — one paragraph.
    let story: String

    /// An optional second paragraph about the word's nuance/etymology.
    let nuance: String?

    /// The bestill category this word is assigned to.
    let category: ContentCategory

    enum CodingKeys: String, CodingKey {
        case script
        case nativeText = "char"
        case transliteration = "word"
        case meaning, reference, story, nuance
        case category = "cat"
    }
}

enum WordScript: String, Codable, Hashable {
    case hebrew, aramaic, greek

    /// True if the script is right-to-left.
    var isRTL: Bool {
        switch self {
        case .hebrew, .aramaic: return true
        case .greek:            return false
        }
    }
}

extension Word {
    static let placeholder = Word(
        script: .hebrew,
        nativeText: "רָפָה",
        transliteration: "raphah",
        meaning: "to loosen, to let go, to sink",
        reference: "Psalm 46:10",
        story: "In Psalm 46:10, 'be still' does not mean silent. It means to release your grip — to stop bracing.",
        nuance: nil,
        category: .peace
    )
}
