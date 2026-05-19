import SwiftUI
import SwiftData

@main
struct OrganaizerApp: App {
    var body: some Scene {
        WindowGroup {
            GoldBackground {
                ContentView()
            }
            .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            PlannerTask.self,
            TaskSubItem.self,
            WeeklyGoal.self,
            Habit.self,
            HabitLog.self,
            ReminderItem.self,
            TransactionItem.self,
        ])
    }
}
