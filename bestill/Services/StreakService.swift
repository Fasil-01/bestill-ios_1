//
//  StreakService.swift
//  bestill
//
//  The "Brain" referenced in `StreakState.swift`. Owns all rules for
//  advancing, preserving, and resetting the user's daily-practice streak.
//  Pure logic, no UI — call `recordCompletion(moment:in:)` from the
//  prayer "Amen" handler (or any future completion site) and let this
//  type decide what happens to `state.streak`.
//
//  Policy (matches the comment in `StreakState.swift`):
//    • Already completed today → no-op (same day, double-touch is free).
//    • Last completion was yesterday → streak alive, increment.
//    • Last completion was 2 days ago AND grace unused → forgive the
//      missed day, increment, mark grace consumed.
//    • Last completion was 2 days ago AND grace already used → reset to 1.
//    • Last completion was 3+ days ago → reset to 1.
//    • No prior completion → reset to 1 (treated like "long absence").
//
//  Grace replenishes only when the streak fully resets. One forgive per
//  streak; the user then has a clean ledger for the next miss.
//

import Foundation

enum StreakService {

    /// Resolution chosen by `recordCompletion` for the day's first amen.
    /// Made internal-fileprivate so unit tests can read it via `resolve(_:_:)`.
    enum Resolution: Equatable {
        case increment              // alive: completed today or yesterday
        case incrementWithGrace     // 2-day gap, grace available — forgive
        case reset                  // 3+ day gap, or grace already burned
    }

    /// Record today's completion and mutate `state.streak` per the policy
    /// described above. Idempotent for repeat completions on the same day.
    @MainActor
    static func recordCompletion(moment: Moment, in state: AppState) {
        let today = AppState.todayKey()

        // Always mark this moment done — drives the three-dot indicator
        // even when the streak counter itself doesn't change.
        state.streak.momentsCompletedToday.insert(moment)

        // First completion of the day already counted? Nothing to advance.
        guard state.streak.lastCompletedDate != today else { return }

        switch resolve(streak: state.streak, today: today) {
        case .increment:
            state.streak.current += 1
        case .incrementWithGrace:
            state.streak.current += 1
            state.streak.gracePeriodUsed = true
        case .reset:
            state.streak.current = 1
            state.streak.streakStartDate = today
            state.streak.gracePeriodUsed = false
        }

        state.streak.lastCompletedDate = today
        state.streak.best = max(state.streak.best, state.streak.current)
    }

    /// Pure resolution from a streak snapshot — no mutation. Exposed so
    /// tests and overlays can preview "what would happen" without touching
    /// real state. The `today` argument is an ISO `yyyy-MM-dd` string in
    /// the user's local time zone (use `AppState.todayKey()`).
    static func resolve(streak: StreakState, today: String) -> Resolution {
        guard let last = streak.lastCompletedDate else {
            return .reset
        }
        let yesterday   = StreakState.dateOffset(today: today, days: -1)
        let twoDaysAgo  = StreakState.dateOffset(today: today, days: -2)

        if last == yesterday {
            return .increment
        }
        if last == twoDaysAgo && !streak.gracePeriodUsed {
            return .incrementWithGrace
        }
        return .reset
    }
}
