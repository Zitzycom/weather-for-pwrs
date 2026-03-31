import Foundation

enum APIClientError: Error {
    case missingAPIKey
    case invalidURL
    case httpStatus(Int)
    case decoding
    case underlying(Error)
}

final class WeatherAPIClient {
    private let session: URLSession
    private let baseURL = URL(string: "https://api.weatherapi.com/v1/")!
    private let apiKey: String
    private let languageCode: String?

    init(session: URLSession = .shared, apiKey: String = AppConfig.apiKey, languageCode: String? = AppConfig.languageCode) {
        self.session = session
        self.languageCode = languageCode
        self.apiKey = apiKey
    }

    func fetchCurrent(lat: Double, lon: Double) async throws -> CurrentResponse {
        try await request(.current(lat: lat, lon: lon))
    }

    func fetchForecast(lat: Double, lon: Double, days: Int) async throws -> ForecastResponse {
        try await request(.forecast(lat: lat, lon: lon, days: days))
    }

    func fetchCurrent(city: String) async throws -> CurrentResponse {
        try await request(.currentQuery(city: city))
    }

    func fetchForecast(city: String, days: Int) async throws -> ForecastResponse {
        try await request(.forecastQuery(city: city, days: days))
    }

    private func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        guard !apiKey.isEmpty else { throw APIClientError.missingAPIKey }

        var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: false)
        var items = endpoint.queryItems
        items.append(URLQueryItem(name: "key", value: apiKey))
        if let lang = languageCode {
            items.append(URLQueryItem(name: "lang", value: lang))
        }
        components?.queryItems = items

        guard let url = components?.url else {
            throw APIClientError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                NetworkLogger.log("No HTTPURLResponse for \(url)")
                throw APIClientError.invalidURL
            }

            guard (200..<300).contains(httpResponse.statusCode) else {
                NetworkLogger.log("Status \(httpResponse.statusCode) for \(url)")
                throw APIClientError.httpStatus(httpResponse.statusCode)
            }

            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .secondsSince1970
                return try decoder.decode(T.self, from: data)
            } catch {
                NetworkLogger.log("Decoding error for \(url): \(error.localizedDescription)")
                throw APIClientError.decoding
            }
        } catch {
            if let apiError = error as? APIClientError {
                NetworkLogger.log("API error for \(url): \(apiError)")
                throw apiError
            } else {
                NetworkLogger.log("Network error for \(url): \(error.localizedDescription)")
                throw APIClientError.underlying(error)
            }
        }
    }
}
