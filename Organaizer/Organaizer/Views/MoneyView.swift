import SwiftUI

struct MoneyView: View {
    @Bindable var store: MoneyStore
    let versionLabel: String
    @State private var showAdd = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(
                        title: "Finance tracker",
                        subtitle: "₴ → $ converter at live exchange rate",
                        badge: versionLabel.isEmpty ? "Money" : "Money • \(versionLabel)"
                    )
                    DashboardScaffold {
                        monthNav
                        DashboardPanel(title: "Exchange rate") {
                            HStack {
                                Text(String(format: "1 USD = %.2f ₴", store.uahPerUsd))
                                    .fontWeight(.bold)
                                    .foregroundStyle(AppTheme.goldPrimary)
                                Spacer()
                                Button { Task { await store.refreshRate() } } label: {
                                    Image(systemName: "arrow.clockwise").foregroundStyle(AppTheme.goldPrimary)
                                }
                            }
                        }
                        Text("Display in").font(.subheadline).foregroundStyle(AppTheme.dashboardMuted)
                        HStack {
                            ForEach(AppCurrency.allCases, id: \.self) { c in
                                Button {
                                    store.setCurrency(c)
                                } label: {
                                    Text(c.label)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(store.displayCurrency == c ? AppTheme.goldPrimary.opacity(0.25) : AppTheme.dashboardCell)
                                        .foregroundStyle(store.displayCurrency == c ? AppTheme.goldPrimary : AppTheme.dashboardMuted)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        HStack(spacing: 8) {
                            metric("Income", "\(store.summary.incomingCount) items", AppTheme.accentGreen)
                            metric("Expenses", "\(store.summary.expenseCount) items", AppTheme.accentPink)
                        }
                        HStack(spacing: 8) {
                            metric("Income total", store.formatDisplay(store.summary.incomingSum), AppTheme.accentGreen)
                            metric("Expense total", store.formatDisplay(store.summary.expenseSum), AppTheme.accentPink)
                            metric("Balance", store.formatDisplay(store.summary.balance), AppTheme.goldPrimary)
                        }
                        DashboardPanel(title: "This month") {
                            HStack {
                                Spacer()
                                PieChartView(slices: pieSlices, size: 100)
                                Spacer()
                            }
                        }
                        DashboardPanel(title: "Transactions") {
                            if store.transactions.isEmpty {
                                Text("No transactions").foregroundStyle(AppTheme.dashboardMuted)
                            }
                            ForEach(store.transactions, id: \.persistentModelID) { tx in
                                transactionRow(tx)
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
            AddTransactionSheet(store: store) { showAdd = false }
        }
    }

    private var pieSlices: [ChartSliceData] {
        var s: [ChartSliceData] = []
        if store.summary.incomingSum > 0 {
            s.append(ChartSliceData(value: store.summary.incomingSum, color: AppTheme.accentGreen))
        }
        if store.summary.expenseSum > 0 {
            s.append(ChartSliceData(value: store.summary.expenseSum, color: AppTheme.accentPink))
        }
        return s
    }

    private var monthNav: some View {
        HStack {
            Button { store.shiftMonth(-1) } label: {
                Image(systemName: "chevron.left").foregroundStyle(AppTheme.goldPrimary)
            }
            VStack {
                Text(store.monthTitle()).fontWeight(.bold).foregroundStyle(AppTheme.dashboardText)
                if !store.isCurrentMonth {
                    Button("Current month") { store.goToCurrentMonth() }
                        .font(.caption)
                        .foregroundStyle(AppTheme.goldPrimary)
                }
            }
            Button { store.shiftMonth(1) } label: {
                Image(systemName: "chevron.right").foregroundStyle(AppTheme.goldPrimary)
            }
        }
    }

    private func metric(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(AppTheme.dashboardMuted)
            Text(value).font(.subheadline.bold()).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(AppTheme.dashboardBg)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func transactionRow(_ tx: TransactionItem) -> some View {
        let isIncome = tx.type == .income
        let display = MoneyHelpers.convertAmount(tx.amount, from: tx.currency, to: store.displayCurrency, uahPerUsd: store.uahPerUsd)
        return HStack {
            VStack(alignment: .leading) {
                Text(tx.title).foregroundStyle(AppTheme.dashboardText)
                Text(isIncome ? "Income" : "Expense")
                    .font(.caption)
                    .foregroundStyle(isIncome ? AppTheme.accentGreen : AppTheme.accentPink)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text((isIncome ? "+" : "−") + store.formatDisplay(display))
                    .fontWeight(.bold)
                    .foregroundStyle(isIncome ? AppTheme.accentGreen : AppTheme.accentPink)
                if tx.currency != store.displayCurrency {
                    Text(MoneyHelpers.formatMoney(tx.amount, currency: tx.currency))
                        .font(.caption)
                        .foregroundStyle(AppTheme.dashboardMuted)
                }
            }
            Button { store.deleteTransaction(tx) } label: {
                Image(systemName: "trash").foregroundStyle(AppTheme.dashboardMuted)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct AddTransactionSheet: View {
    @Bindable var store: MoneyStore
    var onDismiss: () -> Void
    @State private var title = ""
    @State private var amount = ""
    @State private var type: FinanceType = .income
    @State private var inputCurrency: AppCurrency = .uah
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Text("Enter amount in UAH or USD").font(.caption)
                TextField("Description", text: $title)
                Picker("Currency", selection: $inputCurrency) {
                    ForEach(AppCurrency.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                TextField("Amount (\(inputCurrency.symbol))", text: $amount)
                    .keyboardType(.decimalPad)
                if let val = Double(amount), val > 0 {
                    let hint = store.previewConversion(amount: val, input: inputCurrency)
                    if !hint.isEmpty { Text(hint).foregroundStyle(AppTheme.goldPrimary) }
                }
                Picker("Type", selection: $type) {
                    Text("Income").tag(FinanceType.income)
                    Text("Expense").tag(FinanceType.payment)
                }
            }
            .navigationTitle("New transaction")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss(); onDismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let val = Double(amount) {
                            store.addTransaction(title: title, amount: val, type: type, input: inputCurrency)
                        }
                        dismiss(); onDismiss()
                    }
                }
            }
        }
    }
}
