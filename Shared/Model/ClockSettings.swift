import CoreGraphics
import Foundation

struct ClockSettings: Codable, Equatable, Sendable {
    var paletteID: String
    var lumeID: String
    var styleID: String
    var appearance: AppearanceMode
    var nightStartMinutes: Int
    var nightEndMinutes: Int
    var movement: SecondMovement
    var tickSound: Bool
    var tickHaptics: Bool
    var showSeconds: Bool
    var dualEnabled: Bool
    var dualCityID: String
    var dualOnlyLandscape: Bool
    var shuffle: Bool
    var burnInProtection: Bool
    var worldCityIDs: [String]
    var latitude: Double?
    var longitude: Double?
    var placeName: String?
    var shuffledPaletteID: String?
    var shuffledLumeID: String?
    var shuffledStyleID: String?

    static let preset = ClockSettings(
        paletteID: "white",
        lumeID: "c3",
        styleID: ClarkDial.id,
        appearance: .system,
        nightStartMinutes: 22 * 60,
        nightEndMinutes: 6 * 60 + 30,
        movement: .mechanical,
        tickSound: false,
        tickHaptics: false,
        showSeconds: false,
        dualEnabled: false,
        dualCityID: "london",
        dualOnlyLandscape: false,
        shuffle: false,
        burnInProtection: true,
        worldCityIDs: ["new-york", "london", "dubai", "tokyo", "sydney", "los-angeles"],
        latitude: nil,
        longitude: nil,
        placeName: nil,
        shuffledPaletteID: nil,
        shuffledLumeID: nil,
        shuffledStyleID: nil
    )

    var activePaletteID: String {
        shuffle ? (shuffledPaletteID ?? paletteID) : paletteID
    }

    var activeLumeID: String {
        shuffle ? (shuffledLumeID ?? lumeID) : lumeID
    }

    var activeStyleID: String {
        shuffle ? (shuffledStyleID ?? styleID) : styleID
    }

    var activePalette: DialPalette { DialPalette.resolve(activePaletteID) }
    var activeLume: LumeColor { LumeColor.resolve(activeLumeID) }

    mutating func rollShuffle() {
        shuffledPaletteID = DialPalette.all.randomElement()?.id ?? paletteID
        shuffledLumeID = LumeColor.all.randomElement()?.id ?? lumeID
        shuffledStyleID = DialStyleRegistry.editions.randomElement()?.id ?? styleID
    }

    func showsDual(width: CGFloat, height: CGFloat) -> Bool {
        guard dualEnabled else { return false }
        if dualOnlyLandscape {
            return width > height + 12
        }
        return true
    }

    static func load(from defaults: UserDefaults = AppGroup.defaults) -> ClockSettings {
        guard let data = defaults.data(forKey: AppGroup.settingsKey),
              var decoded = try? JSONDecoder().decode(ClockSettings.self, from: data) else {
            return .preset
        }
        decoded.sanitize()
        return decoded
    }

