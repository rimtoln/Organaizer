import Foundation
import SwiftData
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    private let reminderOffset = 100_000

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func rescheduleAll(context: ModelContext) {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        if let tasks = try? context.fetch(FetchDescriptor<PlannerTask>()) {
            for task in tasks where task.reminderTimeMillis > 0 && !task.isDone {
                scheduleTask(task)
            }
        }
        if let reminders = try? context.fetch(FetchDescriptor<ReminderItem>()) {
            for item in reminders where item.eventTimeMillis > now {
                scheduleReminder(item)
            }
        }
        scheduleEndOfDay()
    }

    func scheduleTask(_ task: PlannerTask) {
        guard task.reminderTimeMillis > 0, !task.isDone else {
            cancelTask(task)
            return
        }
        let fire = Date(timeIntervalSince1970: TimeInterval(task.reminderTimeMillis) / 1000)
        guard fire > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = task.title
        content.body = "Time to complete your task"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, fire.timeIntervalSinceNow), repeats: false)
        let id = taskNotificationId(task)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    func cancelTask(_ task: PlannerTask) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskNotificationId(task)])
    }

    func scheduleReminder(_ item: ReminderItem) {
        let event = Date(timeIntervalSince1970: TimeInterval(item.eventTimeMillis) / 1000)
        let notify = event.addingTimeInterval(TimeInterval(-item.minutesBefore * 60))
        let fire = notify > Date() ? notify : event
        guard fire > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = item.title
        let fmt = DateFormatter()
        fmt.dateFormat = "HH:mm"
        let eventStr = fmt.string(from: event)
        content.body = item.minutesBefore > 0
            ? "Event at \(eventStr) (reminder \(item.minutesBefore) min before)"
            : "Event at \(eventStr)"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, fire.timeIntervalSinceNow), repeats: false)
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: reminderNotificationId(item), content: content, trigger: trigger)
        )
    }

    func cancelReminder(_ item: ReminderItem) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminderNotificationId(item)])
    }

    func scheduleEndOfDay() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["end_of_day"])
        let fire = ReminderHelpers.endOfDayDate()
        let content = UNMutableNotificationContent()
        content.title = "Organaizer"
        content.body = "Day summary"
        content.sound = .default
        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "end_of_day", content: content, trigger: trigger))
    }

    func deliverEndOfDaySummary(incompleteTasks: [String], missedHabits: [String]) {
        let content = UNMutableNotificationContent()
        if incompleteTasks.isEmpty && missedHabits.isEmpty {
            content.title = "Great day!"
            content.body = "Everything is done"
        } else {
            content.title = "Day summary — incomplete"
            var lines: [String] = []
            if !incompleteTasks.isEmpty { lines.append("Tasks: \(incompleteTasks.joined(separator: ", "))") }
            if !missedHabits.isEmpty { lines.append("Habits: \(missedHabits.joined(separator: ", "))") }
            content.body = lines.joined(separator: "\n")
        }
        content.sound = .default
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "eod_\(UUID().uuidString)", content: content, trigger: nil)
        )
        scheduleEndOfDay()
    }

    private func taskNotificationId(_ task: PlannerTask) -> String {
        "task_\(task.persistentModelID.hashValue)"
    }

    private func reminderNotificationId(_ item: ReminderItem) -> String {
        "reminder_\(reminderOffset + item.persistentModelID.hashValue)"
    }
}
