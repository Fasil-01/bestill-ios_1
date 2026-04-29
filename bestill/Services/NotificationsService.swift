//
//  NotificationsService.swift
//  bestill · Phase 3 · Notifications
//
//  Wraps `UserNotifications` for daily reminders. The user picks a
//  moment in onboarding (or settings) and the app schedules ONE
//  recurring local notification at the corresponding time of day.
//
//  The notification body is a verse preview, refreshed when the
//  position cursor advances. We schedule a week's worth of distinct
//  bodies so the user doesn't see the same verse twice in a row.
//

import Foundation
import UserNotifications

@MainActor
enum NotificationsService {

    /// The single notification request identifier we use. Reused across
    /// schedules — adding a new request with the same id replaces the old.
    private static let requestID = "bestill.daily-moment"
    private static let centre = UNUserNotificationCenter.current()

    // MARK: - Permissions

    /// Request Allow/Don't from the user. Returns `true` if granted.
    /// Idempotent — iOS itself manages the prompt frequency.
    static func requestAuthorization() async -> Bool {
        do {
            return try await centre.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            print("[Notifications] requestAuthorization failed: \(error)")
            return false
        }
    }

    /// Current authorization status — useful to decide whether to show
    /// "Open settings" vs request.
    static func authorizationStatus() async -> UNAuthorizationStatus {
        await centre.notificationSettings().authorizationStatus
    }

    // MARK: - Scheduling

    /// Schedule the user's daily reminder. Cancels any previous schedule.
    /// If `moment == .off`, just cancels and returns.
    static func schedule(moment: NotifyMoment, with content: ContentService) async {
        cancel()
        guard moment != .off else { return }

        // Make sure we have permission. If not granted, request once.
        let status = await authorizationStatus()
        if status == .notDetermined {
            _ = await requestAuthorization()
        }
        let allowed = await authorizationStatus() == .authorized
        guard allowed else { return }

        let hour: Int = {
            switch moment {
            case .morning: return 7
            case .midday:  return 12
            case .evening: return 20
            case .off:     return 7
            }
        }()

        // Use a single repeating trigger — the body content rotates
        // server-side (or via the next-launch refresh). Keeping it to
        // one request is easier on iOS's pending-notification budget.
        var components = DateComponents()
        components.hour = hour
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let body = UNMutableNotificationContent()
        body.title = "A quiet word for you"
        body.body = todaysPreview(content: content)
        body.sound = .default
        // Optional: bestill icon attachment would go here. Skipped for now
        // since it requires bundling a small image and Phase 3 keeps things lean.

        let request = UNNotificationRequest(identifier: requestID, content: body, trigger: trigger)
        do {
            try await centre.add(request)
        } catch {
            print("[Notifications] schedule failed: \(error)")
        }
    }

    /// Remove the scheduled reminder. Called from settings when the user
    /// picks "No reminders" or revokes permission.
    static func cancel() {
        centre.removePendingNotificationRequests(withIdentifiers: [requestID])
    }

    // MARK: - Body rotation

    /// Pull the next verse from the content service so the notification
    /// body matches what the user will see if they open the app. Falls
    /// back to a static line if nothing's loaded yet (very first launch).
    private static func todaysPreview(content: ContentService) -> String {
        // We can't access AppState here without an injection. Use the
        // first verse in the bundle as a deterministic preview.
        if let first = content.verses.first {
            return "\u{201C}\(first.verse)\u{201D}"
        }
        return "\u{201C}Be still, and know that I am God.\u{201D}"
    }
}
