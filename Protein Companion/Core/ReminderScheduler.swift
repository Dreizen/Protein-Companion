import Foundation
import UserNotifications

/// One repeating local notification a day, at the hour the user picked.
enum ReminderScheduler {
    private static let identifier = "daily-protein-reminder"

    static func apply(_ profile: Profile) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard profile.hasOnboarded, profile.reminderEnabled else { return }

        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return }

        let content = UNMutableNotificationContent()
        content.title = "Protein check-in"
        content.body = "Your target is \(ProteinTarget.dailyGrams(for: profile).gramsText) g today. Log a meal to keep your muscle on track."

        var time = DateComponents()
        time.hour = profile.reminderHour
        time.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }
}
