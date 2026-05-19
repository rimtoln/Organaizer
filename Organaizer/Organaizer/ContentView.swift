import SwiftUI
import SwiftData
import UIKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var dayStore: DayStore?
    @State private var habitsStore: HabitsStore?
    @State private var moneyStore: MoneyStore?
    @State private var remindersStore: RemindersStore?
    @State private var selectedTab = 0

    private let versionLabel = "v2.6"

    var body: some View {
        Group {
            if let dayStore, let habitsStore, let moneyStore, let remindersStore {
                TabView(selection: $selectedTab) {
                    DayView(store: dayStore, versionLabel: versionLabel)
                        .tabItem { Label("Day", systemImage: selectedTab == 0 ? "calendar" : "calendar") }
                        .tag(0)
                    HabitsView(store: habitsStore, versionLabel: versionLabel)
                        .tabItem { Label("Habits", systemImage: "square.grid.2x2") }
                        .tag(1)
                    RemindersView(store: remindersStore, versionLabel: versionLabel)
                        .tabItem { Label("Timer", systemImage: "alarm") }
                        .tag(2)
                    MoneyView(store: moneyStore, versionLabel: versionLabel)
                        .tabItem { Label("Money", systemImage: "dollarsign.circle") }
                        .tag(3)
                }
                .tint(AppTheme.goldPrimary)
                .onAppear { configureTabBar() }
            } else {
                ProgressView("Loading…")
                    .tint(AppTheme.goldPrimary)
                    .foregroundStyle(AppTheme.dashboardText)
            }
        }
        .onAppear(perform: bootstrap)
    }

    private func bootstrap() {
        guard dayStore == nil else { return }
        dayStore = DayStore(context: modelContext)
        habitsStore = HabitsStore(context: modelContext)
        moneyStore = MoneyStore(context: modelContext)
        remindersStore = RemindersStore(context: modelContext)
        NotificationService.shared.requestPermission()
        NotificationService.shared.rescheduleAll(context: modelContext)
        configureTabBar()
    }

    private func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppTheme.darkSurface)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
