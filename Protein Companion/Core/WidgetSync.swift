import Foundation
import WidgetKit

/// Copies today's protein into the App Group, where the home screen widget reads it.
enum WidgetSync {
    static let suiteName = "group.com.organizationName.Protein-Companion.shared"
    static let key = "widget.snapshot.v1"

    struct Snapshot: Codable, Equatable {
        var eaten: Double
        var target: Double
        var updated: Date
    }

    static func publish(eaten: Double, target: Double) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        let rounded = eaten.rounded()
        if let data = defaults.data(forKey: key),
           let previous = try? JSONDecoder().decode(Snapshot.self, from: data),
           previous.eaten == rounded, previous.target == target,
           Calendar.current.isDateInToday(previous.updated) {
            return
        }
        guard let data = try? JSONEncoder().encode(Snapshot(eaten: rounded, target: target, updated: .now)) else { return }
        defaults.set(data, forKey: key)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
