//
//  Verse.swift
//  bestill
//
//  A single Bible verse with its supporting editorial assets:
//    • the verse itself
//    • a one-sentence affirmation (the user's voice in italic)
//    • a typewritten prayer
//    • a reflection question
//
//  This is the most important model in the app — every reader card
//  starts with a Verse, and the daily streak is tied to verse completion.
//

import Foundation

/// One verse + the editorial bundle that surrounds it.
/// Decoded from `verses.json` at app launch.
///
/// Two on-disk shapes are supported. The current ship JSON (`schemaVersion: 2`)
/// nests fields under `source` / `body` / `meta` / `access` / `flags`; the
/// legacy flat shape (no `schemaVersion`) keeps every field at the top level.
/// The custom `init(from:)` below detects the shape and remaps to the same
/// in-memory representation, so call-sites never need to care.
struct Verse: Codable, Identifiable, Hashable {
    let id: String
    let reference: String          // e.g. "Psalm 46:10"
    let translation: String        // e.g. "NIV"
    let verse: String              // the scripture text itself
    let affirmation: String        // the user's first-person response
    let prayer: String              // the prayer typewritten on Pray
    let reflection: String          // a single contemplative question
    let category: ContentCategory

    /// Bonus context — moods this verse is well-suited to. Used by the
    /// mood-aware selection so a "terrible" check-in routes to consoling
    /// verses, an "amazing" check-in routes to gratitude.
    let moods: [Mood.RawValue]

    /// `true` when the verse is one of the small set shipped to free
    /// users. Plus subscribers see the entire library.
    let isStarter: Bool

    /// `true` for the small set shown during onboarding (so the user
    /// experiences a real reader card before they finish setup).
    let isOnboardingVerse: Bool

    /// Whether this verse is gated behind Plus.
    let requiresSubscription: Bool

    enum CodingKeys: String, CodingKey {
        case id, reference, translation, verse, affirmation, prayer, reflection
        case category = "cat"
        case moods, isStarter, isOnboardingVerse, requiresSubscription
        // v2-only keys
        case schemaVersion, source, body, meta, access, flags
    }

    init(
        id: String,
        reference: String,
        translation: String,
        verse: String,
        affirmation: String,
        prayer: String,
        reflection: String,
        category: ContentCategory,
        moods: [Mood.RawValue],
        isStarter: Bool,
        isOnboardingVerse: Bool,
        requiresSubscription: Bool
    ) {
        self.id = id
        self.reference = reference
        self.translation = translation
        self.verse = verse
        self.affirmation = affirmation
        self.prayer = prayer
        self.reflection = reflection
        self.category = category
        self.moods = moods
        self.isStarter = isStarter
        self.isOnboardingVerse = isOnboardingVerse
        self.requiresSubscription = requiresSubscription
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        // v2 shape if `schemaVersion` or `source` is present.
        let isV2 = c.contains(.schemaVersion) || c.contains(.source)

        if isV2 {
            self.id = try c.decode(String.self, forKey: .id)

            // ── source ──
            let source = try c.nestedContainer(keyedBy: V2SourceKeys.self, forKey: .source)
            self.reference = try source.decode(String.self, forKey: .reference)
            let defaultTranslation = (try? source.decode(String.self, forKey: .defaultTranslation)) ?? "NIV"
            self.translation = defaultTranslation
            let translations = (try? source.decode([String: String].self, forKey: .translations)) ?? [:]
            self.verse = translations[defaultTranslation]
                ?? translations.values.first
                ?? (try? source.decode(String.self, forKey: .shortText))
                ?? ""

            // ── body ──
            if let body = try? c.nestedContainer(keyedBy: V2BodyKeys.self, forKey: .body) {
                self.affirmation = (try? body.decode(String.self, forKey: .affirmation)) ?? ""
                self.prayer      = (try? body.decode(String.self, forKey: .prayer))      ?? ""
                self.reflection  = (try? body.decode(String.self, forKey: .reflection))  ?? ""
            } else {
                self.affirmation = ""
                self.prayer      = ""
                self.reflection  = ""
            }

            // ── meta (category + moods) ──
            var resolvedCategory: ContentCategory = .peace
            var resolvedMoods: [String] = []
            if let meta = try? c.nestedContainer(keyedBy: V2MetaKeys.self, forKey: .meta) {
                if let cats = try? meta.decode([String].self, forKey: .categories),
                   let first = cats.first,
                   let parsed = ContentCategory(rawValue: first) {
                    resolvedCategory = parsed
                }
                resolvedMoods = (try? meta.decode([String].self, forKey: .moods)) ?? []
            }
            self.category = resolvedCategory
            self.moods    = resolvedMoods

            // ── access (subscription gate, onboarding flag) ──
            if let access = try? c.nestedContainer(keyedBy: V2AccessKeys.self, forKey: .access) {
                self.requiresSubscription = (try? access.decode(Bool.self, forKey: .requiresSubscription)) ?? false
                self.isOnboardingVerse    = (try? access.decode(Bool.self, forKey: .isOnboardingVerse))    ?? false
            } else {
                self.requiresSubscription = false
                self.isOnboardingVerse    = false
            }

            // ── flags (starter set) ──
            if let flags = try? c.nestedContainer(keyedBy: V2FlagsKeys.self, forKey: .flags) {
                self.isStarter = (try? flags.decode(Bool.self, forKey: .isStarter)) ?? false
            } else {
                self.isStarter = false
            }
        } else {
            // Legacy flat shape — every field at the top level.
            self.id                   = try c.decode(String.self,         forKey: .id)
            self.reference            = try c.decode(String.self,         forKey: .reference)
            self.translation          = try c.decode(String.self,         forKey: .translation)
            self.verse                = try c.decode(String.self,         forKey: .verse)
            self.affirmation          = try c.decode(String.self,         forKey: .affirmation)
            self.prayer               = try c.decode(String.self,         forKey: .prayer)
            self.reflection           = try c.decode(String.self,         forKey: .reflection)
            self.category             = try c.decode(ContentCategory.self, forKey: .category)
            self.moods                = try c.decode([String].self,       forKey: .moods)
            self.isStarter            = try c.decode(Bool.self,           forKey: .isStarter)
            self.isOnboardingVerse    = try c.decode(Bool.self,           forKey: .isOnboardingVerse)
            self.requiresSubscription = try c.decode(Bool.self,           forKey: .requiresSubscription)
        }
    }

