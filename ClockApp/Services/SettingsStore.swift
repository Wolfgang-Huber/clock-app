import CoreLocation
import Observation
import WidgetKit

enum LocationAccess: Equatable, Sendable {
    case notDetermined
    case allowed
    case denied
}

@MainActor
@Observable
final class SettingsStore {
    private(set) var settings: ClockSettings
    private(set) var isLocating = false
    private(set) var locationAccess: LocationAccess = .notDetermined
    private let persists: Bool
    private let locator = LocationProvider()

    init() {
        var loaded = ClockSettings.load()
        if loaded.shuffle {
            loaded.rollShuffle()
            loaded.save()
            WidgetCenter.shared.reloadAllTimelines()
        }
        settings = loaded
        persists = true
        wireLocator()
    }

    init(preview: ClockSettings) {
        settings = preview
        persists = false
        wireLocator()
    }

    func setPalette(_ id: String) {
        update {
            $0.paletteID = id
            $0.shuffle = false
        }
    }

    func setLume(_ id: String) {
        update {
            $0.lumeID = id
            $0.shuffle = false
        }
    }

    func setStyle(_ id: String) {
        update {
            $0.styleID = id
            $0.shuffle = false
        }
    }

    func setAppearance(_ mode: AppearanceMode) {
        update { $0.appearance = mode }
    }

    func setNightStart(_ minutes: Int) {
        update { $0.nightStartMinutes = minutes }
    }

    func setNightEnd(_ minutes: Int) {
        update { $0.nightEndMinutes = minutes }
    }

    func setMovement(_ movement: SecondMovement) {
        update { $0.movement = movement }
        if movement == .glide {
            TickFeedback.shared.stop()
        }
    }

    func setShowSeconds(_ enabled: Bool) {
        update {
            $0.showSeconds = enabled
            if !enabled {
                $0.tickSound = false
                $0.tickHaptics = false
            }
        }
        if !enabled {
            TickFeedback.shared.stop()
        }
    }

    func setTickSound(_ enabled: Bool) {
        update { $0.tickSound = enabled }
        if !enabled {
            TickFeedback.shared.stop()
        }
    }

    func setTickHaptics(_ enabled: Bool) {
        update { $0.tickHaptics = enabled }
    }

    func setDualEnabled(_ enabled: Bool) {
        update { $0.dualEnabled = enabled }
    }

    func setDualOnlyLandscape(_ enabled: Bool) {
        update { $0.dualOnlyLandscape = enabled }
    }

    func setDualCity(_ id: String) {
        update { $0.dualCityID = id }
    }

    func setShuffle(_ enabled: Bool) {
        update {
            $0.shuffle = enabled
            if enabled {
                $0.rollShuffle()
            }
        }
    }

    func setBurnIn(_ enabled: Bool) {
        update { $0.burnInProtection = enabled }
    }

    func addWorldCity(_ id: String) {
        update {
            guard !$0.worldCityIDs.contains(id), $0.worldCityIDs.count < 8 else { return }
            $0.worldCityIDs.append(id)
        }
    }

    func removeWorldCity(_ id: String) {
        update { $0.worldCityIDs.removeAll { $0 == id } }
    }

    func requestLocation() {
        isLocating = true
        locator.request()
    }

    private func update(_ body: (inout ClockSettings) -> Void) {
        body(&settings)
        guard persists else { return }
        settings.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func wireLocator() {
        locationAccess = LocationAccess(locator.status)
        locator.onStatus = { [weak self] status in
            Task { @MainActor in
                self?.locationAccess = LocationAccess(status)
            }
        }
        locator.onFix = { [weak self] location in
            Task { @MainActor in
                self?.apply(location)
            }
        }
        locator.onFailure = { [weak self] in
            Task { @MainActor in
                self?.isLocating = false
            }
        }
    }

    private func apply(_ location: CLLocation) {
        let latitude = location.coordinate.latitude
        let longitude = location.coordinate.longitude
        update {
            $0.latitude = latitude
            $0.longitude = longitude
        }
        isLocating = false
        CLGeocoder().reverseGeocodeLocation(location) { [weak self] marks, _ in
            let place = marks?.first
            let city = place?.locality ?? place?.administrativeArea
            let label = [city, place?.country].compactMap { $0 }.joined(separator: ", ")
            guard !label.isEmpty else { return }
            Task { @MainActor in
                self?.update { $0.placeName = label }
            }
        }
    }
}

private extension LocationAccess {
    init(_ status: CLAuthorizationStatus) {
        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            self = .allowed
        case .denied, .restricted:
            self = .denied
        default:
            self = .notDetermined
        }
    }
}
