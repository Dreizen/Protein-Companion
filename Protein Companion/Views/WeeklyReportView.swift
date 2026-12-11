import SwiftUI
import SwiftData
import Charts

/// Pro: the last seven days on one screen, shareable as plain text.
struct WeeklyReportView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Query(sort: \FoodEntry.createdAt) private var entries: [FoodEntry]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]

    var body: some View {
        let report = WeeklyReport.build(entries: entries, weights: weights, profile: profileStore.profile)
        return ScrollView {
            VStack(spacing: 20) {
                summaryCard(report)
                daysCard(report)
                mealsCard(report)
                if let change = report.weightChange {
                    weightCard(change, unit: report.weightUnit)
                }
            }
            .padding(20)
        }
        .paperBackground()
        .navigationTitle("This week")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: report.shareText) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
    }

    private func summaryCard(_ report: WeeklyReport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Daily average")
                .font(Theme.display(.title3))
                .foregroundStyle(Theme.ink)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(report.averageGrams.gramsText)
                    .font(Theme.numeral(56))
                    .foregroundStyle(Theme.forest)
                    .contentTransition(.numericText())
                Text("g against a \(report.target.gramsText) g target")
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }
            Text("On target \(report.daysOnTarget) of \(report.days.count) days")
                .font(.headline)
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func daysCard(_ report: WeeklyReport) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Day by day")
                .font(Theme.display(.title3))
                .foregroundStyle(Theme.ink)
            Chart {
                ForEach(report.days) { day in
                    BarMark(x: .value("Day", day.date, unit: .day), y: .value("Protein", day.grams))
                        .foregroundStyle(day.grams >= report.target ? Theme.forest : Theme.forest.opacity(0.2))
                        .cornerRadius(5)
                }
                RuleMark(y: .value("Target", report.target))
                    .foregroundStyle(Theme.apricot)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                }
            }
            .frame(height: 180)
        }
        .card()
    }

    private func mealsCard(_ report: WeeklyReport) -> some View {
        let peak = report.slots.map(\.averageGrams).max() ?? 0
        let strongest = report.strongestSlot?.slot
        return VStack(alignment: .leading, spacing: 16) {
            Text("Average by meal")
                .font(Theme.display(.title3))
                .foregroundStyle(Theme.ink)
            ForEach(report.slots) { share in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(share.slot.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Text("\(share.averageGrams.gramsText) g")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(Theme.muted)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Theme.forest.opacity(0.1))
                            Capsule()
                                .fill(share.slot == strongest ? Theme.apricot : Theme.forest)
                                .frame(width: peak > 0 ? proxy.size.width * share.averageGrams / peak : 0)
                        }
                    }
                    .frame(height: 10)
                }
            }
        }
        .card()
    }

    private func weightCard(_ change: Double, unit: String) -> some View {
        let sign = change >= 0 ? "+" : ""
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Weight this week")
                    .font(Theme.display(.title3))
                    .foregroundStyle(Theme.ink)
                Text("First to last weigh-in")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Text("\(sign)\(change.oneDecimal) \(unit)")
                .font(Theme.numeral(22))
                .foregroundStyle(change <= 0 ? Theme.forest : Theme.ink)
        }
        .card()
    }
}
