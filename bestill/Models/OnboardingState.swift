//
//  OnboardingState.swift
//  bestill
//
//  Captures the user's answers from the 36-screen onboarding flow.
//  Separated from `AppState` so it can be passed cleanly to the streak
//  screen, the snapshot summary, and the mood-aware selection logic.
//

import Foundation

struct OnboardingState: Codable, Hashable {

    /// The user's first name, asked on slide 4. Optional — if they skip
    /// it, we use "friend" as a fallback throughout the app.
    var name: String? = nil

    /// Slide 9 — what does stillness feel like to you?
    var q1: Q1Answer? = nil

    /// Slide 11 — how often do you pray?
    var q2: Q2Answer? = nil

    /// Slide 13 — what is the hardest part right now?
    var q3: Q3Answer? = nil

    /// Slide 5 — age range, used to tailor copy ("speak to you, not past you").
    var ageRange: AgeRange? = nil

    /// Slide 6 — sex, used to tailor pronoun-bearing copy and the
    /// pastoral voice across the rest of the app. Optional — the user
    /// can skip and the rest of the app stays sex-agnostic.
    var sex: Sex? = nil

    /// Slide 7 — self-reported phone hours per day, used in the
    /// reflection screen ("you are looking for stillness in a phone-saturated life").
    var phoneHours: Int? = nil

    /// Slide 16 — denomination, used to tailor copy in slide 17 (Bible
    /// translation defaults).
    var denomination: Denomination? = nil

    /// Slide 17 — preferred Bible translation. Defaults are inferred from
    /// the denomination but the user can override.
    var bibleTranslation: BibleTranslation? = nil

    /// Slide 18 — chips picked from "what's weighing on your heart".
    var heart: Set<Heart> = []

    /// Slide 29 — how committed do you feel today?
    var commitment: Commitment? = nil

    /// Slide 32 — when shall we call on you?
    var notifyMoment: NotifyMoment? = nil

    /// Slide 34 — the first theme the user picked.
    var firstCategory: ContentCategory? = nil

    /// True once the user finishes the flow (or skips to the paywall).
    var completed: Bool = false

    /// The slide number the user last saw, in case they bail mid-flow
    /// and the next launch resumes them.
    var lastSeenStep: Int = 1

    /// One-time flag for the journey's first-launch swipe coach. The
    /// reader shows a gentle "swipe up" hint at the bottom of Station 1
    /// until the user advances past it once; from then on the regular
    /// JourneyDownCue takes over and this stays `true` forever.
    var swipeCoachShown: Bool = false
}

extension OnboardingState {
    static let empty = OnboardingState()

    /// The display name with safe fallback for header copy.
    var displayName: String {
        if let n = name?.trimmingCharacters(in: .whitespaces), !n.isEmpty { return n }
        return "friend"
    }
}

// MARK: - Enums

enum Q1Answer: String, Codable, CaseIterable {
    case possible, rare, elusive, unknown

    /// The bold-ended option title (e.g. "Possible.")
    var title: String {
        switch self {
        case .possible: return "Possible."
        case .rare:     return "Rare."
        case .elusive:  return "Elusive."
        case .unknown:  return "Unknown."
        }
    }
    /// The italic descriptor below the title.
    var descriptor: String {
        switch self {
        case .possible: return "I know it when I find it."
        case .rare:     return "Only on the good days."
        case .elusive:  return "It slips away when I reach for it."
        case .unknown:  return "I have forgotten what it feels like."
        }
    }
}

enum Q2Answer: String, Codable, CaseIterable {
    case daily, weekly, rarely, never

    var title: String {
        switch self {
        case .daily:  return "Daily."
        case .weekly: return "Weekly."
        case .rarely: return "Rarely."
        case .never:  return "Almost never."
        }
    }
    var descriptor: String {
        switch self {
        case .daily:  return "It is a habit, even when it's mechanical."
        case .weekly: return "Sometimes — when I remember."
        case .rarely: return "Mostly in hard times."
        case .never:  return "Prayer hasn't really been part of my life."
        }
    }
}

enum Q3Answer: String, Codable, CaseIterable {
    case distance, time, scripture, doubt

    var title: String {
        switch self {
        case .distance:  return "God feels far."
        case .time:      return "I can't find time."
        case .scripture: return "Scripture is hard."
        case .doubt:     return "I am wrestling with doubt."
        }
    }
    var descriptor: String {
        switch self {
        case .distance:  return "I want to feel God's nearness again."
        case .time:      return "Life moves too fast for stillness."
        case .scripture: return "I struggle to understand what I read."
        case .doubt:     return "Some days I am not sure what I believe."
        }
    }
}

