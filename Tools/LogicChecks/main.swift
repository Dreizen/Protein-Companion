import Foundation

// Throwaway harness. Compiles the app's real logic files and asserts known-good values.

/// Stands in for the iOS 26 on-device model, which macOS cannot build. The harness tests the
/// rule-based parser directly, which is the path every older iPhone takes.
enum AIMealParser {
    static var isAvailable: Bool { false }
    static func parse(_ text: String) async throws -> [ParsedFood] { [] }
}

var failures = 0

func check(_ condition: Bool, _ label: String) {
    if condition {
        print("PASS  \(label)")
    } else {
        failures += 1
        print("FAIL  \(label)")
    }
}

func near(_ a: Double, _ b: Double, _ tolerance: Double = 0.05) -> Bool {
    abs(a - b) <= tolerance
}

// MARK: Targets

check(ProteinTarget.dailyGrams(for: Profile()) == 110, "70 kg lose weight -> 110 g")

var maintain = Profile()
maintain.goal = .maintain
check(ProteinTarget.dailyGrams(for: maintain) == 85, "70 kg maintain -> 85 g (84 rounded to 5)")

var light = Profile()
light.weightKg = 5
check(ProteinTarget.dailyGrams(for: light) == 50, "tiny weight falls back to the 50 g floor")

check(ProteinTarget.perSlotGrams(daily: 110, slots: 3) == 37, "110 g over three meals -> 37 g")
check(ProteinTarget.perSlotGrams(daily: 110, slots: 0) == 110, "zero slots must not divide by zero")

// MARK: Streak

let calendar = Calendar(identifier: .gregorian)
let today = calendar.startOfDay(for: Date(timeIntervalSince1970: 1_800_000_000))
func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today)! }

let onTarget: [Date: Double] = [today: 110, day(-1): 120, day(-2): 110, day(-3): 60]
check(ProteinTarget.streak(totals: onTarget, target: 110, today: today, calendar: calendar) == 3,
      "streak counts today and the two days before it")

let todayOpen: [Date: Double] = [today: 10, day(-1): 120, day(-2): 110]
check(ProteinTarget.streak(totals: todayOpen, target: 110, today: today, calendar: calendar) == 2,
      "an unfinished today does not break the streak")

check(ProteinTarget.streak(totals: [:], target: 110, today: today, calendar: calendar) == 0,
      "no entries means no streak")

// MARK: Food maths

let egg = FoodDatabase.foods.first { $0.name == "Egg, whole" }!
check(near(egg.protein(for: 50), 6.3), "one 50 g egg is 6.3 g protein")
check(near(egg.protein(for: 0), 0), "zero grams is zero protein")

// MARK: Meal parsing

func parse(_ text: String) -> [ParsedFood] { RuleMealParser.parse(text) }

let eggs = parse("2 eggs")
check(eggs.count == 1 && near(eggs[0].grams, 100) && near(eggs[0].protein, 12.6), "2 eggs is 100 g and 12.6 g")
print("     parsed: \(eggs.map { "\($0.name) \($0.grams) g / \($0.protein) g protein" })")

let chicken = parse("200 g chicken breast")
check(chicken.count == 1 && near(chicken[0].grams, 200) && near(chicken[0].protein, 62), "200 g chicken breast")

let yogurt = parse("1 cup greek yogurt")
check(yogurt.count == 1 && near(yogurt[0].grams, 170), "1 cup greek yogurt uses the 170 g container")

let salmon = parse("3 oz salmon")
check(salmon.count == 1 && near(salmon[0].grams, 85.05) && near(salmon[0].protein, 21.3, 0.1), "3 oz salmon converts ounces")

let oats = parse("half cup oats")
check(oats.count == 1 && near(oats[0].grams, 20), "half cup oats")

let multi = parse("2 eggs, 200 g chicken breast and 1 cup greek yogurt")
check(multi.count == 3, "commas and 'and' split into three foods, got \(multi.count)")

check(parse("").isEmpty, "empty text parses to nothing")
check(parse("zzzz").isEmpty, "unknown food parses to nothing")

// Adversarial phrasing: two foods with " and ", a counted slice, grams without a space, and a large portion.
let andSplit = parse("1 cup milk and 2 eggs")
check(andSplit.count == 2 && near(andSplit[0].grams, 244) && near(andSplit[1].grams, 100),
      "milk and eggs split into two portions")
print("     parsed: \(andSplit.map { "\($0.name) \($0.grams) g / \($0.protein) g protein" })")

let slices = parse("2 slices of bread")
check(slices.count == 1 && near(slices[0].grams, 56) && near(slices[0].protein, 7.3),
      "two slices of bread uses the 28 g slice")

