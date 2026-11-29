import AppIntents
import Foundation

enum WidgetNight: String, AppEnum {
    case automatic
    case day
    case night

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Appearance")
    }

    static var caseDisplayRepresentations: [WidgetNight: DisplayRepresentation] {
        [
            .automatic: DisplayRepresentation(title: "Automatic"),
            .day: DisplayRepresentation(title: "Day"),
            .night: DisplayRepresentation(title: "Night")
        ]
    }
}

struct PaletteEntity: AppEntity {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Dial")
    static var defaultQuery = PaletteEntityQuery()

    var id: String
    var name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    init(_ palette: DialPalette) {
        id = palette.id
        name = palette.name
    }
}

struct PaletteEntityQuery: EntityQuery {
    func entities(for identifiers: [PaletteEntity.ID]) async throws -> [PaletteEntity] {
        identifiers.compactMap { id in
            DialPalette.all.first { $0.id == id }.map(PaletteEntity.init)
        }
    }

    func suggestedEntities() async throws -> [PaletteEntity] {
        DialPalette.all.map(PaletteEntity.init)
    }
}

struct LumeEntity: AppEntity {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Lume")
    static var defaultQuery = LumeEntityQuery()

    var id: String
    var name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    init(_ lume: LumeColor) {
        id = lume.id
        name = lume.name
    }
}

struct LumeEntityQuery: EntityQuery {
    func entities(for identifiers: [LumeEntity.ID]) async throws -> [LumeEntity] {
        identifiers.compactMap { id in
            LumeColor.all.first { $0.id == id }.map(LumeEntity.init)
        }
    }

    func suggestedEntities() async throws -> [LumeEntity] {
        LumeColor.all.map(LumeEntity.init)
    }
}

struct CityEntity: AppEntity {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "City")
    static var defaultQuery = CityEntityQuery()

    var id: String
    var name: String
    var detail: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(detail)")
    }

    init(_ city: City) {
        id = city.id
        name = city.name
        detail = city.detail()
    }
}

struct CityEntityQuery: EntityStringQuery {
    func entities(for identifiers: [CityEntity.ID]) async throws -> [CityEntity] {
        identifiers.compactMap { CityCatalog.city(id: $0).map(CityEntity.init) }
    }

    func entities(matching string: String) async throws -> [CityEntity] {
        Array(CityCatalog.search(string).prefix(25)).map(CityEntity.init)
    }

    func suggestedEntities() async throws -> [CityEntity] {
        ["new-york", "london", "paris", "dubai", "tokyo", "singapore", "sydney", "los-angeles"].compactMap {
            CityCatalog.city(id: $0).map(CityEntity.init)
        }
    }
}

struct LocalClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Local Time"
    static var description = IntentDescription("Dial and lume for this widget.")

    @Parameter(title: "Match App", default: true)
    var matchApp: Bool

    @Parameter(title: "Dial")
    var palette: PaletteEntity?

    @Parameter(title: "Lume")
    var lume: LumeEntity?

    @Parameter(title: "Appearance", default: .automatic)
    var night: WidgetNight

    static var parameterSummary: some ParameterSummary {
        Summary("Match App \(\.$matchApp)")
    }
}

struct DualClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Dual Time"
    static var description = IntentDescription("A second city beside local time.")

    @Parameter(title: "Match App", default: true)
    var matchApp: Bool

    @Parameter(title: "Dial")
    var palette: PaletteEntity?

    @Parameter(title: "Lume")
    var lume: LumeEntity?

    @Parameter(title: "Appearance", default: .automatic)
    var night: WidgetNight

    @Parameter(title: "Second City")
    var city: CityEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Match App \(\.$matchApp)")
    }
}

struct WorldClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "World Clock"
    static var description = IntentDescription("Cities from the app, with an optional city pinned first.")

    @Parameter(title: "Match App", default: true)
    var matchApp: Bool

    @Parameter(title: "Dial")
    var palette: PaletteEntity?

    @Parameter(title: "Lume")
    var lume: LumeEntity?

    @Parameter(title: "Appearance", default: .automatic)
    var night: WidgetNight

    @Parameter(title: "Featured City")
    var city: CityEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Match App \(\.$matchApp)")
    }
}
