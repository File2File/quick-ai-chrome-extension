import XCTest
@testable import IntervalFasting

final class FastingLogicTests: XCTestCase {

    // MARK: - FastingProtocol

    func testEatingHoursComplementFastingHours() {
        let plan = FastingProtocol.presets.first { $0.name == "16:8" }!
        XCTAssertEqual(plan.fastingHours, 16)
        XCTAssertEqual(plan.eatingHours, 8)
        XCTAssertEqual(plan.fastingDuration, 16 * 3600)
    }

    func testCustomProtocolClampsToValidRange() {
        XCTAssertEqual(FastingProtocol.custom(hours: 100).fastingHours, 23)
        XCTAssertEqual(FastingProtocol.custom(hours: 0).fastingHours, 1)
    }

    // MARK: - FastingSession

    func testProgressAndGoalDetection() {
        let start = Date()
        let session = FastingSession(protocolName: "16:8",
                                     goalDuration: 16 * 3600,
                                     startDate: start)
        let halfway = start.addingTimeInterval(8 * 3600)
        XCTAssertEqual(session.progress(asOf: halfway), 0.5, accuracy: 0.001)
        XCTAssertFalse(session.reachedGoal(asOf: halfway))

        let goalTime = start.addingTimeInterval(16 * 3600)
        XCTAssertTrue(session.reachedGoal(asOf: goalTime))
        XCTAssertEqual(session.progress(asOf: goalTime), 1.0, accuracy: 0.001)
    }

    func testProgressNeverExceedsOne() {
        let start = Date()
        let session = FastingSession(protocolName: "16:8",
                                     goalDuration: 16 * 3600,
                                     startDate: start)
        let wayPast = start.addingTimeInterval(40 * 3600)
        XCTAssertEqual(session.progress(asOf: wayPast), 1.0)
    }

    // MARK: - FastingStage

    func testStageProgression() {
        XCTAssertEqual(FastingStage.current(forHours: 0).current.title, "Fed state")
        XCTAssertEqual(FastingStage.current(forHours: 13).current.title, "Fat burning begins")
        XCTAssertEqual(FastingStage.current(forHours: 17).current.title, "Ketosis")
        XCTAssertNil(FastingStage.current(forHours: 30).next)
    }

    // MARK: - FastingStore

    @MainActor
    func testStartAndEndFastUpdatesHistory() {
        let store = makeStore()
        XCTAssertFalse(store.isFasting)

        let start = Date().addingTimeInterval(-17 * 3600)
        store.startFast(at: start)
        XCTAssertTrue(store.isFasting)

        store.endFast()
        XCTAssertFalse(store.isFasting)
        XCTAssertEqual(store.history.count, 1)
        XCTAssertTrue(store.history[0].reachedGoal())
    }

    @MainActor
    func testStreakCountsConsecutiveSuccessfulDays() {
        let store = makeStore()
        let calendar = Calendar.current
        let goal = FastingProtocol.default.fastingDuration

        for daysAgo in 0..<3 {
            let day = calendar.date(byAdding: .day, value: -daysAgo, to: Date())!
            store.startFast(at: day.addingTimeInterval(-goal - 60))
            store.endFast(at: day)
        }
        XCTAssertEqual(store.currentStreak, 3)
    }

    @MainActor
    func testTimeFormattingClock() {
        XCTAssertEqual(TimeFormatting.clock(3661), "01:01:01")
        XCTAssertEqual(TimeFormatting.compact(58 * 60), "58m")
        XCTAssertEqual(TimeFormatting.compact(16 * 3600 + 8 * 60), "16h 8m")
    }

    // MARK: - Helpers

    @MainActor
    private func makeStore() -> FastingStore {
        let suite = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        return FastingStore(defaults: suite, notifications: NoopNotifications())
    }
}

private struct NoopNotifications: NotificationManaging {
    func requestAuthorization() async {}
    func scheduleGoalNotification(for session: FastingSession) async {}
    func cancelGoalNotification() {}
}
