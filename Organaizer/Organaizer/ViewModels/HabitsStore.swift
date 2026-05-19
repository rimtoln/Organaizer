import Foundation
import SwiftData

@Observable
@MainActor
final class HabitsStore {
    var currentYear: Int
    var currentMonth: Int
    var habitRows: [HabitRowUi] = []
    var overallPercent = 0

    private let context: ModelContext

    init(context: ModelContext) {
        let now = Date()
        let ym = DateHelpers.yearMonth(from: now)
        currentYear = ym.year
        currentMonth = ym.month
        self.context = context
        reload()
    }

    var isCurrentMonth: Bool {
        let now = DateHelpers.yearMonth(from: Date())
        return now.year == currentYear && now.month == currentMonth
    }

    func shiftMonth(_ delta: Int) {
        var m = currentMonth + delta
        var y = currentYear
        while m < 1 { m += 12; y -= 1 }
        while m > 12 { m -= 12; y += 1 }
        currentMonth = m
        currentYear = y
        reload()
    }

    func reload() {
        let habits = (try? context.fetch(FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.title)]))) ?? []
        let (startEpoch, endEpoch) = monthEpochRange()
        let logs = fetchLogs(from: startEpoch, to: endEpoch)
        let today = Calendar.current.component(.day, from: Date())
        let daysInMonth = DateHelpers.daysInMonth(year: currentYear, month: currentMonth)
        let isThisMonth = isCurrentMonth
        let gridStart = isThisMonth ? today : 1
        let gridEnd = daysInMonth
        let trackEnd = isThisMonth ? today : gridEnd
        let trackingDays = max(1, trackEnd - gridStart + 1)

        var rows: [HabitRowUi] = []
        for habit in habits {
            let habitLogs = logs.filter { $0.habit?.persistentModelID == habit.persistentModelID }
            var states: [Int: HabitCellState] = [:]
            for log in habitLogs where log.completed && !log.skipped {
                let day = Calendar.current.component(.day, from: DateHelpers.date(fromEpochDay: log.dateEpochDay))
                states[day] = .done
            }
            let doneCount = states.filter { $0.key >= gridStart && $0.key <= trackEnd && $0.value == .done }.count
            let pct = (doneCount * 100) / trackingDays
            rows.append(HabitRowUi(habit: habit, gridStartDay: gridStart, gridEndDay: gridEnd, trackingDays: trackingDays, dayStates: states, percent: pct))
        }
        habitRows = rows
        overallPercent = rows.isEmpty ? 0 : rows.map(\.percent).reduce(0, +) / rows.count
    }

    func cycleDay(habit: Habit, dayOfMonth: Int) {
        var comps = DateComponents()
        comps.year = currentYear
        comps.month = currentMonth
        comps.day = dayOfMonth
        guard let date = Calendar.current.date(from: comps) else { return }
        let epoch = DateHelpers.epochDay(from: date)
        let existing = fetchLog(habit: habit, epoch: epoch)
        if let log = existing, log.completed && !log.skipped {
            context.delete(log)
        } else {
            if let log = existing { context.delete(log) }
            let log = HabitLog(dateEpochDay: epoch, completed: true, skipped: false)
            log.habit = habit
            context.insert(log)
        }
        try? context.save()
        reload()
    }

    func addHabit(title: String) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        context.insert(Habit(title: title.trimmingCharacters(in: .whitespaces)))
        try? context.save()
        reload()
    }

    func deleteHabit(_ habit: Habit) {
        let logs = fetchAllLogs(for: habit)
        logs.forEach { context.delete($0) }
        context.delete(habit)
        try? context.save()
        reload()
    }

    private func monthEpochRange() -> (Int64, Int64) {
        var startComps = DateComponents(year: currentYear, month: currentMonth, day: 1)
        let start = Calendar.current.date(from: startComps)!
        let days = DateHelpers.daysInMonth(year: currentYear, month: currentMonth)
        var endComps = DateComponents(year: currentYear, month: currentMonth, day: days)
        let end = Calendar.current.date(from: endComps)!
        return (DateHelpers.epochDay(from: start), DateHelpers.epochDay(from: end))
    }

    private func fetchLogs(from: Int64, to: Int64) -> [HabitLog] {
        let descriptor = FetchDescriptor<HabitLog>(
            predicate: #Predicate { $0.dateEpochDay >= from && $0.dateEpochDay <= to }
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    private func fetchLog(habit: Habit, epoch: Int64) -> HabitLog? {
        fetchLogs(from: epoch, to: epoch).first { $0.habit?.persistentModelID == habit.persistentModelID }
    }

    private func fetchAllLogs(for habit: Habit) -> [HabitLog] {
        let all = (try? context.fetch(FetchDescriptor<HabitLog>())) ?? []
        return all.filter { $0.habit?.persistentModelID == habit.persistentModelID }
    }
}
