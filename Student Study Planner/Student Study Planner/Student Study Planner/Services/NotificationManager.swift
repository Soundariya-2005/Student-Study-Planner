import Foundation
import UserNotifications

@MainActor
@Observable
final class NotificationManager {
    static let shared = NotificationManager()

    var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private init() {}

    func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorizationStatus()
            return granted
        } catch {
            return false
        }
    }

    func scheduleTaskReminder(taskID: UUID, title: String, courseCode: String?, at date: Date) async {
        guard date > Date() else { return }
        if authorizationStatus == .notDetermined {
            _ = await requestAuthorization()
        }

        let content = UNMutableNotificationContent()
        content.title = courseCode.map { "\($0) · Study Reminder" } ?? "Study Reminder"
        content.body = title
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: date
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: taskReminderID(taskID),
            content: content,
            trigger: trigger
        )
        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelTaskReminder(taskID: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [taskReminderID(taskID)])
    }

    func scheduleExamReminder(examID: UUID, title: String, courseCode: String?, examDate: Date) async {
        guard let reminderDate = Calendar.current.date(byAdding: .day, value: -1, to: examDate),
              reminderDate > Date() else { return }

        if authorizationStatus == .notDetermined {
            _ = await requestAuthorization()
        }

        let content = UNMutableNotificationContent()
        content.title = courseCode.map { "\($0) Exam Tomorrow" } ?? "Exam Tomorrow"
        content.body = "\(title) is scheduled for \(examDate.shortTimeLabel)."
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminderDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: examReminderID(examID),
            content: content,
            trigger: trigger
        )
        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelExamReminder(examID: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [examReminderID(examID)])
    }

    private func taskReminderID(_ id: UUID) -> String { "task-\(id.uuidString)" }
    private func examReminderID(_ id: UUID) -> String { "exam-\(id.uuidString)" }
}
