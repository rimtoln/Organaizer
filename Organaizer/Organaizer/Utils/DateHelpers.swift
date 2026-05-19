import Foundation

enum DateHelpers {
    private static var calendar: Calendar {
        var c = Calendar.current
        c.firstWeekday = 2 // Monday
        return c
    }

    static func epochDay(from date: Date) -> Int64 {
        let start = calendar.startOfDay(for: date)
        let ref = calendar.date(from: DateComponents(year: 1970, month: 1, day: 1))!
        let refStart = calendar.startOfDay(for: ref)
        return Int64(calendar.dateComponents([.day], from: refStart, to: start).day ?? 0)
    }

    static func date(fromEpochDay day: Int64) -> Date {
        let ref = calendar.date(from: DateComponents(year: 1970, month: 1, day: 1))!
        return calendar.date(byAdding: .day, value: Int(day), to: calendar.startOfDay(for: ref))!
    }

    static func startOfWeek(for date: Date) -> Date {
        let comps = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: comps) ?? date
    }

    static func dayLabelShort(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEE"
        return f.string(from: date)
    }

    static func monthLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "MMM"
        return f.string(from: date)
    }

    static func monthTitle(year: Int, month: Int) -> String {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = 1
        let date = calendar.date(from: comps) ?? Date()
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "MMMM yyyy"
        return f.string(from: date)
    }

    static func yearMonth(from date: Date) -> (year: Int, month: Int) {
        let c = calendar.dateComponents([.year, .month], from: date)
        return (c.year ?? 2026, c.month ?? 1)
    }

    static func daysInMonth(year: Int, month: Int) -> Int {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = 1
        guard let d = calendar.date(from: comps),
              let range = calendar.range(of: .day, in: .month, for: d) else { return 30 }
        return range.count
    }
}
