//
//  StreakState.swift
//  bestill
//
//  Tracks the user's daily practice. The completion logic (the "Brain"
//  in the prototype) lives in `StreakService` — this file is just data.
//

import Foundation

struct StreakState: Codable, Hashable {

    /// Days in a row the user has completed at least one moment.
    /// Counted forward from `streakStartDate`.
    var current: Int = 0

    /// All-time best.
    var best: Int = 0

    /// ISO date (YYYY-MM-DD) of the streak's first day.
    var streakStartDate: String? = nil

    /// ISO date of the most recent completion. If this is yesterday or
    /// today, the streak is alive; if it's older, grace-period logic decides.
    var lastCompletedDate: String? = nil

    /// ISO date of the last app launch. Used by `rolloverIfNewDay()`
    /// in `AppState` to clear today's mood and moments at midnight.
    var lastBootDate: String? = nil

    /// Which moments the user has completed today. A set so we can render
    /// the three dots above the homescreen filled or empty.
    var momentsCompletedToday: Set<Moment> = []

    /// `true` if the user used their grace day to recover from one missed
    /// day. The streak does NOT reset for one missed day; it does for two.
    var gracePeriodUsed: Bool = false
}

extension StreakState {
    static let empty = StreakState()

    /// The streak is "alive" if the user completed it today or yesterday.
    func isAlive(today: String) -> Bool {
        guard let last = lastCompletedDate else { return false }
        if last == today { return true }
        // yesterday?
        let yesterday = Self.dateOffset(today: today, days: -1)
        return last == yesterday
    }

    /// Helper to get yesterday's ISO date string.
    static func dateOffset(today: String, days: Int) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = .current
        guard let date = f.date(from: today) else { return today }
        let shifted = Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
        return f.string(from: shifted)
    }
}
