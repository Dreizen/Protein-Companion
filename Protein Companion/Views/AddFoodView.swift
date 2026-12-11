import SwiftUI

struct AddFoodView: View {
    let meal: MealSlot

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(StoreManager.self) private var store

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

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding()

                if mode == .search {
                    searchList
                } else {
                    describePanel
                }
            }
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
            if let food = selected {
                Section {
                    HStack {
                        TextField("Grams", text: $grams)
                            .keyboardType(.decimalPad)
                        Text("g").foregroundStyle(.secondary)
                    }
                    Button("Add \(food.name)") {
                        add(name: food.name, grams: parsedGrams, protein: food.protein(for: parsedGrams))
                    }
                    .disabled(parsedGrams <= 0)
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
                        .foregroundStyle(.secondary)
                }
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
                            Spacer()
                            Text("\(food.proteinPer100g.oneDecimal) g per 100 g")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }

            Section {
                TextField("Food name", text: $manualName)
                TextField("Protein (g)", text: $manualProtein)
                    .keyboardType(.decimalPad)
                Button("Add") {
                    add(name: manualName.isEmpty ? "Quick add" : manualName, grams: 0, protein: manualProtein.asNumber ?? 0)
                }
                .disabled(manualProtein.asNumber == nil)
            } header: {
                Text("Quick add")
            } footer: {
                Text("Enter the protein from a label or app you trust.")
            }
        }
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
                    .disabled(mealText.trimmingCharacters(in: .whitespaces).isEmpty || estimating)
                } header: {
                    Text("Describe your meal")
                } footer: {
                    Text("Estimates use typical portion sizes. Check each one before you add it.")
                }

                if noMatch {
                    Section {
                        Text("No known foods found. Try words like eggs, chicken or yogurt, or use Search.")
                            .foregroundStyle(.secondary)
                    }
                }

                if !estimates.isEmpty {
                    Section("Estimated foods") {
                        ForEach($estimates) { $item in
                            VStack(alignment: .leading, spacing: 6) {
                                TextField("Food", text: $item.name)
                                    .font(.headline)
                                HStack {
                                    TextField("Grams", value: $item.grams, format: .number)
                                        .keyboardType(.decimalPad)
                                    Text("g")
                                    Spacer()
                                    TextField("Protein", value: $item.protein, format: .number.precision(.fractionLength(1)))
                                        .keyboardType(.decimalPad)
                                    Text("g protein")
                                }
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            }
                        }
                        Button("Add \(estimates.count) to \(meal.title.lowercased())") {
                            addEstimates()
                        }
                    }
                }
            }
        } else {
            ContentUnavailableView {
                Label("Describe meals with Pro", systemImage: "sparkles")
            } description: {
                Text("Type what you ate and get the protein estimate. Logging by search and quick add stays free.")
            } actions: {
                Button("See Pro") { showingPaywall = true }
                    .buttonStyle(.borderedProminent)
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
            context.insert(FoodEntry(date: .now, meal: meal, name: item.name, grams: item.grams, protein: item.protein))
        }
        dismiss()
    }

    private func add(name: String, grams: Double, protein: Double) {
        context.insert(FoodEntry(date: .now, meal: meal, name: name, grams: grams, protein: protein))
        dismiss()
    }
}
