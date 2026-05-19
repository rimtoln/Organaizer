import Foundation

final class AppPreferences {
    static let shared = AppPreferences()
    private let defaults = UserDefaults.standard
    private let currencyKey = "currency"
    private let rateKey = "uah_per_usd"
    private let rateTimeKey = "rate_time"
    private let rateTTL: TimeInterval = 6 * 60 * 60

    var displayCurrency: AppCurrency {
        get {
            guard let raw = defaults.string(forKey: currencyKey),
                  let c = AppCurrency(rawValue: raw) else { return .uah }
            return c
        }
        set { defaults.set(newValue.rawValue, forKey: currencyKey) }
    }

    var cachedUahPerUsd: Double? {
        let v = defaults.double(forKey: rateKey)
        return defaults.object(forKey: rateKey) == nil ? nil : v
    }

    func cacheUahPerUsd(_ rate: Double) {
        defaults.set(rate, forKey: rateKey)
        defaults.set(Date().timeIntervalSince1970, forKey: rateTimeKey)
    }

    func isRateStale() -> Bool {
        let t = defaults.double(forKey: rateTimeKey)
        if t == 0 { return true }
        return Date().timeIntervalSince1970 - t > rateTTL
    }
}
