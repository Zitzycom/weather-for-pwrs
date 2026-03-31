import Foundation

struct WeatherSnapshot {
    struct HourlyItem {
        let time: Date
        let temperature: Double
        let description: String
        let iconURL: URL?
        let wind: Double
        let humidity: Int
    }

    struct DailyItem {
        let date: Date
        let minTemp: Double
        let maxTemp: Double
        let description: String
        let iconURL: URL?
        let hours: [HourlyItem]
        let maxWind: Double
        let avgHumidity: Double
    }

    let city: String
    let temperature: Double
    let condition: String
    let feelsLike: Double
    let humidity: Int
    let wind: Double
    let hourly: [HourlyItem]
    let daily: [DailyItem]
    let timeZone: TimeZone
}
