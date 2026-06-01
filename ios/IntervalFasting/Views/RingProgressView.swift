import SwiftUI

/// A circular progress ring with the elapsed time in the center.
struct RingProgressView: View {
    let progress: Double
    let elapsed: TimeInterval
    let goal: TimeInterval
    let isFasting: Bool

    private var remaining: TimeInterval { max(0, goal - elapsed) }
    private var goalReached: Bool { elapsed >= goal && goal > 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.orange.opacity(0.15), lineWidth: 18)

            Circle()
                .trim(from: 0, to: max(0.001, progress))
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: goalReached
                                           ? [.green, .mint]
                                           : [.orange, .yellow, .orange]),
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.4), value: progress)

            VStack(spacing: 6) {
                Text(isFasting ? "Elapsed" : "Ready to fast")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(TimeFormatting.clock(elapsed))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())

                if isFasting {
                    Text(goalReached
                         ? "Goal reached 🎉"
                         : "\(TimeFormatting.compact(remaining)) to goal")
                        .font(.footnote)
                        .foregroundStyle(goalReached ? .green : .secondary)
                }
            }
        }
        .padding(24)
    }
}