let attached = parse("300g chicken breast")
check(attached.count == 1 && near(attached[0].grams, 300) && near(attached[0].protein, 93),
      "grams written without a space")

let large = parse("1000 g chicken")
check(large.count == 1 && near(large[0].grams, 1000) && near(large[0].protein, 310),
      "a large portion scales protein linearly")

let zero = parse("0 g chicken")
check(zero.count == 1 && near(zero[0].protein, 0), "zero grams is accepted as zero protein")

// MARK: Matching

check(FoodDatabase.bestMatch(in: "3 egg whites")?.name == "Egg white", "egg whites wins over egg")
check(FoodDatabase.bestMatch(in: "a bowl of greek yogurt")?.name == "Greek yogurt, plain nonfat", "yogurt phrase matches")
check(FoodDatabase.bestMatch(in: "zzzz") == nil, "no match returns nil")
check(FoodDatabase.search("").count == FoodDatabase.foods.count, "empty search lists every food")
check(!FoodDatabase.search("chicken").isEmpty, "chicken search finds foods")

// MARK: Weekly report

var reportProfile = Profile()
reportProfile.usesPounds = false
reportProfile.weightKg = 80
let lunch = FoodEntry(date: today, meal: .lunch, name: "Chicken", grams: 100, protein: 70)
let week = WeeklyReport.build(
    entries: [lunch],
    weights: [WeightEntry(date: day(-3), kg: 82), WeightEntry(date: today, kg: 80)],
    profile: reportProfile,
    today: today,
    calendar: calendar
)
check(week.days.count == 7, "report covers seven days")
check(near(week.averageGrams, 10), "one 70 g day over seven days averages 10 g")
check(week.target == 130, "80 kg target is 130 g")
check(week.daysOnTarget == 0, "70 g is not on target")
check(week.strongestSlot?.slot == .lunch, "lunch is the strongest meal")
check(week.weakestSlot?.slot == .breakfast || week.weakestSlot?.slot == .dinner,
      "an empty meal is a candidate for weakest")
check(week.weightChange.map { near($0, -2) } ?? false, "weight change is -2 kg")

let emptyWeek = WeeklyReport.build(entries: [], weights: [], profile: reportProfile, today: today, calendar: calendar)
check(emptyWeek.weightChange == nil, "a week without weigh-ins has no weight change")
check(emptyWeek.averageGrams == 0, "no entries averages zero without dividing by zero")

// MARK: Quiet hours

var quiet = Profile()
quiet.quietHoursEnabled = true
quiet.quietStartHour = 22
quiet.quietEndHour = 7
check(quiet.isQuiet(hour: 23) && quiet.isQuiet(hour: 3), "quiet hours wrap past midnight")
check(!quiet.isQuiet(hour: 7) && !quiet.isQuiet(hour: 12), "quiet hours end at 07:00")

var dayOnly = Profile()
dayOnly.quietHoursEnabled = true
dayOnly.quietStartHour = 13
dayOnly.quietEndHour = 15
check(dayOnly.isQuiet(hour: 14) && !dayOnly.isQuiet(hour: 8), "same-day quiet hours")

quiet.quietHoursEnabled = false
check(!quiet.isQuiet(hour: 23), "quiet hours off allow every hour")

// MARK: Number parsing

check("72,5".asNumber == 72.5, "comma decimal separator")
check(" 180 ".asNumber == 180, "whitespace is trimmed")
check("abc".asNumber == nil, "text is not a number")

// MARK: Meal suggestion

func hour(_ h: Int) -> Date { calendar.date(bySettingHour: h, minute: 0, second: 0, of: today)! }
check(MealSlot.suggested(at: hour(8)) == .breakfast, "08:00 suggests breakfast")
check(MealSlot.suggested(at: hour(12)) == .lunch, "12:00 suggests lunch")
check(MealSlot.suggested(at: hour(18)) == .dinner, "18:00 suggests dinner")
check(MealSlot.suggested(at: hour(23)) == .snack, "23:00 suggests snack")

// MARK: Profile decoding
let oldJSON = #"{"weightKg":90,"usesPounds":false,"hasOnboarded":true}"#
let decoded = try! JSONDecoder().decode(Profile.self, from: oldJSON.data(using: .utf8)!)
check(decoded.weightKg == 90 && !decoded.usesPounds, "old profile keeps its weight and units")
check(decoded.goal == .loseWeight && !decoded.reminderEnabled && !decoded.healthEnabled,
      "missing fields fall back to defaults")
check(decoded.hasOnboarded, "onboarding flag survives")

