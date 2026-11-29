import Foundation

/// Shared defaults for the app and the widget extension.
/// Keep `identifier` identical to the App Group in `project.yml`.
enum AppGroup {
    static let identifier = "group.com.clockapp.shared"
    static let settingsKey = "clock.settings.v1"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}
