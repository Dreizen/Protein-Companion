import SwiftUI
import SwiftData

/// Favorite meals: rename or delete them. They are logged from the Add food sheet.
struct FavoritesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedMeal.createdAt, order: .reverse) private var favorites: [SavedMeal]

    @State private var renaming: SavedMeal?
    @State private var renameText = ""

    var body: some View {
        List {
            if favorites.isEmpty {
                ContentUnavailableView {
                    Label("No favorites yet", systemImage: "star")
                } description: {
                    Text("Press and hold a meal on Today and choose Save as favorite.")
                }
                .listRowBackground(Color.clear)
            }
            ForEach(favorites) { meal in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(meal.name)
                            .font(Theme.display(.headline))
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Text("\(meal.protein.oneDecimal) g")
                            .font(Theme.numeral(16))
                            .foregroundStyle(Theme.forest)
                    }
                    Text(meal.foods.map(\.name).joined(separator: ", "))
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(2)
                }
                .padding(.vertical, 4)
                .contextMenu {
                    Button {
                        renameText = meal.name
                        renaming = meal
                    } label: {
                        Label("Rename", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        context.delete(meal)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    context.delete(favorites[index])
                }
            }
        }
        .themedList()
        .navigationTitle("Favorite meals")
        .alert("Rename favorite", isPresented: Binding(
            get: { renaming != nil },
            set: { if !$0 { renaming = nil } }
        )) {
            TextField("Name", text: $renameText)
            Button("Save") {
                let name = renameText.trimmingCharacters(in: .whitespaces)
                if !name.isEmpty {
                    renaming?.name = name
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
