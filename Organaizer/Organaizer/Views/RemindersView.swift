import SwiftUI

struct RemindersView: View {
    @Bindable var store: RemindersStore
    let versionLabel: String
    @State private var showAdd = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(
                        title: "Reminders",
                        subtitle: "Set an event, start time, and how many minutes before you get a push",
                        badge: versionLabel.isEmpty ? "Timer" : "Timer • \(versionLabel)"
                    )
                    DashboardScaffold {
                        DashboardPanel(title: "Scheduled") {
                            if store.reminders.isEmpty {
                                Text("Tap + to add a reminder").foregroundStyle(AppTheme.dashboardMuted)
                            }
                            ForEach(store.reminders, id: \.persistentModelID) { item in
                                reminderRow(item)
                            }
                        }
                        Color.clear.frame(height: 88)
                    }
                    .padding(.horizontal, 8)
                }
            }
            GoldenFab { showAdd = true }
                .padding(20)
        }
        .sheet(isPresented: $showAdd) {
            AddReminderSheet(store: store) { showAdd = false }
        }
    }

    private func reminderRow(_ item: ReminderItem) -> some View {
        let event = Date(timeIntervalSince1970: TimeInterval(item.eventTimeMillis) / 1000)
        let fmt = DateFormatter()
        fmt.dateFormat = "dd.MM HH:mm"
        return HStack {
            VStack(alignment: .leading) {
                Text(item.title).fontWeight(.medium).foregroundStyle(AppTheme.dashboardText)
                Text("Start: \(fmt.string(from: event)) · push \(item.minutesBefore) min before")
                    .font(.caption)
                    .foregroundStyle(AppTheme.dashboardMuted)
            }
            Spacer()
            Button { store.delete(item) } label: {
                Image(systemName: "trash").foregroundStyle(AppTheme.dashboardMuted)
            }
        }
        .padding(.vertical, 8)
    }
}

private struct AddReminderSheet: View {
    @Bindable var store: RemindersStore
    var onDismiss: () -> Void
    @State private var title = ""
    @State private var hour = 12
    @State private var minute = 0
    @State private var minutesBefore = 15
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                TextField("Event", text: $title)
                Stepper("Hour: \(hour)", value: $hour, in: 0...23)
                Stepper("Min: \(minute)", value: $minute, in: 0...59)
                Picker("Push before", selection: $minutesBefore) {
                    Text("At start").tag(0)
                    Text("5 min").tag(5)
                    Text("10 min").tag(10)
                    Text("15 min").tag(15)
                    Text("30 min").tag(30)
                    Text("60 min").tag(60)
                }
            }
            .navigationTitle("New reminder")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss(); onDismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.add(title: title, hour: hour, minute: minute, minutesBefore: minutesBefore)
                        dismiss(); onDismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
