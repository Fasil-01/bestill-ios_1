//
//  MoodService.swift
//  bestill
//
//  Translates a user's mood check-in into a category (and ranked
//  fallbacks) for the day's content. Single responsibility; no UI.
//
//  The mapping applies to `ContentCategory` so verses, quotes, and
//  words shift toward consolation when the user is hurting and
//  toward praise when they're flourishing.
//

import Foundation

enum MoodService {

    /// Given a mood check-in, return a ranked list of categories the user
    /// would benefit from today. The reader walks down this list and uses
    /// the first category for which content exists.
    static func categoriesPreferred(for mood: Mood) -> [ContentCategory] {
        switch mood {
        case .terrible:
            return [.healing, .peace, .presence, .lament, .mercy]
        case .bad:
            return [.hope, .peace, .healing, .trust]
        case .okay:
            return [.peace, .gratitude, .hope, .presence]
        case .good:
            return [.joy, .gratitude, .presence, .love]
        case .amazing:
            return [.joy, .gratitude, .love, .awe, .wonder]
        }
    }

    /// Apply a mood check-in to the given state. Mutates only the mood
    /// fields and the active category; doesn't touch the streak.
    @MainActor
    static func apply(_ mood: Mood, moment: Moment, to state: AppState) {
        state.activeMood = ActiveMood(moment: moment, mood: mood, recordedAt: Date())

        // Persist into the per-day check-in history.
        let today = AppState.todayKey()
        var byDay = state.moodCheckins[today] ?? [:]
        byDay[moment.rawValue] = state.activeMood
        state.moodCheckins[today] = byDay

        // Re-route content category to match the mood's first preference,
        // unless the user is at neutral (Okay), in which case we leave
        // their existing pick alone.
        if mood != .okay {
            let preferred = categoriesPreferred(for: mood).first
            state.category = preferred ?? state.category
        }
    }
}
