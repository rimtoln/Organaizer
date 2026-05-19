import Foundation

enum ReminderHelpers {
    static func computeReminderMillis(date: Date, hour: Int, minute: Int) -> Int64 {
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        comps.hour = min(23, max(0, hour))
        comps.minute = min(59, max(0, minute))
        var dt = Calendar.current.date(from: comps) ?? date
        var millis = Int64(dt.timeIntervalSince1970 * 1000)
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        if millis <= now {
            dt = Calendar.current.date(byAdding: .day, value: 1, to: dt) ?? dt
            millis = Int64(dt.timeIntervalSince1970 * 1000)
        }
        return millis
    }

    static func computeEventAndReminder(date: Date, hour: Int, minute: Int, minutesBefore: Int) -> (event: Int64, notify: Int64) {
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        comps.hour = min(23, max(0, hour))
        comps.minute = min(59, max(0, minute))
        var eventDate = Calendar.current.date(from: comps) ?? date
        var eventMillis = Int64(eventDate.timeIntervalSince1970 * 1000)
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        if eventMillis <= now {
            eventDate = Calendar.current.date(byAdding: .day, value: 1, to: eventDate) ?? eventDate
            eventMillis = Int64(eventDate.timeIntervalSince1970 * 1000)
        }
        let reminderMillis = eventMillis - Int64(max(0, minutesBefore)) * 60_000
        let notifyAt = reminderMillis > now ? reminderMillis : eventMillis
        return (eventMillis, notifyAt)
    }

    static func endOfDayDate(hour: Int = 21, minute: Int = 0) -> Date {
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        comps.hour = hour
        comps.minute = minute
        comps.second = 0
        var target = Calendar.current.date(from: comps) ?? Date()
        if target <= Date() {
            target = Calendar.current.date(byAdding: .day, value: 1, to: target) ?? target
        }
        return target
    }
}
