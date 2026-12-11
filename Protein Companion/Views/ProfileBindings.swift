import SwiftUI

extension ProfileStore {
    /// Weight in the unit the user chose. The profile stores kilograms.
    var weightBinding: Binding<Double> {
        Binding(
            get: { self.profile.displayWeight(kg: self.profile.weightKg) },
            set: { self.profile.weightKg = self.profile.kilograms(fromDisplay: $0) }
        )
    }
}

extension String {
    /// A number typed with a point or a comma as the decimal separator.
    var asNumber: Double? {
        Double(replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces))
    }
}
