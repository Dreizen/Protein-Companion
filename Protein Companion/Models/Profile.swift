import Foundation
import Observation

enum ProteinGoal: String, Codable, CaseIterable, Identifiable {
    case loseWeight, maintain, buildMuscle

    var id: String { rawValue }

    var title: String {
        switch self {
        case .loseWeight: return "Lose weight"
        case .maintain: return "Maintain"
        case .buildMuscle: return "Build muscle"
        }
    }

    var detail: String {
        switch self {
        case .loseWeight: return "Eat enough protein so most of the loss comes from fat."
        case .maintain: return "Hold your weight and the muscle you have."
        case .buildMuscle: return "Support strength training and muscle gain."
        }
    }

    /// Grams of protein per kilogram of body weight per day.
    var gramsPerKg: Double {
        switch self {
        case .loseWeight, .buildMuscle: return 1.6
        case .maintain: return 1.2
        }
    }
}

enum Appetite: String, Codable, CaseIterable, Identifiable {
    case normal, small

    var id: String { rawValue }

    var title: String {
        switch self {
        case .normal: return "Normal"
        case .small: return "Small"
        }
    }

    var detail: String {
        switch self {
        case .normal: return "Three meals a day feels right."
        case .small: return "I eat small amounts, so the target is split over four meals."
        }
    }
}

struct Profile: Codable, Equatable {
    static let poundsPerKilogram = 2.20462

    var weightKg = 70.0
    var usesPounds = true
    var goal = ProteinGoal.loseWeight
    var appetite = Appetite.normal
    var reminderEnabled = false
    var quietHoursEnabled = false
    var quietStartHour = 22
    var quietEndHour = 7
    var healthEnabled = false
    var hasOnboarded = false

    init() {}

    /// Older saved profiles lack the newer fields, so every field falls back to its default.
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        weightKg = try values.decodeIfPresent(Double.self, forKey: .weightKg) ?? 70
        usesPounds = try values.decodeIfPresent(Bool.self, forKey: .usesPounds) ?? true
        goal = try values.decodeIfPresent(ProteinGoal.self, forKey: .goal) ?? .loseWeight
        appetite = try values.decodeIfPresent(Appetite.self, forKey: .appetite) ?? .normal
        reminderEnabled = try values.decodeIfPresent(Bool.self, forKey: .reminderEnabled) ?? false
        quietHoursEnabled = try values.decodeIfPresent(Bool.self, forKey: .quietHoursEnabled) ?? false
        quietStartHour = try values.decodeIfPresent(Int.self, forKey: .quietStartHour) ?? 22
        quietEndHour = try values.decodeIfPresent(Int.self, forKey: .quietEndHour) ?? 7
        healthEnabled = try values.decodeIfPresent(Bool.self, forKey: .healthEnabled) ?? false
        hasOnboarded = try values.decodeIfPresent(Bool.self, forKey: .hasOnboarded) ?? false
    }

    var weightUnit: String { usesPounds ? "lb" : "kg" }

    func displayWeight(kg: Double) -> Double {
        usesPounds ? kg * Self.poundsPerKilogram : kg
    }

    func kilograms(fromDisplay value: Double) -> Double {
        usesPounds ? value / Self.poundsPerKilogram : value
    }

    /// Meal slots the daily target is split over.
    var mealSlots: [MealSlot] {
        appetite == .small ? MealSlot.allCases : [.breakfast, .lunch, .dinner]
    }

    /// Whether a reminder at this hour falls inside quiet hours. Quiet hours may wrap past midnight.
    func isQuiet(hour: Int) -> Bool {
        guard quietHoursEnabled, quietStartHour != quietEndHour else { return false }
        if quietStartHour < quietEndHour {
            return (quietStartHour..<quietEndHour).contains(hour)
        }
        return hour >= quietStartHour || hour < quietEndHour
    }

    static func hourLabel(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}

/// Keeps the profile in UserDefaults; it is small and has no relations.
@MainActor
@Observable
final class ProfileStore {
    private static let key = "profile.v1"

    var profile: Profile {
        didSet { save() }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(Profile.self, from: data) {
            profile = saved
        } else {
            profile = Profile()
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        UserDefaults.standard.set(data, forKey: Self.key)
    }
}
