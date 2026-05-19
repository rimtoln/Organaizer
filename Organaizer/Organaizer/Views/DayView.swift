import SwiftUI

struct DayView: View {
    @Bindable var store: DayStore
    let versionLabel: String
    @State private var showAddTask = false
    @State private var showAddWeekly = false
    @State private var subItemTask: PlannerTask?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(
                        title: "Smart task planner",
                        subtitle: "Incomplete categories roll over to the next day",
                        badge: versionLabel.isEmpty ? "Day" : "Day • \(versionLabel)"
                    )
                    DashboardScaffold {
                        weekNav
                        weekCards
                        DashboardPanel(title: "Week progress") {
                            VerticalBarChartView(
                                values: store.weekColumns.map { Double($0.completionPercent) / 100 },
                                labels: store.weekColumns.map { DateHelpers.dayLabelShort($0.date) }
                            )
                        }
                        weeklyPanel
                        ForEach(TaskCategory.allCases, id: \.self) { cat in
                            categoryPanel(cat)
                        }
                        HStack {
                            statChip("Done", "\(store.tasksForDay.filter(\.isEffectivelyDone).count)")
                            statChip("Left", "\(store.tasksForDay.filter { !$0.isEffectivelyDone }.count)")
                        }
                        .frame(maxWidth: .infinity)
                        Color.clear.frame(height: 88)
                    }
                    .padding(.horizontal, 8)
                }
            }
            GoldenFab { showAddTask = true }
                .padding(20)
        }
        .sheet(isPresented: $showAddTask) { AddTaskSheet(store: store) { showAddTask = false } }
        .sheet(isPresented: $showAddWeekly) { AddWeeklySheet(store: store) { showAddWeekly = false } }
        .sheet(isPresented: Binding(get: { subItemTask != nil }, set: { if !$0 { subItemTask = nil } })) {
            if let task = subItemTask {
                AddSubItemSheet(task: task, store: store) { subItemTask = nil }
            }
        }
    }

    private var weekNav: some View {
        HStack {
            Button { store.shiftWeek(-1) } label: {
                Image(systemName: "chevron.left").foregroundStyle(AppTheme.dashboardText)
            }
            Spacer()
            Text("\(Calendar.current.component(.day, from: store.selectedDate)) \(DateHelpers.monthLabel(store.selectedDate)) \(Calendar.current.component(.year, from: store.selectedDate))")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.dashboardText)
            Spacer()
            Button { store.shiftWeek(1) } label: {
                Image(systemName: "chevron.right").foregroundStyle(AppTheme.dashboardText)
            }
        }
    }

    private var weekCards: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(store.weekColumns) { col in
                    dayCard(col)
                }
            }
        }
    }

    private func dayCard(_ col: DayColumnUi) -> some View {
        let selected = Calendar.current.isDate(col.date, inSameDayAs: store.selectedDate)
        return Button { store.selectDate(col.date) } label: {
            VStack(spacing: 6) {
                Text(DateHelpers.dayLabelShort(col.date)).font(.caption).foregroundStyle(AppTheme.dashboardMuted)
                Text("\(Calendar.current.component(.day, from: col.date))").font(.headline.bold()).foregroundStyle(AppTheme.dashboardText)
                DonutChartView(
                    slices: [
                        ChartSliceData(value: Double(col.completionPercent), color: AppTheme.accentGreen),
                        ChartSliceData(value: Double(max(0, 100 - col.completionPercent)), color: AppTheme.donutTrack),
                    ],
                    size: 56,
                    centerLabel: "\(col.completionPercent)%"
                )
                Text("✓ \(col.tasks.filter(\.isDone).count)").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
            }
            .padding(8)
            .frame(width: 120)
            .background(AppTheme.dashboardCell)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? AppTheme.goldPrimary : AppTheme.dashboardBorder, lineWidth: selected ? 2 : 1))
        }
        .buttonStyle(.plain)
    }

    private var weeklyPanel: some View {
        DashboardPanel(title: "Weekly priorities") {
            if store.weeklyGoals.isEmpty {
                Text("Add goals for this week").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
            }
            ForEach(store.weeklyGoals, id: \.persistentModelID) { goal in
                HStack {
                    Button { store.toggleWeeklyGoal(goal) } label: {
                        Image(systemName: goal.isDone ? "checkmark.square.fill" : "square")
                            .foregroundStyle(AppTheme.accentGreen)
                    }
                    Text(goal.title)
                        .strikethrough(goal.isDone)
                        .foregroundStyle(AppTheme.dashboardText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button { store.deleteWeeklyGoal(goal) } label: {
                        Image(systemName: "trash").foregroundStyle(AppTheme.dashboardMuted)
                    }
                }
            }
            Button("+ Add") { showAddWeekly = true }
                .foregroundStyle(AppTheme.goldPrimary)
        }
    }

    private func categoryPanel(_ cat: TaskCategory) -> some View {
        let items = store.tasksForDay.filter { TaskCategory.fromLabel($0.task.category) == cat }
        return DashboardPanel(title: cat.rawValue) {
            if items.isEmpty {
                Text("No tasks").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
            }
            ForEach(items) { ui in
                taskRow(ui)
            }
        }
    }

    private func taskRow(_ ui: TaskUi) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top) {
                Button { store.toggleTask(ui) } label: {
                    Image(systemName: ui.isEffectivelyDone ? "checkmark.square.fill" : "square")
                        .foregroundStyle(AppTheme.accentGreen)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(ui.task.title)
                        .fontWeight(.semibold)
                        .strikethrough(ui.isEffectivelyDone)
                        .foregroundStyle(AppTheme.dashboardText)
                    HStack(spacing: 4) {
                        Text(TaskCategory.fromLabel(ui.task.category).rawValue)
                            .font(.caption)
                            .foregroundStyle(AppTheme.dashboardMuted)
                        if ui.task.reminderTimeMillis > 0 && !ui.isEffectivelyDone {
                            Image(systemName: "bell.fill")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.goldPrimary)
                            Text(reminderTimeString(ui.task.reminderTimeMillis))
                                .font(.caption2)
                                .foregroundStyle(AppTheme.goldPrimary)
                        }
                    }
                }
                Spacer()
                Button { subItemTask = ui.task } label: {
                    Image(systemName: "plus.circle").foregroundStyle(AppTheme.goldPrimary)
                }
                Button { store.deleteTask(ui.task) } label: {
                    Image(systemName: "trash").foregroundStyle(AppTheme.dashboardMuted)
                }
            }
            ForEach(ui.subitems, id: \.persistentModelID) { sub in
                HStack {
                    Button { store.toggleSubItem(sub) } label: {
                        Image(systemName: sub.isDone ? "checkmark.square.fill" : "square")
                            .foregroundStyle(AppTheme.accentGreen)
                    }
                    Text(sub.title)
                        .font(.caption)
                        .strikethrough(sub.isDone)
                        .foregroundStyle(AppTheme.dashboardText)
                    Spacer()
                    Button { store.deleteSubItem(sub) } label: {
                        Image(systemName: "trash").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
                    }
                }
                .padding(.leading, 28)
            }
        }
        .padding(.vertical, 4)
    }

    private func reminderTimeString(_ millis: Int64) -> String {
        let d = Date(timeIntervalSince1970: TimeInterval(millis) / 1000)
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: d)
    }

    private func statChip(_ label: String, _ value: String) -> some View {
        VStack {
            Text(value).font(.title2.bold()).foregroundStyle(AppTheme.dashboardText)
            Text(label).font(.caption).foregroundStyle(AppTheme.dashboardMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct AddTaskSheet: View {
    @Bindable var store: DayStore
    var onDismiss: () -> Void
    @State private var title = ""
    @State private var category: TaskCategory = .general
    @State private var mode: ReminderMode = .none
    @State private var hour = 9
    @State private var minute = 0
    @State private var minutesBefore = 15
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                TextField("Task", text: $title)
                Text("Category").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
                filterChips(labels: TaskCategory.allCases.map(\.rawValue), selected: category.rawValue) { label in
                    if let c = TaskCategory.allCases.first(where: { $0.rawValue == label }) { category = c }
                }
                Text("Reminder").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
                filterChips(labels: ["None", "At time", "Before start"], selected: reminderModeLabel) { label in
                    switch label {
                    case "At time": mode = .atTime
                    case "Before start": mode = .beforeEvent
                    default: mode = .none
                    }
                }
                if mode != .none {
                    Stepper("Hour: \(hour)", value: $hour, in: 0...23)
                    Stepper("Min: \(minute)", value: $minute, in: 0...59)
                }
                if mode == .beforeEvent {
                    Text("Notify minutes before event").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
                    filterChips(labels: ["0", "5", "10", "15", "30", "60"], selected: "\(minutesBefore)") { label in
                        minutesBefore = Int(label) ?? 15
                    }
                }
            }
            .navigationTitle("New task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss(); onDismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.addTask(title: title, category: category, mode: mode, hour: hour, minute: minute, minutesBefore: minutesBefore)
                        dismiss(); onDismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private var reminderModeLabel: String {
        switch mode {
        case .atTime: return "At time"
        case .beforeEvent: return "Before start"
        default: return "None"
        }
    }

    @ViewBuilder
    private func filterChips(labels: [String], selected: String, onSelect: @escaping (String) -> Void) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(labels, id: \.self) { label in
                    Button { onSelect(label) } label: {
                        Text(label)
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(label == selected ? AppTheme.goldPrimary.opacity(0.25) : AppTheme.dashboardCell)
                            .foregroundStyle(label == selected ? AppTheme.goldPrimary : AppTheme.dashboardMuted)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(label == selected ? AppTheme.goldPrimary : AppTheme.dashboardBorder, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct AddWeeklySheet: View {
    @Bindable var store: DayStore
    var onDismiss: () -> Void
    @State private var title = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form { TextField("Goal", text: $title) }
                .navigationTitle("Weekly priority")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss(); onDismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") { store.addWeeklyGoal(title: title); dismiss(); onDismiss() }
                            .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
        }
    }
}

private struct AddSubItemSheet: View {
    let task: PlannerTask
    @Bindable var store: DayStore
    var onDismiss: () -> Void
    @State private var title = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Text("For task: \(task.title)").font(.caption).foregroundStyle(.secondary)
                TextField("Subtask", text: $title)
            }
            .navigationTitle("Subtask")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss(); onDismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { store.addSubItem(task: task, title: title); dismiss(); onDismiss() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
