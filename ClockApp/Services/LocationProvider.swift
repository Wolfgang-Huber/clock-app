import CoreLocation

final class LocationProvider: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    var onStatus: ((CLAuthorizationStatus) -> Void)?
    var onFix: ((CLLocation) -> Void)?
    var onFailure: (() -> Void)?
    private var wantsFix = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    var status: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    func request() {
        wantsFix = true
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        default:
            wantsFix = false
            onStatus?(manager.authorizationStatus)
            onFailure?()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        onStatus?(status)
        guard wantsFix else { return }
        if status == .authorizedAlways || status == .authorizedWhenInUse {
            manager.requestLocation()
        } else if status == .denied || status == .restricted {
            wantsFix = false
            onFailure?()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        wantsFix = false
        guard let location = locations.last else { return }
        onFix?(location)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        wantsFix = false
        onFailure?()
    }
}