    func save(to defaults: UserDefaults = AppGroup.defaults) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: AppGroup.settingsKey)
    }

    private mutating func sanitize() {
        if DialPalette.all.contains(where: { $0.id == paletteID }) == false {
            paletteID = Self.preset.paletteID
        }
        if LumeColor.all.contains(where: { $0.id == lumeID }) == false {
            lumeID = Self.preset.lumeID
        }
        if DialStyleRegistry.editions.contains(where: { $0.id == styleID }) == false {
            styleID = Self.preset.styleID
        }
        if CityCatalog.city(id: dualCityID) == nil {
            dualCityID = Self.preset.dualCityID
        }
        worldCityIDs = worldCityIDs.filter { CityCatalog.city(id: $0) != nil }
        nightStartMinutes = min(24 * 60 - 1, max(0, nightStartMinutes))
        nightEndMinutes = min(24 * 60 - 1, max(0, nightEndMinutes))
    }

    init(
        paletteID: String,
        lumeID: String,
        styleID: String,
        appearance: AppearanceMode,
        nightStartMinutes: Int,
        nightEndMinutes: Int,
        movement: SecondMovement,
        tickSound: Bool,
        tickHaptics: Bool,
        showSeconds: Bool,
        dualEnabled: Bool,
        dualCityID: String,
        dualOnlyLandscape: Bool,
        shuffle: Bool,
        burnInProtection: Bool,
        worldCityIDs: [String],
        latitude: Double?,
        longitude: Double?,
        placeName: String?,
        shuffledPaletteID: String?,
        shuffledLumeID: String?,
        shuffledStyleID: String?
    ) {
        self.paletteID = paletteID
        self.lumeID = lumeID
        self.styleID = styleID
        self.appearance = appearance
        self.nightStartMinutes = nightStartMinutes
        self.nightEndMinutes = nightEndMinutes
        self.movement = movement
        self.tickSound = tickSound
        self.tickHaptics = tickHaptics
        self.showSeconds = showSeconds
        self.dualEnabled = dualEnabled
        self.dualCityID = dualCityID
        self.dualOnlyLandscape = dualOnlyLandscape
        self.shuffle = shuffle
        self.burnInProtection = burnInProtection
        self.worldCityIDs = worldCityIDs
        self.latitude = latitude
        self.longitude = longitude
        self.placeName = placeName
        self.shuffledPaletteID = shuffledPaletteID
        self.shuffledLumeID = shuffledLumeID
        self.shuffledStyleID = shuffledStyleID
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(paletteID, forKey: .paletteID)
        try container.encode(lumeID, forKey: .lumeID)
        try container.encode(styleID, forKey: .styleID)
        try container.encode(appearance, forKey: .appearance)
        try container.encode(nightStartMinutes, forKey: .nightStartMinutes)
        try container.encode(nightEndMinutes, forKey: .nightEndMinutes)
        try container.encode(movement, forKey: .movement)
        try container.encode(tickSound, forKey: .tickSound)
        try container.encode(tickHaptics, forKey: .tickHaptics)
        try container.encode(showSeconds, forKey: .showSeconds)
        try container.encode(dualEnabled, forKey: .dualEnabled)
        try container.encode(dualCityID, forKey: .dualCityID)
        try container.encode(dualOnlyLandscape, forKey: .dualOnlyLandscape)
        try container.encode(shuffle, forKey: .shuffle)
        try container.encode(burnInProtection, forKey: .burnInProtection)
        try container.encode(worldCityIDs, forKey: .worldCityIDs)
        try container.encodeIfPresent(latitude, forKey: .latitude)
        try container.encodeIfPresent(longitude, forKey: .longitude)
        try container.encodeIfPresent(placeName, forKey: .placeName)
        try container.encodeIfPresent(shuffledPaletteID, forKey: .shuffledPaletteID)
        try container.encodeIfPresent(shuffledLumeID, forKey: .shuffledLumeID)
        try container.encodeIfPresent(shuffledStyleID, forKey: .shuffledStyleID)
    }

    private enum CodingKeys: String, CodingKey {
        case paletteID, lumeID, styleID, appearance
        case nightStartMinutes, nightEndMinutes, movement
        case tickSound, tickHaptics, showSeconds
        case dualEnabled, dualCityID, dualOnlyLandscape
        case shuffle, burnInProtection, worldCityIDs
        case latitude, longitude, placeName
        case shuffledPaletteID, shuffledLumeID, shuffledStyleID
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let fallback = Self.preset
        paletteID = try container.decodeIfPresent(String.self, forKey: .paletteID) ?? fallback.paletteID
        lumeID = try container.decodeIfPresent(String.self, forKey: .lumeID) ?? fallback.lumeID
        styleID = try container.decodeIfPresent(String.self, forKey: .styleID) ?? fallback.styleID
        appearance = try container.decodeIfPresent(AppearanceMode.self, forKey: .appearance) ?? fallback.appearance
        nightStartMinutes = try container.decodeIfPresent(Int.self, forKey: .nightStartMinutes) ?? fallback.nightStartMinutes
        nightEndMinutes = try container.decodeIfPresent(Int.self, forKey: .nightEndMinutes) ?? fallback.nightEndMinutes
        movement = try container.decodeIfPresent(SecondMovement.self, forKey: .movement) ?? fallback.movement
        tickSound = try container.decodeIfPresent(Bool.self, forKey: .tickSound) ?? fallback.tickSound
        tickHaptics = try container.decodeIfPresent(Bool.self, forKey: .tickHaptics) ?? fallback.tickHaptics
        showSeconds = try container.decodeIfPresent(Bool.self, forKey: .showSeconds) ?? false
        dualEnabled = try container.decodeIfPresent(Bool.self, forKey: .dualEnabled) ?? fallback.dualEnabled
        dualCityID = try container.decodeIfPresent(String.self, forKey: .dualCityID) ?? fallback.dualCityID
        dualOnlyLandscape = try container.decodeIfPresent(Bool.self, forKey: .dualOnlyLandscape) ?? fallback.dualOnlyLandscape
        shuffle = try container.decodeIfPresent(Bool.self, forKey: .shuffle) ?? fallback.shuffle
        burnInProtection = try container.decodeIfPresent(Bool.self, forKey: .burnInProtection) ?? fallback.burnInProtection
        worldCityIDs = try container.decodeIfPresent([String].self, forKey: .worldCityIDs) ?? fallback.worldCityIDs
        latitude = try container.decodeIfPresent(Double.self, forKey: .latitude)
        longitude = try container.decodeIfPresent(Double.self, forKey: .longitude)
        placeName = try container.decodeIfPresent(String.self, forKey: .placeName)
        shuffledPaletteID = try container.decodeIfPresent(String.self, forKey: .shuffledPaletteID)
        shuffledLumeID = try container.decodeIfPresent(String.self, forKey: .shuffledLumeID)
        shuffledStyleID = try container.decodeIfPresent(String.self, forKey: .shuffledStyleID)
    }
}
