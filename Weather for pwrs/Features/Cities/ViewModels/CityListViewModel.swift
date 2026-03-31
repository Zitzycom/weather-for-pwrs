import Foundation
import CoreLocation

@MainActor
final class CityListViewModel {
    struct CityState {
        let id: UUID
        var name: String
        var snapshot: WeatherSnapshot?
        var isLoading: Bool
        var error: Error?
    }

    private let repository: WeatherRepository
    private let locationService: LocationService
    private let storage: CityStorage
    private(set) var cities: [CityState] = [] {
        didSet { onChange?(cities) }
    }
    private(set) var isGeoLoading: Bool = false {
        didSet { onGeoLoading?(isGeoLoading) }
    }

    var onChange: (([CityState]) -> Void)?
    var onGeoLoading: ((Bool) -> Void)?
    var onError: ((String) -> Void)?

    init(repository: WeatherRepository, locationService: LocationService, storage: CityStorage) {
        self.repository = repository
        self.locationService = locationService
        self.storage = storage
    }

    func loadInitial(names: [String]) {
        let stored = storage.load()
        let seeds = stored ?? names
        cities = seeds.map { CityState(id: UUID(), name: $0, snapshot: nil, isLoading: true, error: nil) }
        for city in cities {
            Task { await fetchSync(cityID: city.id, name: city.name) }
        }
    }

    func addCity(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let newID = UUID()
        cities.append(CityState(id: newID, name: trimmed, snapshot: nil, isLoading: true, error: nil))
        Task { await fetchSync(cityID: newID, name: trimmed) }
    }

    func removeCity(at index: Int) {
        guard cities.indices.contains(index) else { return }
        cities.remove(at: index)
        persist()
    }

    func indexOfCity(name: String) -> Int? {
        let target = name.lowercased()
        return cities.firstIndex { $0.name.lowercased() == target }
    }

    func reloadCity(at index: Int) {
        guard cities.indices.contains(index) else { return }
        let city = cities[index]
        cities[index].isLoading = true
        cities[index].error = nil
        Task { await fetchSync(cityID: city.id, name: city.name) }
        onChange?(cities)
    }

    func loadCurrentLocation(onLoaded: ((String) -> Void)? = nil) {
        guard !isGeoLoading else { return }
        isGeoLoading = true

        Task {
            let coordinate = await locationService.requestCoordinate()
            do {
                let snapshot = try await repository.loadWeather(lat: coordinate.latitude, lon: coordinate.longitude)

                if let exact = indexOfCity(name: snapshot.city) {
                    let targetID = cities[exact].id
                    applySnapshot(snapshot, cityID: targetID)
                } else {
                    let newID = UUID()
                    cities.append(CityState(id: newID, name: snapshot.city, snapshot: snapshot, isLoading: false, error: nil))
                }

                persist()
                onLoaded?(snapshot.city)
            } catch {
                onError?(ErrorMapper.message(from: error))
            }
            isGeoLoading = false
        }
    }

    private func fetchSync(cityID: UUID, name: String) async {
        do {
            let snapshot = try await repository.loadWeather(city: name)

            guard let currentIndex = cities.firstIndex(where: { $0.id == cityID }) else { return }

            if let duplicateIndex = cities.firstIndex(where: { $0.name.lowercased() == snapshot.city.lowercased() && $0.id != cityID }) {
                removeCity(at: currentIndex)
                let targetID = cities[duplicateIndex].id
                applySnapshot(snapshot, cityID: targetID)
            } else {
                applySnapshot(snapshot, cityID: cityID)
            }
            persist()
        } catch {
            if case APIClientError.httpStatus(let code) = error, code == 400 || code == 404 {
                if let idx = cities.firstIndex(where: { $0.id == cityID }) {
                    removeCity(at: idx)
                }
            } else {
                update(cityID: cityID) { state in
                    var updated = state
                    updated.snapshot = nil
                    updated.isLoading = false
                    updated.error = error
                    return updated
                }
            }
            onError?(ErrorMapper.message(from: error))
        }
    }

    func refreshAll(completion: @escaping () -> Void) {
        let snapshotCities = cities
        Task {
            await withTaskGroup(of: Void.self) { group in
                for city in snapshotCities {
                    group.addTask { [weak self] in
                        await self?.fetchSync(cityID: city.id, name: city.name)
                    }
                }
            }
            await MainActor.run {
                completion()
            }
        }
    }

    private func applySnapshot(_ snapshot: WeatherSnapshot, cityID: UUID) {
        update(cityID: cityID) { state in
            var updated = state
            updated.snapshot = snapshot
            updated.name = snapshot.city
            updated.isLoading = false
            updated.error = nil
            return updated
        }
        persist()
    }

    private func update(cityID: UUID, transform: (CityState) -> CityState) {
        guard let idx = cities.firstIndex(where: { $0.id == cityID }) else { return }
        cities[idx] = transform(cities[idx])
    }

    private func persist() {
        let names = cities.map { $0.name }
        storage.save(names)
    }
}
