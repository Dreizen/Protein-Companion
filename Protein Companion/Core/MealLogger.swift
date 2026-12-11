import Foundation
import SwiftData

/// The one place a food is saved to the log, so Apple Health receives every entry when sync is on.
/// It returns the entry it inserted, so a caller can offer an undo for a one-tap log.
@MainActor
enum MealLogger {
    @discardableResult
    static func save(name: String, grams: Double, protein: Double, meal: MealSlot,
                     into context: ModelContext, healthEnabled: Bool,
                     at date: Date = .now) -> FoodEntry {
        let entry = FoodEntry(date: date, meal: meal, name: name, grams: grams, protein: protein)
        context.insert(entry)
        if healthEnabled {
            Task { await HealthSync.writeProtein(grams: protein, at: date) }
        }
        return entry
    }
}
