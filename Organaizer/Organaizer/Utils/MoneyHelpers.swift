import Foundation

enum MoneyHelpers {
    static func convertAmount(_ amount: Double, from: AppCurrency, to: AppCurrency, uahPerUsd: Double) -> Double {
        if from == to { return amount }
        switch (from, to) {
        case (.uah, .usd): return uahPerUsd > 0 ? amount / uahPerUsd : amount
        case (.usd, .uah): return amount * uahPerUsd
        default: return amount
        }
    }

    static func formatMoney(_ amount: Double, currency: AppCurrency) -> String {
        let value: String
        if amount.truncatingRemainder(dividingBy: 1) == 0 {
            value = String(Int(amount))
        } else {
            value = String(format: "%.2f", amount)
        }
        return "\(currency.symbol)\(value)"
    }
}