enum AgeRange: String, Codable, CaseIterable {
    case teen     = "13-19"
    case twenties = "20-29"
    case thirties = "30-39"
    case forties  = "40-49"
    case fifty    = "50+"

    var label: String {
        switch self {
        case .teen:     return "13–19"
        case .twenties: return "20–29"
        case .thirties: return "30–39"
        case .forties:  return "40–49"
        case .fifty:    return "50 and up"
        }
    }
}

enum Sex: String, Codable, CaseIterable {
    case male, female

    var label: String {
        switch self {
        case .male:   return "Male"
        case .female: return "Female"
        }
    }
}

enum Denomination: String, Codable, CaseIterable {
    case catholic, protestant, orthodox, other

    var label: String {
        switch self {
        case .catholic:    return "Catholic"
        case .protestant:  return "Protestant"
        case .orthodox:    return "Orthodox"
        case .other:       return "Other / just Christian"
        }
    }
}

/// The Bible translations offered on slide 17.
/// Defaults are pre-selected based on denomination.
enum BibleTranslation: String, Codable, CaseIterable {
    case niv        // New International Version (Protestant default)
    case esv        // English Standard Version
    case kjv        // King James Version
    case nrsv       // New Revised Standard Version
    case nabre      // New American Bible (Catholic default)
    case ob         // Orthodox Study Bible (Orthodox default)

    var label: String {
        switch self {
        case .niv:   return "NIV"
        case .esv:   return "ESV"
        case .kjv:   return "KJV"
        case .nrsv:  return "NRSV"
        case .nabre: return "NABRE"
        case .ob:    return "Orthodox Study"
        }
    }

    /// The descriptor under each chip ("modern · widely-read", etc.)
    var descriptor: String {
        switch self {
        case .niv:   return "modern · widely-read"
        case .esv:   return "literal · evangelical"
        case .kjv:   return "classic · poetic"
        case .nrsv:  return "scholarly · ecumenical"
        case .nabre: return "Catholic standard"
        case .ob:    return "Orthodox standard"
        }
    }

    /// The default translation for a given denomination.
    static func defaultFor(_ denom: Denomination?) -> BibleTranslation {
        switch denom {
        case .catholic:   return .nabre
        case .orthodox:   return .ob
        case .protestant, .other, .none: return .niv
        }
    }
}

enum Heart: String, Codable, CaseIterable, Hashable {
    case anxiety, doubt, loneliness, depression, grief, guilt, purpose, none

    var label: String {
        switch self {
        case .anxiety:    return "Anxiety"
        case .doubt:      return "Doubt"
        case .loneliness: return "Loneliness"
        case .depression: return "Depression"
        case .grief:      return "Grief"
        case .guilt:      return "Guilt or shame"
        case .purpose:    return "Purpose"
        case .none:       return "Nothing specific"
        }
    }
}

enum Commitment: String, Codable, CaseIterable {
    case extreme   // "Extremely committed"
    case strong    // "Strongly committed"
    case moderate  // "Moderately — I'll try"
    case trying    // "Just trying it"

    /// The full italic line shown on the commitment card.
    /// `**emphasis**` markers are converted to bold-italic at render time.
    var label: String {
        switch self {
        case .extreme:  return "**Extremely** committed."
        case .strong:   return "**Strongly** committed."
        case .moderate: return "**Moderately** — I will try."
        case .trying:   return "Just **trying it**."
        }
    }

    /// The mirror response on slide 30.
    var mirror: String {
        switch self {
        case .extreme:  return "Good. Come with everything you have."
        case .strong:   return "That's the right posture. Let's go."
        case .moderate: return "Honesty is a better start than certainty."
        case .trying:   return "Trying is enough. Today, trying is everything."
        }
    }

    /// The caption underneath the mirror.
    var caption: String {
        switch self {
        case .extreme:  return "Extreme commitment is how habits are born. We'll be here every day."
        case .strong:   return "You're ready. We'll be here every day."
        case .moderate: return "Moderate is still movement. Come as you are."
        case .trying:   return "No pressure. Just come back tomorrow."
        }
    }
}

enum NotifyMoment: String, Codable, CaseIterable {
    case morning, midday, evening, off

    var label: String {
        switch self {
        case .morning: return "Morning"
        case .midday:  return "Midday"
        case .evening: return "Evening"
        case .off:     return "No reminders"
        }
    }
    /// "7:00", "12:00", "20:00", or "—" for off.
    var time: String {
        switch self {
        case .morning: return "7:00"
        case .midday:  return "12:00"
        case .evening: return "20:00"
        case .off:     return "—"
        }
    }
}
