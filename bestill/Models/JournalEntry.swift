//
//  JournalEntry.swift
//  bestill
//
//  A note the user attaches to a verse via the Save sheet.
//  Stored alongside `savedVerseIDs` in `AppState` so a user's library
//  can show the verse + their reflection together.
//

import Foundation

struct JournalEntry: Codable, Identifiable, Hashable {
    let id: UUID
    let verseID: String
    /// The user's note. Mutable so the in-context edit sheet
    /// (`JournalEditSheet`) can revise the text in place without
    /// rebuilding the entry from scratch — preserves `id`,
    /// `verseID`, `createdAt`, and `moodAtTime` automatically.
    var note: String
    let createdAt: Date
    /// The mood active when the entry was written, for retrospect.
    let moodAtTime: Mood?

    init(
        id: UUID = UUID(),
        verseID: String,
        note: String,
        createdAt: Date = Date(),
        moodAtTime: Mood? = nil
    ) {
        self.id = id
        self.verseID = verseID
        self.note = note
        self.createdAt = createdAt
        self.moodAtTime = moodAtTime
    }
}
