import SwiftUI

struct HabitsView: View {
    @Bindable var store: HabitsStore
    let versionLabel: String
    @State private var showAddField = false
    @State private var newHabit = ""
    @State private var habitToDelete: Habit?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(versionLabel.isEmpty ? "Habits" : "Habits • \(versionLabel)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.goldPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(AppTheme.goldPrimary.opacity(0.18))
                            .clipShape(Capsule())
                        Text("Habits")
                            .font(.system(size: 32, weight: .heavy))
                            .foregroundStyle(AppTheme.goldPrimary)
                        Text("Tap a day in the grid to mark completion")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.dashboardMuted)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)

                    DashboardScaffold {
                        monthNav
                        DashboardPanel(title: "Overall progress") {
                            HStack {
                                Spacer()
                                DonutChartView(
                                    slices: [
                                        ChartSliceData(value: Double(store.overallPercent), color: AppTheme.goldPrimary),
                                        ChartSliceData(value: Double(max(0, 100 - store.overallPercent)), color: AppTheme.dashboardBorder),
                                    ],
                                    size: 120,
                                    centerLabel: "\(store.overallPercent)%",
                                    lineWidth: 14
                                )
                                Spacer()
                            }
                        }
                        habitGrid
                        Color.clear.frame(height: 88)
                    }
                    .padding(.horizontal, 8)
                }
            }
            if showAddField {
                HStack {
                    TextField("Habit", text: $newHabit)
                        .textFieldStyle(.roundedBorder)
                    GoldenFab {
                        store.addHabit(title: newHabit)
                        newHabit = ""
                        showAddField = false
                    }
                }
                .padding(20)
            } else {
                GoldenFab { showAddField = true }
                    .padding(20)
            }
        }
        .alert("Delete habit?", isPresented: Binding(
            get: { habitToDelete != nil },
            set: { if !$0 { habitToDelete = nil } }
        )) {
            Button("Delete", role: .destructive) {
                if let h = habitToDelete { store.deleteHabit(h) }
                habitToDelete = nil
            }
            Button("Cancel", role: .cancel) { habitToDelete = nil }
        } message: {
            if let h = habitToDelete {
                Text("\"\(h.title)\" and all history for this month will be removed.")
            }
        }
    }

    private var monthNav: some View {
        HStack {
            Button { store.shiftMonth(-1) } label: {
                Image(systemName: "chevron.left").foregroundStyle(AppTheme.goldPrimary)
            }
            Spacer()
            Text(store.monthTitle()).font(.headline.bold()).foregroundStyle(AppTheme.dashboardText)
            Spacer()
            Button { store.shiftMonth(1) } label: {
                Image(systemName: "chevron.right").foregroundStyle(AppTheme.goldPrimary)
            }
        }
    }

    private var habitGrid: some View {
        DashboardPanel(title: "Habit grid") {
            if store.habitRows.isEmpty {
                Text("Add a habit with the + button").foregroundStyle(AppTheme.dashboardMuted)
            } else if let first = store.habitRows.first {
                let days = Array(first.gridStartDay...first.gridEndDay)
                let today = Calendar.current.component(.day, from: Date())
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 0) {
                        VStack(alignment: .leading, spacing: 0) {
                            Color.clear.frame(height: 26)
                            ForEach(store.habitRows) { row in
                                HStack {
                                    Text(row.habit.title)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(AppTheme.goldPrimary)
                                        .lineLimit(2)
                                        .frame(width: 100, alignment: .leading)
                                    Button { habitToDelete = row.habit } label: {
                                        Image(systemName: "trash").font(.caption).foregroundStyle(AppTheme.dashboardMuted)
                                    }
                                }
                                .frame(height: 36)
                            }
                        }
                        VStack(spacing: 0) {
                            HStack(spacing: 0) {
                                ForEach(days, id: \.self) { day in
                                    Text("\(day)")
                                        .font(.caption2)
                                        .foregroundStyle(store.isCurrentMonth && day == today ? AppTheme.goldPrimary : AppTheme.dashboardMuted)
                                        .fontWeight(day == today ? .bold : .regular)
                                        .frame(width: 22)
                                }
                            }
                            .frame(height: 26)
                            ForEach(store.habitRows) { row in
                                HStack(spacing: 0) {
                                    ForEach(days, id: \.self) { day in
                                        habitCell(row: row, day: day, today: today)
                                    }
                                }
                                .frame(height: 36)
                            }
                        }
                        VStack(spacing: 0) {
                            Text("%").font(.caption2).foregroundStyle(AppTheme.dashboardMuted).frame(height: 26)
                            ForEach(store.habitRows) { row in
                                Text("\(row.percent)%")
                                    .font(.caption2.bold())
                                    .foregroundStyle(AppTheme.goldPrimary)
                                    .frame(width: 36, height: 36)
                            }
                        }
                    }
                }
                HStack(spacing: 12) {
                    legend(AppTheme.accentGreen, "Done")
                    legend(AppTheme.habitEmpty, "Not done")
                }
                .padding(.top, 8)
            }
        }
    }

    private func habitCell(row: HabitRowUi, day: Int, today: Int) -> some View {
        let state = row.dayStates[day] ?? .none
        let color = state == .done ? AppTheme.accentGreen : AppTheme.habitEmpty
        return Button { store.cycleDay(habit: row.habit, dayOfMonth: day) } label: {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 18, height: 18)
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(store.isCurrentMonth && day == today ? AppTheme.goldPrimary : AppTheme.dashboardBorder, lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
        .frame(width: 22, height: 36)
    }

    private func legend(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 10, height: 10)
            Text(label).font(.caption).foregroundStyle(AppTheme.dashboardMuted)
        }
    }
}

extension HabitsStore {
    func monthTitle() -> String {
        DateHelpers.monthTitle(year: currentYear, month: currentMonth)
    }
}
