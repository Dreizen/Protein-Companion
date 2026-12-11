import Foundation

/// Everything the app stores, as one CSV the user keeps. The app has no server, so this is the only
/// way to take its data elsewhere or back it up. Numbers are written with a dot decimal separator.
enum CSVExport {
    static let header = "Kind,Date,Meal,Food,Grams,Protein g,Weight"

    static func text(entries: [FoodEntry], weights: [WeightEntry], profile: Profile) -> String {
        var rows = [header + " \(profile.weightUnit)"]

        for entry in entries.sorted(by: { $0.date < $1.date }) {
            rows.append(fields([
                "meal", day(entry.date), entry.meal.title, entry.name,
                entry.grams.oneDecimal, entry.protein.oneDecimal, ""
            ]))
        }
        for weight in weights.sorted(by: { $0.date < $1.date }) {
            rows.append(fields([
                "weight", day(weight.date), "", "",
                "", "", profile.displayWeight(kg: weight.kg).oneDecimal
            ]))
        }
        return rows.joined(separator: "\n") + "\n"
    }

    /// Writes the same CSV beside the app's temporary files and returns it for a share sheet.
    /// The byte-order mark is what keeps accented food names readable when Excel opens the file.
    static func write(entries: [FoodEntry], weights: [WeightEntry], profile: Profile) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("protein-companion.csv")
        try ("\u{FEFF}" + text(entries: entries, weights: weights, profile: profile))
            .write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private static func fields(_ values: [String]) -> String {
        values.map(quoted).joined(separator: ",")
    }

    /// Wraps a field in quotes when it contains a separator, a quote or a line break, doubling quotes.
    private static func quoted(_ value: String) -> String {
        guard value.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// A locale-free day, so the same store exports the same CSV on every device.
    private static func day(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
