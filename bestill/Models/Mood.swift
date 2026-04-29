//
//  Mood.swift
//  bestill
//
//  The shared enums that connect content selection, mood check-ins,
//  and the three-moments architecture.
//

import Foundation

// MARK: - Moment of the day

/// The bestill day has three moments: Morning, Midday, Evening.
/// Each one carries its own complete triptych (verse + quote + word),
/// drawn from the same content lists with a per-moment offset.
enum Moment: String, Codable, CaseIterable, Hashable {
    case morning, midday, evening

    /// Display label for the eyebrow ("— MORNING —").
    var label: String {
        switch self {
        case .morning: return "Morning"
        case .midday:  return "Midday"
        case .evening: return "Evening"
        }
    }

    /// Default reminder time ("7:00", "12:00", "20:00") used by the
    /// notifications screen.
    var defaultTime: String {
        switch self {
        case .morning: return "7:00"
        case .midday:  return "12:00"
        case .evening: return "20:00"
        }
    }

    /// Index used when offsetting the position cursors. Morning gets +0,
    /// midday +1, evening +2 — guaranteeing distinct content for each.
    var offset: Int {
        switch self {
        case .morning: return 0
        case .midday:  return 1
        case .evening: return 2
        }
    }
}

// MARK: - User mood (1-5 slider)

/// A 5-step mood the user reports at the start of each moment.
/// Maps to an `influence` that shapes content selection.
enum Mood: String, Codable, CaseIterable, Hashable {
    case terrible, bad, okay, good, amazing

    /// 1...5, used by the mood slider.
    var value: Int {
        switch self {
        case .terrible: return 1
        case .bad:      return 2
        case .okay:     return 3
        case .good:     return 4
        case .amazing:  return 5
        }
    }

    static func from(value: Int) -> Mood {
        switch max(1, min(5, value)) {
        case 1:  return .terrible
        case 2:  return .bad
        case 3:  return .okay
        case 4:  return .good
        default: return .amazing
        }
    }

    /// Capitalised label for display ("Terrible", "Okay", …).
    var label: String { rawValue.capitalized }

    /// Single emoji shown in the mood check-in.
    var emoji: String {
        switch self {
        case .terrible: return "😔"
        case .bad:      return "🙁"
        case .okay:     return "😐"
        case .good:     return "🙂"
        case .amazing:  return "😊"
        }
    }

    /// The narrative direction this mood pushes content toward.
    /// Used by `MoodService` when picking categories.
    var influence: ContentInfluence {
        switch self {
        case .terrible, .bad: return .consolation
        case .okay:           return .neutral
        case .good, .amazing: return .gratitude
        }
    }
}

/// One mood check-in record. Stored per-moment per-day so the user can
/// see their week at a glance in the profile.
struct ActiveMood: Codable, Hashable {
    let moment: Moment
    let mood: Mood
    let recordedAt: Date
}

enum ContentInfluence: String, Codable {
    case consolation
    case neutral
    case gratitude
}

// MARK: - Content categories (themes)

/// The 17 themes the app organises content into. Used by both the library
/// (theme picker) and the mood-aware selection (which routes a mood to
/// a ranked list of preferred categories).
enum ContentCategory: String, Codable, CaseIterable, Hashable {
    case peace
    case hope
    case joy
    case presence
    case healing
    case lament
    case gratitude
    case awe
    case love
    case mercy
    case surrender
    case wisdom
    case strength
    case hunger
    case justice
    case trust
    case wonder

    /// Backwards-compatibility for the `cat` field in older content files,
    /// which used a smaller set of categories. Anything unknown maps to peace.
    case grace, faith, identity, purpose, courage, prayer, obedience

    var label: String { rawValue.capitalized }
}
