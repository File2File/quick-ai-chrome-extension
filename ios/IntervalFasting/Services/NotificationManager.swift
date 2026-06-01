import Foundation
import UserNotifications

/// Abstraction so the store can be tested without touching the system
/// notification center.
protocol NotificationManaging {
    func requestAuthorization() async
    func scheduleGoalNotification(for session: FastingSession) async
    func cancelGoalNotification()
}

/// Schedules a local notification for when the fasting goal is reached.
final class NotificationManager: NotificationManaging {
    private let center = UNUserNotificationCenter.current()
    private let goalIdentifier = "fasting.goal.reached"

    func requestAuthorization() async {
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func scheduleGoalNotification(for session: FastingSession) async {
        cancelGoalNotification()

        let remaining = session.goalDate.timeIntervalSinceNow
        guard remaining > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Goal reached! 🎉"
        content.body = "You've completed your \(session.protocolName) fast. Time to break it mindfully."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: remaining, repeats: false)
        let request = UNNotificationRequest(identifier: goalIdentifier,
                                            content: content,
                                            trigger: trigger)
        try? await center.add(request)
    }

    func cancelGoalNotification() {
        center.removePendingNotificationRequests(withIdentifiers: [goalIdentifier])
    }
}
