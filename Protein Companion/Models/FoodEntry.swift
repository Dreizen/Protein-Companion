import Foundation
import SwiftData

enum MealSlot: String, Codable, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .lunch: return "Lunch"
        case .dinner: return "Dinner"
        case .snack: return "Snack"
        }
    }

    var symbol: String {
        switch self {
        case .breakfast: return "sunrise"
        case .lunch: return "sun.max"
        case .dinner: return "moon.stars"
        case .snack: return "leaf"
        }
    }

    /// The hour the reminder for this meal goes out.
    var reminderHour: Int {
        switch self {
        case .breakfast: return 9
        case .lunch: return 13
        case .dinner: return 18
        case .snack: return 16
        }
    }

    /// The meal most likely being eaten at the given time.
    static func suggested(at date: Date = .now) -> MealSlot {
        switch Calendar.current.component(.hour, from: date) {
        case ..<11: return .breakfast
        case 11..<16: return .lunch
        case 16..<21: return .dinner
        default: return .snack
        }
    }
}

/// One food eaten on a day. `date` is the start of the day it counts toward.
@Model
final class FoodEntry {
    var date: Date
    var mealRaw: String
    var name: String
    var grams: Double
    var protein: Double
    var createdAt: Date

    var meal: MealSlot {
        get { MealSlot(rawValue: mealRaw) ?? .snack }
        set { mealRaw = newValue.rawValue }
    }

    init(date: Date, meal: MealSlot, name: String, grams: Double, protein: Double) {
        self.date = Calendar.current.startOfDay(for: date)
        self.mealRaw = meal.rawValue
        self.name = name
        self.grams = grams
        self.protein = protein
        self.createdAt = .now
    }
}

@Model
final class WeightEntry {
    var date: Date
    var kg: Double

    init(date: Date, kg: Double) {
        self.date = date
        self.kg = kg
    }
}
