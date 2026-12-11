import SwiftUI

/// The day's protein ring. Forest while filling, apricot with a soft glow once the target is reached.
struct ProgressRing: View {
    var progress: Double
    var reached = false
    var lineWidth: CGFloat = 16

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.forest.opacity(0.1), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(reached ? Theme.apricot : Theme.forest, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: Theme.apricot.opacity(reached ? 0.45 : 0), radius: 12)
                .animation(.smooth(duration: 0.6), value: progress)
                .animation(.smooth, value: reached)
        }
    }
}
