import Foundation
import SwiftData

@Observable
@MainActor
final class RemindersStore {
    var reminders: [ReminderItem] = []
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        reload()
    }

    func reload() {
        let descriptor = FetchDescriptor<ReminderItem>(sortBy: [SortDescriptor(\.eventTimeMillis)])
        reminders = (try? context.fetch(descriptor)) ?? []
    }

    func add(title: String, hour: Int, minute: Int, minutesBefore: Int) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let pair = ReminderHelpers.computeEventAndReminder(date: Date(), hour: hour, minute: minute, minutesBefore: minutesBefore)
        let item = ReminderItem(
            title: title.trimmingCharacters(in: .whitespaces),
            eventTimeMillis: pair.event,
            minutesBefore: minutesBefore
        )
        context.insert(item)
        try? context.save()
        NotificationService.shared.scheduleReminder(item)
        reload()
    }

    func delete(_ item: ReminderItem) {
        NotificationService.shared.cancelReminder(item)
        context.delete(item)
        try? context.save()
        reload()
    }
}
