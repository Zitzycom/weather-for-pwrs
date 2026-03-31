import Foundation

final class CityStorage {
    private let defaults: UserDefaults
    private let key = "saved_cities"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [String]? {
        guard defaults.object(forKey: key) != nil else { return nil }
        return defaults.stringArray(forKey: key) ?? []
    }

    func save(_ cities: [String]) {
        defaults.set(cities, forKey: key)
    }
}
