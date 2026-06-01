import Foundation

/// A fasting protocol defines how long the fasting window lasts versus the
/// eating window over a 24-hour day (e.g. 16:8 means 16h fasting / 8h eating).
struct FastingProtocol: Identifiable, Codable, Hashable {
    var id: String { name }

    let name: String
    let shortDescription: String
    /// Length of the fasting window in hours.
    let fastingHours: Double

    var eatingHours: Double { max(0, 24 - fastingHours) }

    var fastingDuration: TimeInterval { fastingHours * 3600 }

    /// Built-in protocols offered to the user.
    static let presets: [FastingProtocol] = [
        FastingProtocol(name: "14:10",
                        shortDescription: "Gentle start — 14h fast, 10h eating",
                        fastingHours: 14),
        FastingProtocol(name: "16:8",
                        shortDescription: "Most popular — 16h fast, 8h eating",
                        fastingHours: 16),
        FastingProtocol(name: "18:6",
                        shortDescription: "18h fast, 6h eating window",
                        fastingHours: 18),
        FastingProtocol(name: "20:4",
                        shortDescription: "Warrior diet — 20h fast, 4h eating",
                        fastingHours: 20),
        FastingProtocol(name: "OMAD",
                        shortDescription: "One meal a day — 23h fast",
                        fastingHours: 23)
    ]

    static let `default` = presets[1] // 16:8

    /// Builds a custom protocol from an arbitrary number of fasting hours.
    static func custom(hours: Double) -> FastingProtocol {
        let clamped = min(max(hours, 1), 23)
        let whole = Int(clamped.rounded())
        return FastingProtocol(name: "\(whole):\(24 - whole)",
                               shortDescription: "Custom — \(whole)h fast",
                               fastingHours: clamped)
    }
}
