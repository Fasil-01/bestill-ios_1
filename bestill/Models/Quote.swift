//
//  Quote.swift
//  bestill
//
//  A line from the Christian tradition — Bernard, Augustine, Bonhoeffer,
//  Lewis, Bach in his marginalia, etc. Quotes are the second card in the
//  daily triptych, sitting between the Scripture verse and the Hebrew
//  or Greek word.
//
//  Two on-disk shapes are supported:
//
//   • Legacy v1 (flat keys):
//       { id, text, author, source, year, cat }
//
//   • v2 (curated catalog, no IDs in source data):
//       { author, era, category, theme, quote }
//
//  The v2 shape is what the production catalog ships. The v1 shape is
//  retained so any older saved files / fixtures keep decoding without
//  a schema migration. The custom `init(from:)` below detects the
//  shape and remaps to one in-memory representation.
//

import Foundation

struct Quote: Codable, Identifiable, Hashable {
    let id: String
    let text: String           // the quotation itself (v1 `text` / v2 `quote`)
    let author: String         // e.g. "Augustine of Hippo"
    let source: String?        // optional source title (v1 `source`; nil in v2)
    let year: String?          // optional year/era (v1 `year`; v2 `era`)
    let category: ContentCategory

    enum CodingKeys: String, CodingKey {
        // v1 keys
        case id, text, author, source, year
        case category = "cat"
        // v2 keys (decoder-only — never written back)
        case quote, era, categoryV2 = "category", theme
    }

    init(
        id: String,
        text: String,
        author: String,
        source: String?,
        year: String?,
        category: ContentCategory
    ) {
        self.id = id
        self.text = text
        self.author = author
        self.source = source
        self.year = year
        self.category = category
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        // Detect v2 by the presence of the `quote` key (v1 uses `text`).
        let isV2 = c.contains(.quote)

        if isV2 {
            // ── v2 shape ──
            self.author = try c.decode(String.self, forKey: .author)
            self.text   = try c.decode(String.self, forKey: .quote)

            // No `id` in the source data — synthesise a stable one from
            // author + first 60 chars of the quote so SwiftUI's
            // Identifiable / Hashable behave deterministically across
            // launches and content reorderings.
            self.id = Self.synthesizeID(author: author, text: text)

            // `era` (e.g. "Patristic") substitutes for the v1 `year`
            // field — same semantic, different vocabulary. Drives the
            // editorial caption beneath the byline on the quote station.
            self.year = (try? c.decode(String.self, forKey: .era))

            // v2 has no `source` analogue. `theme` is a topical tag, not
            // a citation, so it's not a meaningful substitute here.
            self.source = nil

            // v2 stores the category at the top-level `category` key
            // (where v1 used `cat`).
            let raw = (try? c.decode(String.self, forKey: .categoryV2)) ?? ""
            self.category = ContentCategory(rawValue: raw) ?? .peace

        } else {
            // ── v1 shape — every field at the top level ──
            self.id       = try c.decode(String.self, forKey: .id)
            self.text     = try c.decode(String.self, forKey: .text)
            self.author   = try c.decode(String.self, forKey: .author)
            self.source   = try c.decodeIfPresent(String.self, forKey: .source)
            self.year     = try c.decodeIfPresent(String.self, forKey: .year)
            self.category = try c.decode(ContentCategory.self, forKey: .category)
        }
    }

    /// Custom encoder always writes the v1 (flat) shape so round-trips
    /// through saved-state JSON stay lossless. The v2 keys exist on
    /// `CodingKeys` only so the decoder can detect them.
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id,                  forKey: .id)
        try c.encode(text,                forKey: .text)
        try c.encode(author,              forKey: .author)
        try c.encodeIfPresent(source,     forKey: .source)
        try c.encodeIfPresent(year,       forKey: .year)
        try c.encode(category,            forKey: .category)
    }

    // MARK: - Stable ID synthesis (v2 entries have no id)

    /// FNV-1a 64-bit hash of `"<author>|<text-prefix>"`. Deterministic
    /// across runs and platforms — important because the id is what
    /// SwiftUI uses for diffing and what the user's saved-quote set
    /// would key against.
    private static func synthesizeID(author: String, text: String) -> String {
        // Limit the text portion so a tiny edit doesn't change every
        // dependent identifier; 60 chars is enough to disambiguate.
        let textPrefix = String(text.prefix(60))
        let combined  = "\(author)|\(textPrefix)"

        var hash: UInt64 = 0xcbf29ce484222325
        for byte in combined.utf8 {
            hash ^= UInt64(byte)
            hash &*= 0x100000001b3
        }
        return "q_\(String(hash, radix: 16))"
    }
}

extension Quote {
    static let placeholder = Quote(
        id: "placeholder",
        text: "You have made us for yourself, O Lord, and our hearts are restless until they rest in you.",
        author: "Augustine",
        source: "Confessions",
        year: "c. 400",
        category: .peace
    )
}
