import SwiftUI
import SwiftData

struct AddFoodView: View {
    let meal: MealSlot

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(ProfileStore.self) private var profileStore
    @Environment(StoreManager.self) private var store
    @Query(sort: \SavedMeal.createdAt, order: .reverse) private var favorites: [SavedMeal]

    private enum Mode: String, CaseIterable, Identifiable {
        case search = "Search"
        case describe = "Describe"

        var id: String { rawValue }
    }

    @State private var mode = Mode.search
    @State private var query = ""
    @State private var selected: Food?
    @State private var grams = ""
    @State private var manualName = ""
    @State private var manualProtein = ""
    @State private var mealText = ""
    @State private var estimates: [ParsedFood] = []
    @State private var estimating = false
    @State private var noMatch = false
    @State private var showingPaywall = false
    @State private var scanning = false
    @State private var lookingUp = false
    @State private var barcodeError: String?

    private var parsedGrams: Double { grams.asNumber ?? 0 }
    private var healthOn: Bool { profileStore.profile.healthEnabled }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                if mode == .search {
                    searchList
                } else {
                    describePanel
                }
            }
            .paperBackground()
            .navigationTitle("Add to \(meal.title.lowercased())")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }

    private var searchList: some View {
        List {
            if query.isEmpty && !favorites.isEmpty {
                Section("Favorites") {
                    ForEach(favorites) { favorite in
                        Button {
                            logFavorite(favorite)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "star.fill")
                                    .foregroundStyle(Theme.apricot)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(favorite.name)
                                        .font(Theme.display(.headline))
                                        .foregroundStyle(Theme.ink)
                                    Text(favorite.foods.map(\.name).joined(separator: ", "))
                                        .font(.footnote)
                                        .foregroundStyle(Theme.muted)
                                        .lineLimit(1)
                                }
                                Spacer()
                                Text("\(favorite.protein.oneDecimal) g")
                                    .font(Theme.numeral(16))
                                    .foregroundStyle(Theme.forest)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if let food = selected {
                Section {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        TextField("Grams", text: $grams)
                            .keyboardType(.decimalPad)
                            .font(Theme.numeral(34))
                            .foregroundStyle(Theme.ink)
                            .frame(minWidth: 90, alignment: .leading)
                        Text("g")
                            .font(Theme.display(.title3))
                            .foregroundStyle(Theme.muted)
                        Spacer()
                        Text("\(food.protein(for: parsedGrams).oneDecimal) g protein")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.forest)
                    }
                    Button("Add \(food.name)") {
                        add(name: food.name, grams: parsedGrams, protein: food.protein(for: parsedGrams))
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(parsedGrams <= 0)
                    .listRowBackground(Color.clear)
                } header: {
                    Text(food.name)
                } footer: {
                    Text("\(food.servingName) is about \(Int(food.servingGrams)) g. Protein is \(food.proteinPer100g.oneDecimal) g per 100 g.")
                }
            }

            Section {
                Button {
                    scanning = true
                } label: {
                    Label("Scan a barcode", systemImage: "barcode.viewfinder")
                }
                .disabled(!BarcodeScannerView.isAvailable)
                if lookingUp {
                    ProgressView()
                }
                if let barcodeError {
                    Text(barcodeError)
                        .foregroundStyle(Theme.muted)
                }
            } header: {
                Text("Barcode")
            } footer: {
                Text("Product data from Open Food Facts.")
            }

            Section("Foods") {
                ForEach(FoodDatabase.search(query)) { food in
                    Button {
                        selected = food
                        grams = String(Int(food.servingGrams))
                    } label: {
                        HStack {
                            Text(food.name)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Text("\(food.proteinPer100g.oneDecimal) g per 100 g")
                                .font(.caption)
                                .foregroundStyle(Theme.muted)
                        }
                    }
                }
            }

            Section {
                TextField("Food name", text: $manualName)
                TextField("Protein (g)", text: $manualProtein)
                    .keyboardType(.decimalPad)
                Button("Add") {
                    add(name: manualName.isEmpty ? "Quick add" : manualName, grams: 0, protein: manualProtein.asNumber ?? 0)
                }
                .disabled((manualProtein.asNumber ?? 0) <= 0)
            } header: {
                Text("Quick add")
            } footer: {
                Text("Enter the protein from a label or app you trust.")
            }
        }
        .themedList()
        .scrollDismissesKeyboard(.interactively)
        .searchable(text: $query, prompt: "Chicken, eggs, yogurt")
        .sheet(isPresented: $scanning) {
            BarcodeScannerView { code in
                scanning = false
                Task { await lookUp(code) }
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var describePanel: some View {
        if store.hasPro {
            List {
                Section {
                    TextField("e.g. two eggs, a cup of Greek yogurt, 100 g chicken", text: $mealText, axis: .vertical)
                        .lineLimit(2...5)
                    Button {
                        Task { await estimate() }
                    } label: {
                        if estimating {
                            ProgressView()
                        } else {
                            Text("Estimate protein")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(mealText.trimmingCharacters(in: .whitespaces).isEmpty || estimating)
                    .listRowBackground(Color.clear)
                } header: {
                    Text("Describe your meal")
                } footer: {
                    Text("Estimates use typical portion sizes. Check each one before you add it.")
                }

                if noMatch {
                    Section {
                        Text("No known foods found. Try eggs, chicken or yogurt, or use Search.")
                            .foregroundStyle(Theme.muted)
                    }
                }

                if !estimates.isEmpty {
                    Section("Estimated foods") {
                        ForEach($estimates) { $item in
                            VStack(alignment: .leading, spacing: 6) {
                                TextField("Food", text: $item.name)
                                    .font(Theme.display(.headline))
                                HStack {
                                    TextField("Grams", value: $item.grams, format: .number)
                                        .keyboardType(.decimalPad)
                                    Text("g")
                                        .foregroundStyle(Theme.muted)
                                    Spacer()
                                    TextField("Protein", value: $item.protein, format: .number.precision(.fractionLength(1)))
                                        .keyboardType(.decimalPad)
                                    Text("g protein")
                                        .foregroundStyle(Theme.muted)
                                }
                                .font(.subheadline)
                            }
                        }
                        Button("Add \(estimates.count) to \(meal.title.lowercased())") {
                            addEstimates()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .listRowBackground(Color.clear)
                    }
                }
            }
            .themedList()
            .scrollDismissesKeyboard(.interactively)
        } else {
            ContentUnavailableView {
                Label("Describe meals with Pro", systemImage: "sparkles")
            } description: {
                Text("Type what you ate and get the protein estimate. Logging by search and quick add stays free.")
            } actions: {
                Button("See Pro") { showingPaywall = true }
                    .buttonStyle(PrimaryButtonStyle())
                    .frame(width: 240)
            }
        }
    }

    private func lookUp(_ code: String) async {
        lookingUp = true
        barcodeError = nil
        do {
            selected = try await OpenFoodFactsClient.lookup(barcode: code)
            grams = "100"
        } catch {
            barcodeError = (error as? LocalizedError)?.errorDescription ?? "Could not look up that barcode. Check your connection and try again."
        }
        lookingUp = false
    }

    private func estimate() async {
        estimating = true
        estimates = await MealEstimator.estimate(mealText)
        noMatch = estimates.isEmpty
        estimating = false
    }

    private func addEstimates() {
        for item in estimates {
            MealLogger.save(name: item.name, grams: item.grams, protein: item.protein, meal: meal,
                            into: context, healthEnabled: healthOn)
        }
        dismiss()
    }

    private func add(name: String, grams: Double, protein: Double) {
        MealLogger.save(name: name, grams: grams, protein: protein, meal: meal,
                        into: context, healthEnabled: healthOn)
        dismiss()
    }

    /// Re-logs every food in a favorite into the meal being added to, in one tap.
    private func logFavorite(_ favorite: SavedMeal) {
        for food in favorite.foods {
            MealLogger.save(name: food.name, grams: food.grams, protein: food.protein, meal: meal,
                            into: context, healthEnabled: healthOn)
        }
        dismiss()
    }
}
