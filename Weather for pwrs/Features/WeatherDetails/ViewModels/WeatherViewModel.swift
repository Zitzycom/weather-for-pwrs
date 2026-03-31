import Foundation
import CoreLocation

@MainActor
final class WeatherViewModel {
    enum State {
        case idle
        case loading
        case loaded(WeatherSnapshot)
        case failed(String)
    }

    private let locationService: LocationService
    private let repository: WeatherRepository
    private var lastRequest: LastRequest?
    private var currentTask: Task<Void, Never>?

    private(set) var state: State = .idle {
        didSet { onStateChange?(state) }
    }

    var onStateChange: ((State) -> Void)?

    enum LastRequest {
        case currentLocation
        case city(String)
    }

    init(locationService: LocationService, repository: WeatherRepository, initialSnapshot: WeatherSnapshot? = nil, initialRequest: LastRequest? = nil) {
        self.locationService = locationService
        self.repository = repository
        self.lastRequest = initialRequest
        if let snapshot = initialSnapshot {
            self.state = .loaded(snapshot)
        }
    }

    func load() {
        lastRequest = .currentLocation
        state = .loading
        currentTask?.cancel()
        currentTask = Task { [weak self] in
            guard let self else { return }
            let coordinate = await locationService.requestCoordinate()
            do {
                let weather = try await repository.loadWeather(lat: coordinate.latitude, lon: coordinate.longitude)
                guard !Task.isCancelled else { return }
                state = .loaded(weather)
            } catch {
                guard !Task.isCancelled else { return }
                state = .failed(ErrorMapper.message(from: error))
            }
        }
    }

    func search(city: String) {
        let trimmed = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        lastRequest = .city(trimmed)
        state = .loading
        currentTask?.cancel()
        currentTask = Task { [weak self] in
            guard let self else { return }
            do {
                let weather = try await repository.loadWeather(city: trimmed)
                guard !Task.isCancelled else { return }
                state = .loaded(weather)
            } catch {
                guard !Task.isCancelled else { return }
                state = .failed(ErrorMapper.message(from: error))
            }
        }
    }

    func retry() {
        guard let last = lastRequest else { return }
        switch last {
        case .currentLocation:
            load()
        case .city(let name):
            search(city: name)
        }
    }
}
