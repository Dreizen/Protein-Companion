import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(ProfileStore.self) private var profileStore
    @Environment(\.modelContext) private var context
    @Query(sort: \FoodEntry.createdAt) private var entries: [FoodEntry]

    @State private var addingMeal: MealSlot?

    private var profile: Profile { profileStore.profile }
    private var target: Double { ProteinTarget.dailyGrams(for: profile) }

    private var todayEntries: [FoodEntry] {
        let start = Calendar.current.startOfDay(for: .now)
        return entries.filter { $0.date == start }
    }

    private var eaten: Double { todayEntries.reduce(0) { $0 + $1.protein } }
    private var left: Double { max(0, target - eaten) }

    private var streak: Int {
        ProteinTarget.streak(totals: ProteinTarget.dailyTotals(entries), target: target)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    summary
                        .frame(maxWidth: .infinity)
                }
                ForEach(profile.mealSlots) { slot in
                    mealSection(slot)
                }
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        addingMeal = MealSlot.suggested()
                    } label: {
                        Label("Add food", systemImage: "plus")
                    }
                }
            }
            .sheet(item: $addingMeal) { slot in
                AddFoodView(meal: slot)
            }
        }
    }

    private var summary: some View {
        VStack(spacing: 16) {
            ProgressRing(progress: eaten / target)
                .frame(width: 200, height: 200)
                .overlay {
                    VStack(spacing: 2) {
                        Text(eaten.gramsText)
                            .font(.system(size: 46, weight: .bold, design: .rounded))
                            .contentTransition(.numericText())
                        Text("of \(target.gramsText) g")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            Text(left > 0 ? "\(left.gramsText) g left today" : "Target reached today")
                .font(.headline)
            if streak > 0 {
                Label("\(streak)-day streak", systemImage: "flame.fill")
                    .foregroundStyle(.orange)
            }
        }
        .padding(.vertical, 8)
    }

    private func mealSection(_ slot: MealSlot) -> some View {
        let items = todayEntries.filter { $0.meal == slot }
        let grams = items.reduce(0) { $0 + $1.protein }
        return Section {
            ForEach(items) { entry in
                HStack {
                    Text(entry.name)
                    Spacer()
                    Text("\(entry.protein.oneDecimal) g protein")
                        .foregroundStyle(.secondary)
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    context.delete(items[index])
                }
            }
            Button {
                addingMeal = slot
            } label: {
                Label("Add to \(slot.title.lowercased())", systemImage: "plus.circle")
            }
        } header: {
            HStack {
                Text(slot.title)
                Spacer()
                Text("\(grams.gramsText) g")
            }
        }
    }
}
