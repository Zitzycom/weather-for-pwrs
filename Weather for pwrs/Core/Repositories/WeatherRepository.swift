import Foundation

final class WeatherRepository {
    private let api: WeatherAPIClient
    private let mapper: WeatherSnapshotMapper

    init(api: WeatherAPIClient, mapper: WeatherSnapshotMapper) {
        self.api = api
        self.mapper = mapper
    }

    func loadWeather(lat: Double, lon: Double) async throws -> WeatherSnapshot {
        async let current = api.fetchCurrent(lat: lat, lon: lon)
        async let forecast = api.fetchForecast(lat: lat, lon: lon, days: 3)

        let (currentResponse, forecastResponse) = try await (current, forecast)
        return mapper.makeSnapshot(current: currentResponse, forecast: forecastResponse)
    }

    func loadWeather(city: String) async throws -> WeatherSnapshot {
        async let current = api.fetchCurrent(city: city)
        async let forecast = api.fetchForecast(city: city, days: 3)

        let (currentResponse, forecastResponse) = try await (current, forecast)
        return mapper.makeSnapshot(current: currentResponse, forecast: forecastResponse)
    }
}
