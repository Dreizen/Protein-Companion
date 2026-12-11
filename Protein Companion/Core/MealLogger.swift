import Foundation
import SwiftData

/// The one place a food is saved to the log, so Apple Health receives every entry when sync is on.
@MainActor
enum MealLogger {
    static func save(name: String, grams: Double, protein: Double, meal: MealSlot,
                     into context: ModelContext, healthEnabled: Bool, at date: Date = .now) {
        context.insert(FoodEntry(date: date, meal: meal, name: name, grams: grams, protein: protein))
        guard healthEnabled else { return }
        Task { await HealthSync.writeProtein(grams: protein, at: date) }
    }
}
