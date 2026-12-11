import Foundation
import SwiftData

/// Deletes everything this app stores on the iPhone and starts again from onboarding.
/// Apple Health data belongs to the user and is never deleted from here.
@MainActor
enum DataReset {
    static func eraseAll(in context: ModelContext, profileStore: ProfileStore) throws {
        for entry in try context.fetch(FetchDescriptor<FoodEntry>()) {
            context.delete(entry)
        }
        for weight in try context.fetch(FetchDescriptor<WeightEntry>()) {
            context.delete(weight)
        }
        for meal in try context.fetch(FetchDescriptor<SavedMeal>()) {
            context.delete(meal)
        }
        try context.save()

        // The widget reads its own container, so clear its snapshot and drop the reminders too.
        WidgetSync.publish(eaten: 0, target: 0)
        Task { await ReminderScheduler.refresh(Profile(), entries: [], hasPro: false) }
        profileStore.profile = Profile()
    }
}
