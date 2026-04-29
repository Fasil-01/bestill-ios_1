//
//  ContentService.swift
//  bestill
//
//  The single place that knows how to load and pick content. Three jobs:
//
//    1. Read the bundled JSON files (verses, quotes, words).
//    2. Filter content by the user's current category.
//    3. Pick today's verse/quote/word given the moment + position
//       cursors in `AppState`.
//
//  Selection is deterministic: same state → same output. This makes
//  the app testable without mocking time.
//

import Foundation

@MainActor
final class ContentService: ObservableObject {

    static let shared = ContentService()

    // MARK: - Loaded content

    @Published private(set) var verses: [Verse] = []
    @Published private(set) var quotes: [Quote] = []
    @Published private(set) var words:  [Word]  = []


    private init() { load() }

    // MARK: - Loading

    /// Reads the three JSON resources at startup. Failure is logged but
    /// non-fatal — the placeholders in each model take over so the UI
    /// never shows a blank screen.
    private func load() {
        verses = Self.decode("verses", as: [Verse].self) ?? [Verse.placeholder]
        quotes = Self.loadQuotes()                       ?? [Quote.placeholder]
        words  = Self.decode("words",  as: [Word].self)  ?? [Word.placeholder]
    }

    private static func decode<T: Decodable>(_ name: String, as type: T.Type) -> T? {
        guard
            let url = Bundle.main.url(forResource: name, withExtension: "json"),
            let data = try? Data(contentsOf: url)
        else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    /// Quotes ship in two on-disk shapes:
    ///
    ///   v1 (legacy):  [Quote, Quote, …]
    ///   v2 (current): { "meta": {...}, "quotes": [Quote, Quote, …] }
    ///
    /// We try the wrapper first because it's what production data uses;
    /// if that fails we fall back to the flat-array shape so older
    /// fixtures and tests still load. Either way, the in-memory result
    /// is `[Quote]`.
    private static func loadQuotes() -> [Quote]? {
        guard
            let url = Bundle.main.url(forResource: "quotes", withExtension: "json"),
            let data = try? Data(contentsOf: url)
        else { return nil }

        let decoder = JSONDecoder()

        if let wrapped = try? decoder.decode(QuotesWrapper.self, from: data) {
            return wrapped.quotes
        }

        if let flat = try? decoder.decode([Quote].self, from: data) {
            return flat
        }

        return nil
    }

    /// Lightweight envelope for the v2 quotes file. We only need the
    /// `quotes` array — the `meta` block carries catalog metadata
    /// (title, count, schema docs) that the app doesn't surface yet.
    private struct QuotesWrapper: Decodable {
        let quotes: [Quote]
    }

    // MARK: - Selection (deterministic)

    /// The verse the reader should show right now. Combines the daily
    /// position cursor with the moment offset so each moment of the day
    /// gets a distinct verse without duplicating the dataset.
    func currentVerse(for state: AppState) -> Verse {
        let pool = filtered(verses, category: state.category)
        guard !pool.isEmpty else { return .placeholder }
        let idx = (state.versePos + state.currentMoment().offset) % pool.count
        return pool[idx]
    }

    func currentQuote(for state: AppState) -> Quote {
        let pool = filtered(quotes, category: state.category)
        guard !pool.isEmpty else { return .placeholder }
        let idx = (state.quotePos + state.currentMoment().offset) % pool.count
        return pool[idx]
    }

    func currentWord(for state: AppState) -> Word {
        let pool = filtered(words, category: state.category)
        guard !pool.isEmpty else { return .placeholder }
        let idx = (state.wordPos + state.currentMoment().offset) % pool.count
        return pool[idx]
    }


    /// Filters by category if one is set. Always-keep order is preserved
    /// so the position cursor lands on the same item across launches.
    private func filtered<T>(_ items: [T], category: ContentCategory?) -> [T]
    where T: HasCategory {
        guard let category else { return items }
        let matches = items.filter { $0.category == category }
        return matches.isEmpty ? items : matches
    }
}

// MARK: - Category protocol

/// Lightweight protocol so the generic filter can work across our three
/// content types without copying the same code three times.
protocol HasCategory {
    var category: ContentCategory { get }
}

extension Verse: HasCategory {}
extension Quote: HasCategory {}
extension Word:  HasCategory {}
