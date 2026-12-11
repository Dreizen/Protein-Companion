import WidgetKit
import SwiftUI

private let forest = Color(red: 0.110, green: 0.353, blue: 0.263)
private let apricot = Color(red: 0.949, green: 0.596, blue: 0.290)
private let paper = Color(red: 0.969, green: 0.949, blue: 0.910)
private let ink = Color(red: 0.106, green: 0.149, blue: 0.125)

/// Today's totals, written by the app into the shared App Group.
private enum WidgetStore {
    static let suiteName = "group.com.organizationName.Protein-Companion.shared"
    static let key = "widget.snapshot.v1"

    struct Snapshot: Codable {
        var eaten: Double
        var target: Double
        var updated: Date
    }

    static func today() -> Snapshot? {
        guard let data = UserDefaults(suiteName: suiteName)?.data(forKey: key),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data),
              Calendar.current.isDateInToday(snapshot.updated) else { return nil }
        return snapshot
    }
}

struct ProteinEntry: TimelineEntry {
    let date: Date
    let eaten: Double
    let target: Double
}

struct ProteinProvider: TimelineProvider {
    func placeholder(in context: Context) -> ProteinEntry {
        ProteinEntry(date: .now, eaten: 62, target: 110)
    }

    func getSnapshot(in context: Context, completion: @escaping (ProteinEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ProteinEntry>) -> Void) {
        completion(Timeline(entries: [currentEntry()], policy: .after(Date.now.addingTimeInterval(1800))))
    }

    private func currentEntry() -> ProteinEntry {
        let snapshot = WidgetStore.today()
        return ProteinEntry(date: .now, eaten: snapshot?.eaten ?? 0, target: snapshot?.target ?? 0)
    }
}

struct ProteinWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ProteinEntry

    private var progress: Double {
        entry.target > 0 ? min(entry.eaten / entry.target, 1) : 0
    }

    private var left: Int {
        max(0, Int((entry.target - entry.eaten).rounded()))
    }

    /// The app may never have been opened on a day, and a week-old snapshot is ignored by WidgetStore.
    private var hasData: Bool { entry.target > 0 }

    private var statusText: String {
        guard hasData else { return "No data yet" }
        return left > 0 ? "\(left) g to go" : "Target reached"
    }

    var body: some View {
        if family == .systemSmall {
            VStack(spacing: 10) {
                ring
                Text(statusText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ink)
            }
            .padding(14)
        } else {
            HStack(spacing: 18) {
                ring
                VStack(alignment: .leading, spacing: 6) {
                    Text("Protein today")
                        .font(.caption.weight(.semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(forest)
                    Text(statusText)
                        .font(.system(.title2, design: .serif).weight(.semibold))
                        .foregroundStyle(ink)
                    Text(hasData ? "\(Int(entry.eaten)) of \(Int(entry.target)) g" : "Open the app to start")
                        .font(.footnote)
                        .foregroundStyle(ink.opacity(0.6))
                }
                Spacer(minLength: 0)
            }
            .padding(16)
        }
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(forest.opacity(0.12), lineWidth: 9)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(progress >= 1 ? apricot : forest, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text(hasData ? "\(Int(entry.eaten))" : "—")
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .foregroundStyle(ink)
                Text(hasData ? "g" : "tap to open")
                    .font(.caption2)
                    .foregroundStyle(ink.opacity(0.6))
            }
        }
        .frame(width: family == .systemSmall ? 92 : 84, height: family == .systemSmall ? 92 : 84)
    }
}

struct Protein_CompanionWidgetExtensionWidget: Widget {
    let kind: String = "com.organizationName.Protein-Companion.proteincompanionwidgetextension.widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ProteinProvider()) { entry in
            ProteinWidgetView(entry: entry)
                .containerBackground(paper, for: .widget)
                .widgetURL(URL(string: "proteincompanion://today"))
        }
        .configurationDisplayName("Protein today")
        .description("See how much protein you have eaten and what is left.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct Protein_CompanionWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        Protein_CompanionWidgetExtensionWidget()
    }
}
