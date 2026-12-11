import Foundation

extension Double {
    /// Whole number for display, e.g. "130".
    var gramsText: String { String(Int(rounded())) }

    /// One decimal place for display, e.g. "12.6".
    var oneDecimal: String { String(format: "%.1f", self) }
}

enum ProteinTarget {
    static let minimumGrams = 50.0

    /// Daily protein target in grams, rounded to the nearest 5 g.
    static func dailyGrams(for profile: Profile) -> Double {
        let raw = profile.weightKg * profile.goal.gramsPerKg
        return max(minimumGrams, (raw / 5).rounded() * 5)
    }

    static func perSlotGrams(daily: Double, slots: Int) -> Double {
        guard slots > 0 else { return daily }
        return (daily / Double(slots)).rounded()
    }

    static func formula(for profile: Profile) -> String {
        String(format: "%.1f kg × %.1f g per kg", profile.weightKg, profile.goal.gramsPerKg)
    }

    /// Protein eaten per day, keyed by the start of each day.
    static func dailyTotals(_ entries: [FoodEntry]) -> [Date: Double] {
        Dictionary(grouping: entries, by: \.date).mapValues { $0.reduce(0) { $0 + $1.protein } }
    }

    /// Consecutive days on target, ending today. An unfinished today does not break the streak.
    static func streak(totals: [Date: Double], target: Double,
                       today: Date = .now, calendar: Calendar = .current) -> Int {
        var day = calendar.startOfDay(for: today)
        if (totals[day] ?? 0) < target {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var count = 0
        while (totals[day] ?? 0) >= target {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }
}
