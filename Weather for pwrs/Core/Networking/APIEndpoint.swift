import Foundation

enum APIEndpoint {
    case current(lat: Double, lon: Double)
    case forecast(lat: Double, lon: Double, days: Int)
    case currentQuery(city: String)
    case forecastQuery(city: String, days: Int)

    var path: String {
        switch self {
        case .current:
            return "current.json"
        case .forecast:
            return "forecast.json"
        case .currentQuery:
            return "current.json"
        case .forecastQuery:
            return "forecast.json"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case let .current(lat, lon):
            return [
                URLQueryItem(name: "q", value: "\(lat),\(lon)")
            ]
        case let .forecast(lat, lon, days):
            return [
                URLQueryItem(name: "q", value: "\(lat),\(lon)"),
                URLQueryItem(name: "days", value: String(days))
            ]
        case let .currentQuery(city):
            return [
                URLQueryItem(name: "q", value: city)
            ]
        case let .forecastQuery(city, days):
            return [
                URLQueryItem(name: "q", value: city),
                URLQueryItem(name: "days", value: String(days))
            ]
        }
    }
}
