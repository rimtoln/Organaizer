import Foundation

final class ExchangeRateService {
    static let defaultRate = 41.5

    func getUahPerUsd(forceRefresh: Bool = false) async -> Double {
        if !forceRefresh,
           let cached = AppPreferences.shared.cachedUahPerUsd,
           !AppPreferences.shared.isRateStale() {
            return cached
        }
        if let rate = await fetchFromNetwork() {
            AppPreferences.shared.cacheUahPerUsd(rate)
            return rate
        }
        return AppPreferences.shared.cachedUahPerUsd ?? Self.defaultRate
    }

    private func fetchFromNetwork() async -> Double? {
        if let r = await fetch(url: "https://api.exchangerate-api.com/v4/latest/USD") { return r }
        return await fetch(url: "https://open.er-api.com/v6/latest/USD")
    }

    private func fetch(url: String) async -> Double? {
        guard let u = URL(string: url) else { return nil }
        var request = URLRequest(url: u)
        request.timeoutInterval = 8
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let rates = json["rates"] as? [String: Any],
                  let uah = rates["UAH"] as? Double else { return nil }
            return uah
        } catch {
            return nil
        }
    }
}
