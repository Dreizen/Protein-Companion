import SwiftUI
import SwiftData

private struct DayTotal: Identifiable {
    let day: Date
    let grams: Double

    var id: Date { day }
}

struct HomeView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(StoreManager.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \FoodEntry.createdAt) private var entries: [FoodEntry]

    @State private var addingMeal: MealSlot?
    @State private var favoriteSaves = 0
    @State private var pickLogs = 0
    @State private var lastPick: (name: String, id: PersistentIdentifier)?

    private var profile: Profile { profileStore.profile }
    private var target: Double { ProteinTarget.dailyGrams(for: profile) }
    private var today: Date { Calendar.current.startOfDay(for: .now) }
    private var todayEntries: [FoodEntry] { entries.filter { $0.date == today } }
    private var eaten: Double { todayEntries.reduce(0) { $0 + $1.protein } }
    private var left: Double { max(0, target - eaten) }
    private var reached: Bool { eaten >= target }
    private var totals: [Date: Double] { ProteinTarget.dailyTotals(entries) }
    private var streak: Int { ProteinTarget.streak(totals: totals, target: target) }

    private var weekDays: [DayTotal] {
        let calendar = Calendar.current
        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return DayTotal(day: day, grams: totals[day] ?? 0)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    header
                    hero
                    weekStrip
                    if left > 0 && !picks.isEmpty {
                        quickPicks
                    }
                    ForEach(profile.mealSlots) { slot in
                        mealCard(slot)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .paperBackground()
            .navigationBarHidden(true)
            .sheet(item: $addingMeal) { slot in
                AddFoodView(meal: slot)
            }
            .sensoryFeedback(.success, trigger: reached)
            .sensoryFeedback(.success, trigger: favoriteSaves)
            .sensoryFeedback(.success, trigger: pickLogs)
            .task { syncOutside() }
            .onChange(of: entries.count) { _, _ in syncOutside() }
            .onChange(of: profile) { _, _ in syncOutside() }
            .onChange(of: scenePhase) { _, phase in
                switch phase {
                case .active: syncOutside()
                // Publish on the way out too, so the widget is already fresh when the user goes home.
                case .background: WidgetSync.publish(eaten: eaten, target: target)
                default: break
                }
            }
        }
    }

    // MARK: Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                .font(.caption.weight(.semibold))
                .tracking(1.2)
                .foregroundStyle(Theme.muted)
            Text(greeting)
                .font(Theme.display(.largeTitle))
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
    }

    private var hero: some View {
        VStack(spacing: 18) {
            ProgressRing(progress: eaten / target, reached: reached)
                .frame(width: 220, height: 220)
                .overlay {
                    VStack(spacing: 0) {
                        Text(eaten.gramsText)
                            .font(Theme.numeral(58))
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text("of \(target.gramsText) g protein")
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(eaten.gramsText) of \(target.gramsText) grams of protein today")
            Text(reached ? "Target reached" : "\(left.gramsText) g to go")
                .font(Theme.display(.title2))
                .foregroundStyle(reached ? Theme.forest : Theme.ink)
                .contentTransition(.opacity)
                .animation(.smooth, value: reached)
            if streak > 0 {
                Label("\(streak)-day streak", systemImage: "flame.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Theme.apricot.opacity(0.25), in: Capsule())
                    .symbolEffect(.bounce, value: streak)
            }
        }
        .frame(maxWidth: .infinity)
        .card(padding: 24)
    }

    private var weekStrip: some View {
        HStack(spacing: 0) {
            ForEach(weekDays) { day in
                let isToday = day.day == today
                let done = day.grams >= target
                VStack(spacing: 8) {
                    Text(day.day.formatted(.dateTime.weekday(.narrow)))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Theme.muted)
                    ZStack {
                        Circle()
                            .fill(done ? Theme.forest : Theme.forest.opacity(0.08))
                        if isToday && !done {
                            Circle()
                                .stroke(Theme.apricot, lineWidth: 2)
                        }
                        if done {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Theme.card)
                        }
                    }
                    .frame(width: 30, height: 30)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .card(padding: 16)
    }

    private func mealCard(_ slot: MealSlot) -> some View {
        let items = todayEntries.filter { $0.meal == slot }
        let grams = items.reduce(0) { $0 + $1.protein }
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                Image(systemName: slot.symbol)
                    .font(.title3)
                    .foregroundStyle(Theme.forest)
                    .frame(width: 44, height: 44)
                    .background(Theme.forest.opacity(0.12), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(slot.title)
                        .font(Theme.display(.title3))
                        .foregroundStyle(Theme.ink)
                    Text(items.isEmpty ? "Nothing logged yet" : "\(items.count) logged")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                }
                Spacer()
                Text("\(grams.gramsText) g")
                    .font(Theme.numeral(22))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
            }
            ForEach(items) { entry in
                HStack {
                    Text(entry.name)
                        .font(.subheadline)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Text("\(entry.protein.oneDecimal) g")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                }
                .contentShape(Rectangle())
                .contextMenu {
                    Button(role: .destructive) {
                        withAnimation(.smooth) { context.delete(entry) }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
            Button {
                addingMeal = slot
            } label: {
                Label("Add to \(slot.title.lowercased())", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.forest)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Theme.forest.opacity(0.08), in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .card()
        .animation(.smooth, value: items.count)
        .contextMenu {
            if !items.isEmpty {
                Button {
                    saveFavorite(slot, items)
                } label: {
                    Label("Save as favorite", systemImage: "star")
                }
            }
        }
    }

    // MARK: Actions

    private var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case ..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    private func saveFavorite(_ slot: MealSlot, _ items: [FoodEntry]) {
        let foods = items.map { SavedFood(name: $0.name, grams: $0.grams, protein: $0.protein) }
        let name = foods.prefix(2).map(\.name).joined(separator: " + ")
        context.insert(SavedMeal(name: name, meal: slot, foods: foods))
        favoriteSaves += 1
    }

    /// The biggest protein for one serving that is not logged yet, so a low appetite still has options.
    private var picks: [Food] {
        let logged = Set(todayEntries.map(\.name))
        return FoodDatabase.foods
            .filter { !logged.contains($0.name) }
            .sorted { $0.protein(for: $0.servingGrams) > $1.protein(for: $1.servingGrams) }
            .prefix(3)
            .map { $0 }
    }

    private var quickPicks: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("High-protein picks")
                    .font(Theme.display(.title3))
                    .foregroundStyle(Theme.ink)
                Text("One serving, logged in one tap")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(picks) { food in
                Button {
                    logPick(food)
                } label: {
                    HStack(spacing: 12) {
                        Text(food.protein(for: food.servingGrams).gramsText)
                            .font(Theme.numeral(17))
                            .foregroundStyle(Theme.forest)
                            .frame(width: 46, height: 34)
                            .background(Theme.forest.opacity(0.1), in: Capsule())
                        VStack(alignment: .leading, spacing: 1) {
                            Text(food.name)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Theme.ink)
                            Text("\(food.servingName) · \(Int(food.servingGrams)) g")
                                .font(.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Theme.forest)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            if let lastPick {
                HStack(spacing: 10) {
                    Text("\(lastPick.name) logged")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    Spacer(minLength: 0)
                    Button("Undo") {
                        undoLastPick()
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.forest)
                }
                .transition(.opacity)
            }
        }
        .card()
        .animation(.smooth, value: lastPick?.id)
    }

    private func logPick(_ food: Food) {
        let entry = MealLogger.save(
            name: food.name,
            grams: food.servingGrams,
            protein: food.protein(for: food.servingGrams),
            meal: MealSlot.suggested(),
            into: context,
            healthEnabled: profile.healthEnabled
        )
        lastPick = (entry.name, entry.persistentModelID)
        pickLogs += 1
    }

    /// A one-tap log deserves one tap back, in case the wrong food was pressed.
    private func undoLastPick() {
        guard let last = lastPick else { return }
        if let entry = context.model(for: last.id) as? FoodEntry {
            context.delete(entry)
        }
        lastPick = nil
    }

    /// Keeps the widget, the meal reminders and the Today totals in step with the log.
    private func syncOutside() {
        WidgetSync.publish(eaten: eaten, target: target)
        Task { await ReminderScheduler.refresh(profile, entries: entries, hasPro: store.hasPro) }
    }
}
