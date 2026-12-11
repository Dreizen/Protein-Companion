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

    private var profile: Profile { profileStore.profile }
    private var target: Double { ProteinTarget.dailyGrams(for: profile) }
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
            ScrollView {
                VStack(spacing: 20) {
                    header
                    chartCard
                    reportLink
                    weightCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .paperBackground()
            .navigationBarHidden(true)
            .scrollDismissesKeyboard(.interactively)
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .task(id: profile.healthEnabled) {
                await importHealthWeights()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("PROGRESS")
                .font(.caption.weight(.semibold))
                .tracking(1.2)
                .foregroundStyle(Theme.muted)
            Text("Your trend")
                .font(Theme.display(.largeTitle))
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("Protein")
                    .font(Theme.display(.title3))
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text("\(daysOnTarget) of \(days) on target")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.forest)
            }
            Chart {
                ForEach(recent) { item in
                    BarMark(
                        x: .value("Day", item.day, unit: .day),
                        y: .value("Protein", item.grams)
                    )
                    .foregroundStyle(item.grams >= target ? Theme.forest : Theme.forest.opacity(0.18))
                    .cornerRadius(6)
                }
                RuleMark(y: .value("Target", target))
                    .foregroundStyle(Theme.apricot)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: days > 7 ? 7 : 1)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                }
            }
            .frame(height: 190)
            if !store.hasPro {
                Button {
                    showingPaywall = true
                } label: {
                    Label("See 30 days with Pro", systemImage: "lock.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.forest)
                }
                .buttonStyle(.plain)
            }
        }
        .card()
    }

    @ViewBuilder
    private var reportLink: some View {
        if store.hasPro {
            NavigationLink {
                WeeklyReportView()
            } label: {
                reportRow(locked: false)
            }
            .buttonStyle(.plain)
        } else {
            Button {
                showingPaywall = true
            } label: {
                reportRow(locked: true)
            }
            .buttonStyle(.plain)
        }
    }

    private func reportRow(locked: Bool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "calendar")
                .font(.title3)
                .foregroundStyle(Theme.forest)
                .frame(width: 44, height: 44)
                .background(Theme.forest.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("This week")
                    .font(Theme.display(.title3))
                    .foregroundStyle(Theme.ink)
                Text("Averages, meal split and weight change")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Image(systemName: locked ? "lock.fill" : "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
        }
        .card()
    }

    private var weightCard: some View {
        let unit = profile.weightUnit
        return VStack(alignment: .leading, spacing: 16) {
            Text("Weight")
                .font(Theme.display(.title3))
                .foregroundStyle(Theme.ink)
            HStack(spacing: 10) {
                TextField("Today (\(unit))", text: $newWeight)
                    .keyboardType(.decimalPad)
                    .font(Theme.numeral(20))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Theme.paper, in: Capsule())
                Button("Log") { logWeight() }
                    .font(.headline)
                    .foregroundStyle(Theme.card)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(Theme.forest, in: Capsule())
                    .opacity(newWeight.asNumber == nil ? 0.35 : 1)
                    .disabled(newWeight.asNumber == nil)
            }
            ForEach(weights.prefix(8)) { entry in
                HStack {
                    Text(entry.date.formatted(.dateTime.day().month(.abbreviated).year()))
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                    Spacer()
                    Text("\(profile.displayWeight(kg: entry.kg).oneDecimal) \(unit)")
                        .font(Theme.numeral(17))
                        .foregroundStyle(Theme.ink)
                }
                .contextMenu {
                    Button(role: .destructive) {
                        context.delete(entry)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
            Text(profile.healthEnabled ? "Stored on this iPhone and synced with Apple Health." : "Stored on this iPhone only.")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        }
        .card()
    }

    private func logWeight() {
        guard let value = newWeight.asNumber else { return }
        let kg = profile.kilograms(fromDisplay: value)
        let date = Date.now
        context.insert(WeightEntry(date: date, kg: kg))
        // The target follows the weight, so a weigh-in updates it without a trip to Settings.
        profileStore.profile.weightKg = kg
        newWeight = ""
        if profile.healthEnabled {
            Task { await HealthSync.writeWeight(kg: kg, at: date) }
        }
        // A new weight moves the target, so the widget and the reminders follow it.
        let updated = profileStore.profile
        let todayTotal = ProteinTarget.dailyTotals(entries)[Calendar.current.startOfDay(for: .now)] ?? 0
        WidgetSync.publish(eaten: todayTotal, target: ProteinTarget.dailyGrams(for: updated))
        Task { await ReminderScheduler.refresh(updated, entries: entries, hasPro: store.hasPro) }
    }

    /// Reads the last 90 days of weight from Health and adds anything not already logged here.
    private func importHealthWeights() async {
        guard profile.healthEnabled else { return }
        let since = Calendar.current.date(byAdding: .day, value: -90, to: .now) ?? .now
        let samples = await HealthSync.importWeights(since: since)
        let known = Set(weights.map { Int($0.date.timeIntervalSince1970) })
        for sample in samples where !known.contains(Int(sample.date.timeIntervalSince1970)) {
            context.insert(WeightEntry(date: sample.date, kg: sample.kg))
        }
    }
}
