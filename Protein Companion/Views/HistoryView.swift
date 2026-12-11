import SwiftUI
import SwiftData
import Charts

struct HistoryView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(StoreManager.self) private var store
    @Environment(\.modelContext) private var context
    @Query(sort: \FoodEntry.createdAt) private var entries: [FoodEntry]
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var newWeight = ""
    @State private var showingPaywall = false

    private struct DayTotal: Identifiable {
        let day: Date
        let grams: Double

        var id: Date { day }
    }

    private var target: Double { ProteinTarget.dailyGrams(for: profileStore.profile) }
    private var days: Int { store.hasPro ? 30 : 7 }

    private var recent: [DayTotal] {
        let totals = ProteinTarget.dailyTotals(entries)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (0..<days).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return DayTotal(day: day, grams: totals[day] ?? 0)
        }
    }

    private var daysOnTarget: Int {
        recent.filter { $0.grams >= target }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Chart {
                        ForEach(recent) { item in
                            BarMark(
                                x: .value("Day", item.day, unit: .day),
                                y: .value("Protein", item.grams)
                            )
                            .foregroundStyle(item.grams >= target ? Color.green : Color.gray.opacity(0.35))
                        }
                        RuleMark(y: .value("Target", target))
                            .foregroundStyle(.secondary)
                            .lineStyle(StrokeStyle(dash: [4]))
                    }
                    .frame(height: 200)

                    Text("\(daysOnTarget) of \(days) days on target")
                        .font(.headline)

                    if !store.hasPro {
                        Button {
                            showingPaywall = true
                        } label: {
                            Label("Unlock 30 days of history with Pro", systemImage: "lock.fill")
                        }
                    }
                } header: {
                    Text("Protein")
                }

                weightSection
            }
            .navigationTitle("Progress")
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }

    private var weightSection: some View {
        let unit = profileStore.profile.weightUnit
        return Section {
            HStack {
                TextField("Today's weight (\(unit))", text: $newWeight)
                    .keyboardType(.decimalPad)
                Button("Log") { logWeight() }
                    .disabled(newWeight.asNumber == nil)
            }
            ForEach(weights) { entry in
                LabeledContent(entry.date.formatted(date: .abbreviated, time: .omitted)) {
                    Text("\(profileStore.profile.displayWeight(kg: entry.kg).oneDecimal) \(unit)")
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    context.delete(weights[index])
                }
            }
        } header: {
            Text("Weight")
        } footer: {
            Text("Weight is stored on this iPhone only.")
        }
    }

    private func logWeight() {
        guard let value = newWeight.asNumber else { return }
        context.insert(WeightEntry(date: .now, kg: profileStore.profile.kilograms(fromDisplay: value)))
        newWeight = ""
    }
}
