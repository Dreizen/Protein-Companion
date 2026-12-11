//
//  Protein_CompanionTests.swift
//  Protein CompanionTests
//

import Foundation
import Testing
@testable import Protein_Companion

struct ProteinTargetTests {

    @Test func loseWeightUsesOnePointSixGramsPerKilo() {
        var profile = Profile()
        profile.weightKg = 80
        profile.goal = .loseWeight
        #expect(ProteinTarget.dailyGrams(for: profile) == 130)
    }

    @Test func maintainUsesOnePointTwoGramsPerKiloRoundedToFive() {
        var profile = Profile()
        profile.weightKg = 70
        profile.goal = .maintain
        #expect(ProteinTarget.dailyGrams(for: profile) == 85)
    }

    @Test func neverGoesBelowMinimum() {
        var profile = Profile()
        profile.weightKg = 20
        profile.goal = .maintain
        #expect(ProteinTarget.dailyGrams(for: profile) == ProteinTarget.minimumGrams)
    }

    @Test func splitsAcrossMeals() {
        #expect(ProteinTarget.perSlotGrams(daily: 130, slots: 4) == 33)
    }

    @Test func poundsRoundTripToKilograms() {
        var profile = Profile()
        profile.usesPounds = true
        let kg = profile.kilograms(fromDisplay: profile.displayWeight(kg: 80))
        #expect(abs(kg - 80) < 0.0001)
    }
}

struct RuleMealParserTests {

    @Test func countsEggsAsServings() {
        let items = RuleMealParser.parse("2 eggs")
        #expect(items.count == 1)
        #expect(items.first?.name == "Egg, whole")
        #expect(items.first?.grams == 100)
        #expect(items.first?.protein == 12.6)
    }

    @Test func readsExplicitGrams() {
        let items = RuleMealParser.parse("200 g chicken breast")
        #expect(items.first?.grams == 200)
        #expect(items.first?.protein == 62)
    }

    @Test func splitsPhrasesOnAnd() {
        let items = RuleMealParser.parse("eggs and toast")
        #expect(items.count == 2)
    }

    @Test func ignoresUnknownFoods() {
        #expect(RuleMealParser.parse("a pizza").isEmpty)
    }
}

struct StreakTests {
    private let calendar = Calendar(identifier: .gregorian)

    private func day(_ offset: Int, from today: Date) -> Date {
        calendar.date(byAdding: .day, value: -offset, to: today) ?? today
    }

    @Test func countsConsecutiveDaysEndingToday() {
        let today = calendar.startOfDay(for: Date(timeIntervalSince1970: 1_800_000_000))
        let totals: [Date: Double] = [
            day(0, from: today): 130,
            day(1, from: today): 130,
            day(2, from: today): 130,
            day(3, from: today): 10
        ]
        let streak = ProteinTarget.streak(totals: totals, target: 120, today: today, calendar: calendar)
        #expect(streak == 3)
    }

    @Test func unfinishedTodayDoesNotBreakStreak() {
        let today = calendar.startOfDay(for: Date(timeIntervalSince1970: 1_800_000_000))
        let totals: [Date: Double] = [
            day(1, from: today): 130,
            day(2, from: today): 130
        ]
        let streak = ProteinTarget.streak(totals: totals, target: 120, today: today, calendar: calendar)
        #expect(streak == 2)
    }
}


struct QuietHoursTests {

    @Test func quietHoursWrapPastMidnight() {
        var profile = Profile()
        profile.quietHoursEnabled = true
        profile.quietStartHour = 22
        profile.quietEndHour = 7
        #expect(profile.isQuiet(hour: 23))
        #expect(profile.isQuiet(hour: 3))
        #expect(!profile.isQuiet(hour: 12))
    }

    @Test func disabledQuietHoursAllowEverything() {
        var profile = Profile()
        profile.quietStartHour = 22
        profile.quietEndHour = 7
        #expect(!profile.isQuiet(hour: 23))
    }
}

struct WeeklyReportTests {

    @Test func summarisesTheWeek() {
        var profile = Profile()
        profile.usesPounds = false
        profile.weightKg = 80
        let calendar = Calendar(identifier: .gregorian)
        let today = calendar.startOfDay(for: Date(timeIntervalSince1970: 1_800_000_000))
        let entries = [FoodEntry(date: today, meal: .lunch, name: "Chicken", grams: 100, protein: 70)]
        let weights = [
            WeightEntry(date: today.addingTimeInterval(-86_400 * 3), kg: 82),
            WeightEntry(date: today, kg: 80)
        ]
        let report = WeeklyReport.build(entries: entries, weights: weights, profile: profile,
                                        today: today, calendar: calendar)
        #expect(report.days.count == 7)
        #expect(report.daysOnTarget == 0)
        #expect(report.weightChange == -2)
    }
}
