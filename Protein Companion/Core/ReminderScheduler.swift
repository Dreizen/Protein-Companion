import Foundation
import UserNotifications

/// Local reminders for meals not logged yet today. Each fires at the hour the user usually logs
/// that meal (the median of the last 14 days), or the default hour until there is enough history.
/// Quiet hours apply to Pro users. Refreshed when the log, the settings or the app's active state change.
@MainActor
enum ReminderScheduler {
    private static let prefix = "meal-reminder-"

    static func refresh(_ profile: Profile, entries: [FoodEntry], hasPro: Bool, now: Date = .now) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard profile.hasOnboarded, profile.reminderEnabled else { return }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let logged = Set(entries.filter { $0.date == today }.map(\.meal))
        let missing = profile.mealSlots.filter { !logged.contains($0) }
        guard !missing.isEmpty else { return }
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }

        let target = ProteinTarget.dailyGrams(for: profile)
        for slot in missing {
            let hour = learnedHour(for: slot, entries: entries, now: now, calendar: calendar) ?? slot.reminderHour
            if hasPro && profile.isQuiet(hour: hour) { continue }
            guard let fire = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: now), fire > now else { continue }

            let content = UNMutableNotificationContent()
            content.title = "\(slot.title) check-in"
            content.body = "Your target is \(target.gramsText) g a day. Log \(slot.title.lowercased()) to keep your muscle on track."
            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: prefix + slot.rawValue, content: content, trigger: trigger))
        }
    }

    /// Median hour this meal was logged over the last 14 days. Nil until there are three entries.
    /// Not isolated to the main actor, so the rule can be checked without a notification centre.
    nonisolated static func learnedHour(for slot: MealSlot, entries: [FoodEntry], now: Date, calendar: Calendar) -> Int? {
        let cutoff = calendar.date(byAdding: .day, value: -14, to: now) ?? now
        let hours = entries
            .filter { $0.meal == slot && $0.createdAt >= cutoff }
            .map { calendar.component(.hour, from: $0.createdAt) }
            .sorted()
        guard hours.count >= 3 else { return nil }
        return hours[hours.count / 2]
    }
}
