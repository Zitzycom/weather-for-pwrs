import CoreLocation

final class LocationService: NSObject {
    private let manager = CLLocationManager()
    private let fallbackCoordinate = CLLocationCoordinate2D(latitude: 55.7558, longitude: 37.6176)

    private var continuation: CheckedContinuation<CLLocationCoordinate2D, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestCoordinate() async -> CLLocationCoordinate2D {
        if let coord = manager.location?.coordinate {
            return coord
        }

        switch manager.authorizationStatus {
        case .denied:
            return fallbackCoordinate
        case .restricted:
            return fallbackCoordinate
        case .authorizedAlways, .authorizedWhenInUse:
            break
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        @unknown default:
            break
        }

        manager.startUpdatingLocation()

        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
                guard let self, let cont = self.continuation else { return }
                self.continuation = nil
                cont.resume(returning: self.fallbackCoordinate)
                self.manager.stopUpdatingLocation()
            }
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .denied, .restricted:
            continuation?.resume(returning: fallbackCoordinate)
            continuation = nil
            manager.stopUpdatingLocation()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.startUpdatingLocation()
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        continuation?.resume(returning: location.coordinate)
        continuation = nil
        manager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        continuation?.resume(returning: fallbackCoordinate)
        continuation = nil
        manager.stopUpdatingLocation()
    }
}