    /// Custom encoder writes the legacy flat (v1) shape so round-trips
    /// stay lossless for the in-memory representation. The v2 keys
    /// (`schemaVersion`, `source`, `body`, …) live in `CodingKeys` only
    /// so the decoder can detect and read them — they're never written.
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id,                   forKey: .id)
        try c.encode(reference,            forKey: .reference)
        try c.encode(translation,          forKey: .translation)
        try c.encode(verse,                forKey: .verse)
        try c.encode(affirmation,          forKey: .affirmation)
        try c.encode(prayer,               forKey: .prayer)
        try c.encode(reflection,           forKey: .reflection)
        try c.encode(category,             forKey: .category)
        try c.encode(moods,                forKey: .moods)
        try c.encode(isStarter,            forKey: .isStarter)
        try c.encode(isOnboardingVerse,    forKey: .isOnboardingVerse)
        try c.encode(requiresSubscription, forKey: .requiresSubscription)
    }

    // ── v2 nested-container coding keys ──
    private enum V2SourceKeys: String, CodingKey {
        case reference, defaultTranslation, translations, shortText
    }
    private enum V2BodyKeys: String, CodingKey {
        case affirmation, prayer, reflection
    }
    private enum V2MetaKeys: String, CodingKey {
        case categories, moods, contentMood, struggles, tags, timeOfDay, length
    }
    private enum V2AccessKeys: String, CodingKey {
        case requiresSubscription, isOnboardingVerse, previewFields
    }
    private enum V2FlagsKeys: String, CodingKey {
        case isStarter, isEvergreen, isSeasonal
    }
}

extension Verse {
    /// The placeholder used in previews and in the empty-library fallback.
    static let placeholder = Verse(
        id: "placeholder",
        reference: "Psalm 46:10",
        translation: "NIV",
        verse: "Be still, and know that I am God.",
        affirmation: "Right now, I stop trying to fix everything. I let God be God — and that is enough.",
        prayer: "Lord, quiet the storm inside me today. Speak peace over my anxious thoughts and let Your calm fill every corner of my heart. Amen.",
        reflection: "What worry do you need to release to God today?",
        category: .peace,
        moods: ["overwhelmed", "anxious"],
        isStarter: true,
        isOnboardingVerse: true,
        requiresSubscription: false
    )
}
