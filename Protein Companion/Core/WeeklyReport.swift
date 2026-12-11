import Foundation

/// Seven-day summary for the Pro weekly report. Built on the device from stored entries.
struct WeeklyReport {
    struct Day: Identifiable {
        let date: Date
        let grams: Double

        var id: Date { date }
    }

    struct SlotShare: Identifiable {
        let slot: MealSlot
        let averageGrams: Double

        var id: MealSlot { slot }
    }

    let days: [Day]
    let target: Double
    let slots: [SlotShare]
    /// Change from the first to the last weigh-in this week, in the user's unit. Nil with fewer than two.
    let weightChange: Double?
    let weightUnit: String

    var averageGrams: Double {
        days.reduce(0) { $0 + $1.grams } / Double(max(days.count, 1))
    }

    var daysOnTarget: Int {
        days.filter { $0.grams >= target }.count
    }

    var strongestSlot: SlotShare? {
        slots.max { $0.averageGrams < $1.averageGrams }
    }

    var weakestSlot: SlotShare? {
        slots.min { $0.averageGrams < $1.averageGrams }
    }

    var shareText: String {
        var lines = [
            "My protein week",
            "Average \(averageGrams.gramsText) g a day against a \(target.gramsText) g target.",
            "On target \(daysOnTarget) of \(days.count) days."
        ]
        if let strongest = strongestSlot {
            lines.append("Strongest meal: \(strongest.slot.title.lowercased()).")
        }
        if let change = weightChange {
            let sign = change >= 0 ? "+" : ""
            lines.append("Weight change: \(sign)\(change.oneDecimal) \(weightUnit).")
        }
        return lines.joined(separator: "\n")
    }

    static func build(entries: [FoodEntry], weights: [WeightEntry], profile: Profile,
                      today: Date = .now, calendar: Calendar = .current) -> WeeklyReport {
        let start = calendar.startOfDay(for: today)
        let window = Array((0..<7).compactMap { calendar.date(byAdding: .day, value: -$0, to: start) }.reversed())
        let inWindow = Set(window)

        let totals = ProteinTarget.dailyTotals(entries)
        let days = window.map { Day(date: $0, grams: totals[$0] ?? 0) }

        let weekEntries = entries.filter { inWindow.contains($0.date) }
        let slots = profile.mealSlots.map { slot in
            let grams = weekEntries.filter { $0.meal == slot }.reduce(0) { $0 + $1.protein }
            return SlotShare(slot: slot, averageGrams: grams / Double(window.count))
        }

        let weekWeights = weights
            .filter { inWindow.contains(calendar.startOfDay(for: $0.date)) }
            .sorted { $0.date < $1.date }
        var change: Double?
        if let first = weekWeights.first, let last = weekWeights.last, weekWeights.count >= 2 {
            change = profile.displayWeight(kg: last.kg) - profile.displayWeight(kg: first.kg)
        }

        return WeeklyReport(
            days: days,
            target: ProteinTarget.dailyGrams(for: profile),
            slots: slots,
            weightChange: change,
            weightUnit: profile.weightUnit
        )
    }
}
