import Foundation
import SwiftData

@Observable
@MainActor
final class MoneyStore {
    var currentYear: Int
    var currentMonth: Int
    var displayCurrency: AppCurrency
    var uahPerUsd = ExchangeRateService.defaultRate
    var transactions: [TransactionItem] = []
    var summary = MonthFinanceSummary()

    private let context: ModelContext
    private let rates = ExchangeRateService()

    init(context: ModelContext) {
        let ym = DateHelpers.yearMonth(from: Date())
        currentYear = ym.year
        currentMonth = ym.month
        displayCurrency = AppPreferences.shared.displayCurrency
        self.context = context
        reload()
        Task { await refreshRate() }
    }

    var isCurrentMonth: Bool {
        let now = DateHelpers.yearMonth(from: Date())
        return now.year == currentYear && now.month == currentMonth
    }

    func monthTitle() -> String {
        DateHelpers.monthTitle(year: currentYear, month: currentMonth)
    }

    func reload() {
        let descriptor = FetchDescriptor<TransactionItem>(
            predicate: #Predicate { $0.year == currentYear && $0.month == currentMonth },
            sortBy: [SortDescriptor(\.dateEpochDay, order: .reverse), SortDescriptor(\.title)]
        )
        transactions = (try? context.fetch(descriptor)) ?? []
        var s = MonthFinanceSummary()
        let incoming = transactions.filter { $0.type == .income }
        let expenses = transactions.filter { $0.type == .payment }
        s.incomingCount = incoming.count
        s.expenseCount = expenses.count
        s.incomingSum = incoming.reduce(0) { $0 + MoneyHelpers.convertAmount($1.amount, from: $1.currency, to: displayCurrency, uahPerUsd: uahPerUsd) }
        s.expenseSum = expenses.reduce(0) { $0 + MoneyHelpers.convertAmount($1.amount, from: $1.currency, to: displayCurrency, uahPerUsd: uahPerUsd) }
        summary = s
    }

    func refreshRate() async {
        uahPerUsd = await rates.getUahPerUsd(forceRefresh: true)
        reload()
    }

    func shiftMonth(_ delta: Int) {
        var m = currentMonth + delta
        var y = currentYear
        while m < 1 { m += 12; y -= 1 }
        while m > 12 { m -= 12; y += 1 }
        currentMonth = m
        currentYear = y
        reload()
    }

    func goToCurrentMonth() {
        let now = DateHelpers.yearMonth(from: Date())
        currentYear = now.year
        currentMonth = now.month
        reload()
    }

    func setCurrency(_ c: AppCurrency) {
        displayCurrency = c
        AppPreferences.shared.displayCurrency = c
        reload()
    }

    func previewConversion(amount: Double, input: AppCurrency) -> String {
        if input == displayCurrency { return "" }
        let converted = MoneyHelpers.convertAmount(amount, from: input, to: displayCurrency, uahPerUsd: uahPerUsd)
        return "≈ \(formatDisplay(converted))"
    }

    func addTransaction(title: String, amount: Double, type: FinanceType, input: AppCurrency) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty, amount > 0 else { return }
        let now = Date()
        let nowYM = DateHelpers.yearMonth(from: now)
        let date: Date
        if nowYM.year == currentYear && nowYM.month == currentMonth {
            date = now
        } else {
            date = Calendar.current.date(from: DateComponents(year: currentYear, month: currentMonth, day: 1))!
        }
        context.insert(TransactionItem(
            title: title.trimmingCharacters(in: .whitespaces),
            amount: amount,
            type: type,
            dateEpochDay: DateHelpers.epochDay(from: date),
            month: currentMonth,
            year: currentYear,
            currency: input
        ))
        try? context.save()
        reload()
    }

    func deleteTransaction(_ item: TransactionItem) {
        context.delete(item)
        try? context.save()
        reload()
    }

    func formatDisplay(_ amount: Double) -> String {
        MoneyHelpers.formatMoney(amount, currency: displayCurrency)
    }
}
