import Foundation
import HealthKit

/// Optional Apple Health sync. Logged protein and weight are written; weight is read in once.
/// Turning sync off stops new writes and leaves everything on this iPhone.
enum HealthSync {
    private static let store = HKHealthStore()
    private static let protein = HKQuantityType(.dietaryProtein)
    private static let mass = HKQuantityType(.bodyMass)

    static var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    static func requestAccess() async throws {
        try await store.requestAuthorization(toShare: [protein, mass], read: [mass])
    }

    static func writeProtein(grams: Double, at date: Date) async {
        guard isAvailable, grams > 0, store.authorizationStatus(for: protein) == .sharingAuthorized else { return }
        let quantity = HKQuantity(unit: .gram(), doubleValue: grams)
        let sample = HKQuantitySample(type: protein, quantity: quantity, start: date, end: date)
        try? await store.save(sample)
    }

    static func writeWeight(kg: Double, at date: Date) async {
        guard isAvailable, store.authorizationStatus(for: mass) == .sharingAuthorized else { return }
        let quantity = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: kg)
        let sample = HKQuantitySample(type: mass, quantity: quantity, start: date, end: date)
        try? await store.save(sample)
    }

    static func importWeights(since start: Date) async -> [(date: Date, kg: Double)] {
        guard isAvailable else { return [] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: nil)
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: mass, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                let values = (samples as? [HKQuantitySample] ?? []).map {
                    (date: $0.startDate, kg: $0.quantity.doubleValue(for: .gramUnit(with: .kilo)))
                }
                continuation.resume(returning: values)
            }
            store.execute(query)
        }
    }
}
