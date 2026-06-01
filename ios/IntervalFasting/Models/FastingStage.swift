import Foundation

/// Physiological milestones the body passes through during a fast. Used to
/// give the user motivating context about what's happening inside.
struct FastingStage: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let detail: String
    let symbol: String
    /// Hours into the fast at which this stage begins.
    let startHour: Double

    static let all: [FastingStage] = [
        FastingStage(title: "Fed state",
                     detail: "Blood sugar rises as the last meal is digested.",
                     symbol: "fork.knife",
                     startHour: 0),
        FastingStage(title: "Blood sugar settles",
                     detail: "Insulin drops and your body finishes absorbing nutrients.",
                     symbol: "drop",
                     startHour: 4),
        FastingStage(title: "Fat burning begins",
                     detail: "Glycogen stores deplete and fat becomes the main fuel.",
                     symbol: "flame",
                     startHour: 12),
        FastingStage(title: "Ketosis",
                     detail: "The liver produces ketones for steady energy.",
                     symbol: "bolt.heart",
                     startHour: 16),
        FastingStage(title: "Autophagy ramps up",
                     detail: "Cells recycle damaged components and repair.",
                     symbol: "arrow.triangle.2.circlepath",
                     startHour: 18),
        FastingStage(title: "Deep autophagy",
                     detail: "Growth hormone rises and cellular cleanup peaks.",
                     symbol: "sparkles",
                     startHour: 24)
    ]

    /// Returns the current and next stage for a given elapsed time.
    static func current(forHours hours: Double) -> (current: FastingStage, next: FastingStage?) {
        let sorted = all.sorted { $0.startHour < $1.startHour }
        var current = sorted[0]
        var next: FastingStage? = sorted.count > 1 ? sorted[1] : nil
        for (index, stage) in sorted.enumerated() where hours >= stage.startHour {
            current = stage
            next = index + 1 < sorted.count ? sorted[index + 1] : nil
        }
        return (current, next)
    }
}
