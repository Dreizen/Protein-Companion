import Foundation
import SwiftData

/// One food inside a saved meal.
struct SavedFood: Codable, Hashable {
    var name: String
    var grams: Double
    var protein: Double
}

/// A favorite meal: re-logged in one tap from the Add food sheet.
@Model
final class SavedMeal {
    var name: String
    var mealRaw: String
    var foodsData: Data
    var createdAt: Date

    var meal: MealSlot {
        MealSlot(rawValue: mealRaw) ?? .snack
    }

    var foods: [SavedFood] {
        get { (try? JSONDecoder().decode([SavedFood].self, from: foodsData)) ?? [] }
        set { foodsData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var protein: Double {
        foods.reduce(0) { $0 + $1.protein }
    }

    init(name: String, meal: MealSlot, foods: [SavedFood]) {
        self.name = name
        self.mealRaw = meal.rawValue
        self.foodsData = (try? JSONEncoder().encode(foods)) ?? Data()
        self.createdAt = .now
    }
}
