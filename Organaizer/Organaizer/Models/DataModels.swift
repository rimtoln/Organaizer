import Foundation
import SwiftData

@Model
final class PlannerTask {
    var title: String
    var category: String
    var dateEpochDay: Int64
    var isDone: Bool
    var reminderTimeMillis: Int64
    var eventTimeMillis: Int64
    var reminderMinutesBefore: Int
    @Relationship(deleteRule: .cascade, inverse: \TaskSubItem.task)
    var subitems: [TaskSubItem]?

    init(
        title: String,
        category: String = TaskCategory.general.rawValue,
        dateEpochDay: Int64,
        isDone: Bool = false,
        reminderTimeMillis: Int64 = 0,
        eventTimeMillis: Int64 = 0,
        reminderMinutesBefore: Int = 0
    ) {
        self.title = title
        self.category = category
        self.dateEpochDay = dateEpochDay
        self.isDone = isDone
        self.reminderTimeMillis = reminderTimeMillis
        self.eventTimeMillis = eventTimeMillis
        self.reminderMinutesBefore = reminderMinutesBefore
    }
}

@Model
final class TaskSubItem {
    var task: PlannerTask?
    var title: String
    var isDone: Bool
    var sortOrder: Int

    init(title: String, sortOrder: Int = 0, isDone: Bool = false) {
        self.title = title
        self.sortOrder = sortOrder
        self.isDone = isDone
    }
}

@Model
final class WeeklyGoal {
    var title: String
    var weekStartEpochDay: Int64
    var isDone: Bool

    init(title: String, weekStartEpochDay: Int64, isDone: Bool = false) {
        self.title = title
        self.weekStartEpochDay = weekStartEpochDay
        self.isDone = isDone
    }
}

@Model
final class Habit {
    var title: String

    init(title: String) {
        self.title = title
    }
}

@Model
final class HabitLog {
    var habit: Habit?
    var dateEpochDay: Int64
    var completed: Bool
    var skipped: Bool

    init(dateEpochDay: Int64, completed: Bool = true, skipped: Bool = false) {
        self.dateEpochDay = dateEpochDay
        self.completed = completed
        self.skipped = skipped
    }
}

@Model
final class ReminderItem {
    var title: String
    var eventTimeMillis: Int64
    var minutesBefore: Int

    init(title: String, eventTimeMillis: Int64, minutesBefore: Int = 15) {
        self.title = title
        self.eventTimeMillis = eventTimeMillis
        self.minutesBefore = minutesBefore
    }
}

@Model
final class TransactionItem {
    var title: String
    var amount: Double
    var typeRaw: String
    var dateEpochDay: Int64
    var month: Int
    var year: Int
    var currencyRaw: String

    var type: FinanceType {
        get { FinanceType(rawValue: typeRaw) ?? .payment }
        set { typeRaw = newValue.rawValue }
    }

    var currency: AppCurrency {
        get { AppCurrency(rawValue: currencyRaw) ?? .uah }
        set { currencyRaw = newValue.rawValue }
    }

    init(
        title: String,
        amount: Double,
        type: FinanceType,
        dateEpochDay: Int64,
        month: Int,
        year: Int,
        currency: AppCurrency
    ) {
        self.title = title
        self.amount = amount
        self.typeRaw = type.rawValue
        self.dateEpochDay = dateEpochDay
        self.month = month
        self.year = year
        self.currencyRaw = currency.rawValue
    }
}

struct TaskUi: Identifiable {
    let task: PlannerTask
    let subitems: [TaskSubItem]

    var id: PersistentIdentifier { task.persistentModelID }

    var isEffectivelyDone: Bool {
        if subitems.isEmpty { return task.isDone }
        return subitems.allSatisfy(\.isDone)
    }
}

struct DayColumnUi: Identifiable {
    let date: Date
    let tasks: [PlannerTask]
    let subitems: [TaskSubItem]
    let completionPercent: Int

    var id: Int64 { DateHelpers.epochDay(from: date) }
}

struct HabitRowUi: Identifiable {
    let habit: Habit
    let gridStartDay: Int
    let gridEndDay: Int
    let trackingDays: Int
    let dayStates: [Int: HabitCellState]
    let percent: Int

    var id: PersistentIdentifier { habit.persistentModelID }
}

struct MonthFinanceSummary {
    var incomingCount = 0
    var expenseCount = 0
    var incomingSum = 0.0
    var expenseSum = 0.0
    var balance: Double { incomingSum - expenseSum }
}
