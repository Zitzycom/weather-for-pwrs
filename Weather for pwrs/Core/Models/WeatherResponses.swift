import Foundation

struct CurrentResponse: Decodable {
    let location: Location
    let current: Current
}

struct ForecastResponse: Decodable {
    let location: Location
    let forecast: Forecast
}

struct Location: Decodable {
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
    let tzId: String
    let localtimeEpoch: Int

    enum CodingKeys: String, CodingKey {
        case name, region, country, lat, lon
        case tzId = "tz_id"
        case localtimeEpoch = "localtime_epoch"
    }
}

struct Current: Decodable {
    let lastUpdatedEpoch: Int
    let tempC: Double
    let condition: Condition
    let feelsLikeC: Double
    let windKph: Double
    let humidity: Int

    enum CodingKeys: String, CodingKey {
        case lastUpdatedEpoch = "last_updated_epoch"
        case tempC = "temp_c"
        case condition
        case feelsLikeC = "feelslike_c"
        case windKph = "wind_kph"
        case humidity
    }
}

struct Forecast: Decodable {
    let forecastday: [ForecastDay]
}

struct ForecastDay: Decodable {
    let dateEpoch: Int
    let day: Day
    let hour: [Hour]

    enum CodingKeys: String, CodingKey {
        case dateEpoch = "date_epoch"
        case day, hour
    }
}

struct Day: Decodable {
    let maxtempC: Double
    let mintempC: Double
    let condition: Condition
    let maxwindKph: Double
    let avghumidity: Double

    enum CodingKeys: String, CodingKey {
        case maxtempC = "maxtemp_c"
        case mintempC = "mintemp_c"
        case condition
        case maxwindKph = "maxwind_kph"
        case avghumidity
    }
}

struct Hour: Decodable {
    let timeEpoch: Int
    let tempC: Double
    let condition: Condition
    let windKph: Double
    let humidity: Int

    enum CodingKeys: String, CodingKey {
        case timeEpoch = "time_epoch"
        case tempC = "temp_c"
        case condition
        case windKph = "wind_kph"
        case humidity
    }
}

struct Condition: Decodable {
    let text: String
    let icon: String
}
