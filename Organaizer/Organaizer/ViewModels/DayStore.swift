import Foundation
import SwiftData

@Observable
@MainActor
final class DayStore {
    var selectedDate = Date()
    var weekColumns: [DayColumnUi] = []
    var tasksForDay: [TaskUi] = []
    var weeklyGoals: [WeeklyGoal] = []

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        TaskRollover.rollIncompleteToToday(context: context)
        reload()
    }

    func reload() {
        loadWeek()
        loadTasks()
        loadWeeklyGoals()
    }

    func selectDate(_ date: Date) {
        selectedDate = date
        loadTasks()
        loadWeeklyGoals()
    }

    func shiftWeek(_ delta: Int) {
        if let d = Calendar.current.date(byAdding: .weekOfYear, value: delta, to: selectedDate) {
            selectedDate = d
            reload()
        }
    }

    private func loadWeek() {
        let weekStart = DateHelpers.startOfWeek(for: selectedDate)
        var columns: [DayColumnUi] = []
        for offset in 0..<7 {
            guard let day = Calendar.current.date(byAdding: .day, value: offset, to: weekStart) else { continue }
            let epoch = DateHelpers.epochDay(from: day)
            let tasks = fetchTasks(epochDay: epoch)
            let subs = fetchSubitems(for: tasks)
            let done = tasks.filter { t in
                let s = subs.filter { $0.task?.persistentModelID == t.persistentModelID }
                if s.isEmpty { return t.isDone }
                return s.allSatisfy(\.isDone)
            }.count
            let pct = tasks.isEmpty ? 0 : (done * 100) / tasks.count
            columns.append(DayColumnUi(date: day, tasks: tasks, subitems: subs, completionPercent: pct))
        }
        weekColumns = columns
    }

    private func loadTasks() {
        let epoch = DateHelpers.epochDay(from: selectedDate)
        let tasks = fetchTasks(epochDay: epoch)
        tasksForDay = tasks.map { t in
            let subs = (t.subitems ?? []).sorted { $0.sortOrder < $1.sortOrder }
            return TaskUi(task: t, subitems: subs)
        }
    }

    private func loadWeeklyGoals() {
        let weekStart = DateHelpers.epochDay(from: DateHelpers.startOfWeek(for: selectedDate))
        let descriptor = FetchDescriptor<WeeklyGoal>(
            predicate: #Predicate { $0.weekStartEpochDay == weekStart },
            sortBy: [SortDescriptor(\.title)]
        )
        weeklyGoals = (try? context.fetch(descriptor)) ?? []
    }

    func toggleTask(_ ui: TaskUi) {
        if ui.subitems.isEmpty {
            ui.task.isDone.toggle()
        } else {
            let newDone = !ui.isEffectivelyDone
            for s in ui.subitems { s.isDone = newDone }
            ui.task.isDone = newDone
        }
        syncReminder(ui.task)
        try? context.save()
        reload()
    }

    func addTask(title: String, category: TaskCategory, mode: ReminderMode, hour: Int, minute: Int, minutesBefore: Int) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let day = selectedDate
        let epoch = DateHelpers.epochDay(from: day)
        var eventMillis: Int64 = 0
        var reminderMillis: Int64 = 0
        var before = 0
        switch mode {
        case .none: break
        case .atTime:
            reminderMillis = ReminderHelpers.computeReminderMillis(date: day, hour: hour, minute: minute)
            eventMillis = reminderMillis
        case .beforeEvent:
            let pair = ReminderHelpers.computeEventAndReminder(date: day, hour: hour, minute: minute, minutesBefore: minutesBefore)
            eventMillis = pair.event
            reminderMillis = pair.notify
            before = minutesBefore
        }
        let task = PlannerTask(
            title: title.trimmingCharacters(in: .whitespaces),
            category: category.rawValue,
            dateEpochDay: epoch,
            reminderTimeMillis: reminderMillis,
            eventTimeMillis: eventMillis,
            reminderMinutesBefore: before
        )
        context.insert(task)
        try? context.save()
        if reminderMillis > 0 { NotificationService.shared.scheduleTask(task) }
        reload()
    }

    func deleteTask(_ task: PlannerTask) {
        NotificationService.shared.cancelTask(task)
        context.delete(task)
        try? context.save()
        reload()
    }

    func addSubItem(task: PlannerTask, title: String) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let order = task.subitems?.count ?? 0
        let sub = TaskSubItem(title: title.trimmingCharacters(in: .whitespaces), sortOrder: order)
        sub.task = task
        context.insert(sub)
        try? context.save()
        reload()
    }

    func toggleSubItem(_ sub: TaskSubItem) {
        sub.isDone.toggle()
        syncParentDone(sub.task)
        try? context.save()
        reload()
    }

    func deleteSubItem(_ sub: TaskSubItem) {
        let task = sub.task
        context.delete(sub)
        try? context.save()
        if let task { syncParentDone(task) }
        reload()
    }

    private func syncParentDone(_ task: PlannerTask?) {
        guard let task else { return }
        let subs = task.subitems ?? []
        guard !subs.isEmpty else { return }
        let allDone = subs.allSatisfy(\.isDone)
        if task.isDone != allDone {
            task.isDone = allDone
            syncReminder(task)
        }
    }

    private func syncReminder(_ task: PlannerTask) {
        if task.isDone { NotificationService.shared.cancelTask(task) }
        else if task.reminderTimeMillis > 0 { NotificationService.shared.scheduleTask(task) }
    }

    func addWeeklyGoal(title: String) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let weekStart = DateHelpers.epochDay(from: DateHelpers.startOfWeek(for: selectedDate))
        context.insert(WeeklyGoal(title: title.trimmingCharacters(in: .whitespaces), weekStartEpochDay: weekStart))
        try? context.save()
        loadWeeklyGoals()
    }

    func toggleWeeklyGoal(_ goal: WeeklyGoal) {
        goal.isDone.toggle()
        try? context.save()
        loadWeeklyGoals()
    }

    func deleteWeeklyGoal(_ goal: WeeklyGoal) {
        context.delete(goal)
        try? context.save()
        loadWeeklyGoals()
    }

    private func fetchTasks(epochDay: Int64) -> [PlannerTask] {
        let descriptor = FetchDescriptor<PlannerTask>(
            predicate: #Predicate { $0.dateEpochDay == epochDay },
            sortBy: [SortDescriptor(\.title)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    private func fetchSubitems(for tasks: [PlannerTask]) -> [TaskSubItem] {
        tasks.flatMap { $0.subitems ?? [] }
    }
}
