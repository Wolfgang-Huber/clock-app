import Foundation

enum Region: String, CaseIterable, Hashable, Sendable, Identifiable {
    case americas = "Americas"
    case europe = "Europe"
    case africa = "Africa"
    case middleEast = "Middle East"
    case asia = "Asia"
    case oceania = "Oceania"

    var id: String { rawValue }
}

struct City: Identifiable, Hashable, Sendable {
    var id: String
    var name: String
    var country: String
    var region: Region
    var timeZoneID: String

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneID) ?? TimeZone(secondsFromGMT: 0) ?? .current
    }

    func offsetLabel(at date: Date = Date()) -> String {
        let seconds = timeZone.secondsFromGMT(for: date)
        if seconds == 0 { return "GMT" }
        let sign = seconds > 0 ? "+" : "-"
        let absolute = abs(seconds)
        let hours = absolute / 3600
        let minutes = (absolute % 3600) / 60
        if minutes == 0 {
            return "GMT\(sign)\(hours)"
        }
        return String(format: "GMT%@%d:%02d", sign, hours, minutes)
    }

    func detail(at date: Date = Date()) -> String {
        "\(country) · \(offsetLabel(at: date))"
    }
}

enum CityCatalog {
    static func city(id: String) -> City? {
        cities.first { $0.id == id }
    }

    static func cities(ids: [String]) -> [City] {
        ids.compactMap { city(id: $0) }
    }

    static func search(_ query: String) -> [City] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return cities }
        let folded = fold(trimmed)
        return cities.filter { city in
            fold(city.name).contains(folded)
                || fold(city.country).contains(folded)
                || fold(city.timeZoneID).contains(folded)
        }
    }

    static func grouped(_ list: [City]) -> [(region: Region, cities: [City])] {
        Region.allCases.compactMap { region in
            let items = list.filter { $0.region == region }
            return items.isEmpty ? nil : (region, items)
        }
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
    }
}
