import Foundation
import SwiftData

enum TaskRollover {
    static func rollIncompleteToToday(context: ModelContext) {
        let today = DateHelpers.epochDay(from: Date())
        let descriptor = FetchDescriptor<PlannerTask>(
            predicate: #Predicate { !$0.isDone && $0.dateEpochDay < today }
        )
        guard let incomplete = try? context.fetch(descriptor) else { return }
        for task in incomplete {
            task.dateEpochDay = today
            if task.reminderTimeMillis > 0 {
                NotificationService.shared.scheduleTask(task)
            }
        }
        try? context.save()
    }
}
