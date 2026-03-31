import Foundation

final class DependencyContainer {
    private lazy var apiClient = WeatherAPIClient()
    private lazy var mapper = WeatherSnapshotMapper()
    private lazy var locationService = LocationService()
    private lazy var repository = WeatherRepository(api: apiClient, mapper: mapper)
    private lazy var imageLoader = ImageLoader()
    private lazy var cityStorage = CityStorage()

    func weatherViewModel(initialSnapshot: WeatherSnapshot? = nil, initialRequest: WeatherViewModel.LastRequest? = nil) -> WeatherViewModel {
        WeatherViewModel(locationService: locationService, repository: repository, initialSnapshot: initialSnapshot, initialRequest: initialRequest)
    }

    func imageLoaderService() -> ImageLoader {
        imageLoader
    }

    func cityListViewModel() -> CityListViewModel {
        CityListViewModel(repository: repository, locationService: locationService, storage: cityStorage)
    }
}
