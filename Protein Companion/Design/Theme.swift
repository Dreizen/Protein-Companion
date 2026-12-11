import SwiftUI

/// Warm paper, deep forest ink and an apricot accent. Serif headings, rounded numerals.
enum Theme {
    static let paper = adaptive(light: (0.969, 0.949, 0.910), dark: (0.067, 0.086, 0.075))
    static let card = adaptive(light: (1.000, 0.992, 0.973), dark: (0.114, 0.141, 0.125))
    static let ink = adaptive(light: (0.106, 0.149, 0.125), dark: (0.925, 0.937, 0.918))
    static let muted = adaptive(light: (0.408, 0.439, 0.412), dark: (0.620, 0.659, 0.635))
    static let forest = adaptive(light: (0.110, 0.353, 0.263), dark: (0.455, 0.769, 0.588))
    static let apricot = adaptive(light: (0.949, 0.596, 0.290), dark: (0.976, 0.694, 0.427))

    static func display(_ style: Font.TextStyle = .largeTitle) -> Font {
        .system(style, design: .serif).weight(.semibold)
    }

    static func numeral(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    private static func adaptive(light: (Double, Double, Double), dark: (Double, Double, Double)) -> Color {
        Color(uiColor: UIColor { trait in
            let c = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
        })
    }
}
