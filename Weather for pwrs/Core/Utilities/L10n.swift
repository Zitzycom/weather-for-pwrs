import Foundation

enum L10n {
    private static var usesImperialWind: Bool {
        if #available(iOS 16.0, *) {
            return Locale.current.measurementSystem == .us
        } else {
            let region = Locale.current.regionCode ?? ""
            return ["US", "LR", "MM"].contains(region)
        }
    }

    private static func windString(from kph: Double) -> (value: Int, unit: String) {
        if usesImperialWind {
            let mph = Int((kph * 0.621371).rounded())
            return (mph, NSLocalizedString("wind_unit_mph", comment: ""))
        } else {
            return (Int(kph.rounded()), NSLocalizedString("wind_unit_kph", comment: ""))
        }
    }

    static var appTitle: String { NSLocalizedString("app_title", comment: "") }
    static var hourlyTitle: String { NSLocalizedString("hourly_title", comment: "") }
    static var dailyTitle: String { NSLocalizedString("daily_title", comment: "") }
    static var feelsLikePrefix: String { NSLocalizedString("feels_like", comment: "") }
    static var retry: String { NSLocalizedString("retry", comment: "") }
    static var searchPlaceholder: String { NSLocalizedString("search_placeholder", comment: "") }
    static var errorMessage: String { NSLocalizedString("error_message", comment: "") }
    static var loading: String { NSLocalizedString("loading", comment: "") }
    static var ok: String { NSLocalizedString("ok", comment: "") }
    static var cancel: String { NSLocalizedString("cancel", comment: "") }
    static var addCityExample: String { NSLocalizedString("add_city_example", comment: "") }
    static var emptyTitle: String { NSLocalizedString("empty_title", comment: "") }
    static var emptySubtitle: String { NSLocalizedString("empty_subtitle", comment: "") }
    static var seedCities: [String] {
        NSLocalizedString("seed_cities", comment: "")
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    static func windHumidity(windKph: Double, humidity: Int) -> String {
        let wind = windString(from: windKph)
        return String(
            format: NSLocalizedString("wind_humidity_format", comment: ""),
            wind.value,
            wind.unit,
            humidity
        )
    }

    static func windHumidityShort(windKph: Double, humidity: Int) -> String {
        let wind = windString(from: windKph)
        return String(
            format: NSLocalizedString("wind_humidity_short_format", comment: ""),
            wind.value,
            wind.unit,
            humidity
        )
    }
}
