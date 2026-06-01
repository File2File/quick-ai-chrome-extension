import Foundation
import Combine

/// Central source of truth for the active fast, history, and the chosen
/// protocol. Persists everything to `UserDefaults` so state survives relaunch.
@MainActor
final class FastingStore: ObservableObject {
    @Published private(set) var activeSession: FastingSession?
    @Published private(set) var history: [FastingSession] = []
    @Published var selectedProtocol: FastingProtocol {
        didSet { persistSelectedProtocol() }
    }

    private let defaults: UserDefaults
    private let notifications: NotificationManaging

    private enum Key {
        static let active = "fasting.active"
        static let history = "fasting.history"
        static let selectedProtocol = "fasting.selectedProtocol"
    }

    init(defaults: UserDefaults = .standard,
         notifications: NotificationManaging = NotificationManager()) {
        self.defaults = defaults
        self.notifications = notifications
        self.selectedProtocol = Self.loadProtocol(from: defaults) ?? .default
        self.activeSession = Self.load(FastingSession.self, key: Key.active, from: defaults)
        self.history = Self.load([FastingSession].self, key: Key.history, from: defaults) ?? []
    }

    var isFasting: Bool { activeSession != nil }

    // MARK: - Fast lifecycle

    func startFast(at date: Date = Date()) {
        guard activeSession == nil else { return }
        let session = FastingSession(protocolName: selectedProtocol.name,
                                     goalDuration: selectedProtocol.fastingDuration,
                                     startDate: date)
        activeSession = session
        persistActive()
        Task { await notifications.scheduleGoalNotification(for: session) }
    }

    func endFast(at date: Date = Date()) {
        guard var session = activeSession else { return }
        session.endDate = max(date, session.startDate)
        history.insert(session, at: 0)
        activeSession = nil
        persistActive()
        persistHistory()
        notifications.cancelGoalNotification()
    }

    /// Lets the user back-date the start of an in-progress fast.
    func adjustStart(to date: Date) {
        guard var session = activeSession, date <= Date() else { return }
        session = FastingSession(id: session.id,
                                 protocolName: session.protocolName,
                                 goalDuration: session.goalDuration,
                                 startDate: date)
        activeSession = session
        persistActive()
        Task { await notifications.scheduleGoalNotification(for: session) }
    }

    func deleteHistory(_ session: FastingSession) {
        history.removeAll { $0.id == session.id }
        persistHistory()
    }

    func clearHistory() {
        history.removeAll()
        persistHistory()
    }

    // MARK: - Stats

    /// Number of consecutive days (ending today or yesterday) with a fast that
    /// reached its goal.
    var currentStreak: Int {
        let calendar = Calendar.current
        let successDays = Set(history
            .filter { $0.reachedGoal() }
            .map { calendar.startOfDay(for: $0.endDate ?? $0.startDate) })
        guard !successDays.isEmpty else { return 0 }

        var streak = 0
        var day = calendar.startOfDay(for: Date())
        if !successDays.contains(day) {
            // Allow the streak to still count if yesterday was a success.
            day = calendar.date(byAdding: .day, value: -1, to: day)!
            guard successDays.contains(day) else { return 0 }
        }
        while successDays.contains(day) {
            streak += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return streak
    }

    var totalCompletedFasts: Int {
        history.filter { $0.reachedGoal() }.count
    }

    var averageFastDuration: TimeInterval {
        guard !history.isEmpty else { return 0 }
        let total = history.reduce(0) { $0 + $1.elapsed() }
        return total / Double(history.count)
    }

    var longestFast: TimeInterval {
        history.map { $0.elapsed() }.max() ?? 0
    }

    // MARK: - Persistence

    private func persistActive() {
        Self.save(activeSession, key: Key.active, to: defaults)
    }

    private func persistHistory() {
        Self.save(history, key: Key.history, to: defaults)
    }

    private func persistSelectedProtocol() {
        Self.save(selectedProtocol, key: Key.selectedProtocol, to: defaults)
    }

    private static func loadProtocol(from defaults: UserDefaults) -> FastingProtocol? {
        load(FastingProtocol.self, key: Key.selectedProtocol, from: defaults)
    }

    private static func save<T: Encodable>(_ value: T?, key: String, to defaults: UserDefaults) {
        if let value, let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String, from defaults: UserDefaults) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}