let roundTrip = try! JSONDecoder().decode(Profile.self, from: try! JSONEncoder().encode(quiet))
check(roundTrip == quiet, "a profile survives an encode and decode round trip")

// MARK: CSV export

func csvDay(_ date: Date) -> String {
    let parts = calendar.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
}

var csvProfile = Profile()
csvProfile.usesPounds = true
let csvEntries = [
    FoodEntry(date: today, meal: .lunch, name: "Chicken, roasted", grams: 120, protein: 37.2),
    FoodEntry(date: day(-1), meal: .breakfast, name: "He said \"hi\"", grams: 50, protein: 6.3)
]
let csvWeights = [WeightEntry(date: today, kg: 70)]
let csv = CSVExport.text(entries: csvEntries, weights: csvWeights, profile: csvProfile)
let csvLines = csv.split(separator: "\n").map(String.init)
print("     csv: \(csvLines)")

check(csvLines.count == 4, "header, two meals and one weigh-in")
check(csvLines[0] == "Kind,Date,Meal,Food,Grams,Protein g,Weight lb", "header names the weight unit")
check(csvLines[1] == "meal,\(csvDay(day(-1))),Breakfast,\"He said \"\"hi\"\"\",50.0,6.3,",
      "quotes are doubled and the oldest meal comes first")
check(csvLines[2] == "meal,\(csvDay(today)),Lunch,\"Chicken, roasted\",120.0,37.2,",
      "a comma in a food name is quoted")
check(csvLines[3] == "weight,\(csvDay(today)),,,,,154.3",
      "a weigh-in lands in the weight column and leaves the meal columns empty")
check(csv.hasSuffix("\n"), "the file ends with a newline")

let emptyCSV = CSVExport.text(entries: [], weights: [], profile: csvProfile)
check(emptyCSV == "Kind,Date,Meal,Food,Grams,Protein g,Weight lb\n", "an empty export is only the header")

func csvRow(named name: String) -> String {
    CSVExport.text(
        entries: [FoodEntry(date: today, meal: .snack, name: name, grams: 1, protein: 1)],
        weights: [], profile: csvProfile
    )
}

check(csvRow(named: "plain").contains(",plain,1.0,"), "a plain name is left unquoted")
check(csvRow(named: "with, comma").contains("\"with, comma\""), "a comma forces quotes")
check(csvRow(named: "with \"quote\"").contains("\"with \"\"quote\"\"\""), "a quote is doubled")
check(csvRow(named: "with\nnewline").contains("\"with\nnewline\""), "a line break is quoted, as RFC 4180 allows")
check(csvRow(named: "Çökelek").contains("Çökelek"), "an accented name is kept as typed")

// MARK: Adaptive reminders

func logged(_ slot: MealSlot, hour: Int, daysAgo: Int = 0) -> FoodEntry {
    let entry = FoodEntry(date: today, meal: slot, name: "Egg", grams: 50, protein: 6.3)
    let base = calendar.date(byAdding: .day, value: -daysAgo, to: today)!
    entry.createdAt = calendar.date(bySettingHour: hour, minute: 5, second: 0, of: base)!
    return entry
}

let morning = [logged(.breakfast, hour: 8), logged(.breakfast, hour: 9), logged(.breakfast, hour: 21)]
check(ReminderScheduler.learnedHour(for: .breakfast, entries: morning, now: today, calendar: calendar) == 9,
      "the median hour wins over an outlier")

check(ReminderScheduler.learnedHour(for: .breakfast, entries: Array(morning.prefix(2)), now: today, calendar: calendar) == nil,
      "two entries are not enough to learn a time")

let stale = [logged(.breakfast, hour: 8, daysAgo: 20), logged(.breakfast, hour: 9, daysAgo: 21),
             logged(.breakfast, hour: 10, daysAgo: 22)]
check(ReminderScheduler.learnedHour(for: .breakfast, entries: stale, now: today, calendar: calendar) == nil,
      "entries older than 14 days are ignored")

check(ReminderScheduler.learnedHour(for: .lunch, entries: morning, now: today, calendar: calendar) == nil,
      "each meal learns its own hour")

let evenCount = [logged(.dinner, hour: 18), logged(.dinner, hour: 21),
                 logged(.dinner, hour: 17), logged(.dinner, hour: 19)]
check(ReminderScheduler.learnedHour(for: .dinner, entries: evenCount, now: today, calendar: calendar) == 19,
      "an even count takes the upper middle hour")

print(failures == 0 ? "\nALL CHECKS PASSED" : "\n\(failures) CHECK(S) FAILED")
exit(failures == 0 ? 0 : 1)
