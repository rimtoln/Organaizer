import Foundation

enum TaskCategory: String, CaseIterable, Codable {
    case important = "Important"
    case main = "Main"
    case general = "General"

    static func fromLabel(_ label: String) -> TaskCategory {
        switch label {
        case "Important", "Важное": return .important
        case "Main", "Главное": return .main
        case "General", "Общие": return .general
        default: return .general
        }
    }
}

enum FinanceType: String, Codable {
    case income = "INCOME"
    case payment = "PAYMENT"
}

enum AppCurrency: String, CaseIterable, Codable {
    case usd = "USD"
    case uah = "UAH"

    var symbol: String {
        switch self {
        case .usd: return "$"
        case .uah: return "₴"
        }
    }

    var label: String {
        switch self {
        case .usd: return "US Dollar"
        case .uah: return "Hryvnia"
        }
    }
}

enum ReminderMode: String, CaseIterable {
    case none, atTime, beforeEvent
}

enum HabitCellState {
    case none, done
}
