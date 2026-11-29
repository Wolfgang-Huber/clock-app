import Foundation

/// A day enamel. Markers, hands, and the second hand are chosen to read on the dial.
struct DialPalette: Identifiable, Hashable, Sendable {
    var id: String
    var name: String
    var dial: RGB
    var edge: RGB
    var caseColor: RGB
    var marker: RGB
    var hand: RGB
    var second: RGB
    var text: RGB
    var accent: RGB

    static let all: [DialPalette] = [
        DialPalette(id: "white", name: "White", dial: RGB(hex: 0xF4F4F2), edge: RGB(hex: 0xE4E4E1), caseColor: RGB(hex: 0xE6E3DC), marker: RGB(hex: 0x1A1A1A), hand: RGB(hex: 0x161616), second: RGB(hex: 0x2A2A2A), text: RGB(hex: 0x1A1A1A), accent: RGB(hex: 0x111111)),
        DialPalette(id: "porcelain", name: "Porcelain", dial: RGB(hex: 0xF4EFE6), edge: RGB(hex: 0xE3D8C6), caseColor: RGB(hex: 0xD5C6B0), marker: RGB(hex: 0x2C2824), hand: RGB(hex: 0x1E3348), second: RGB(hex: 0xA33B32), text: RGB(hex: 0x3A342C), accent: RGB(hex: 0xA07D45)),
        DialPalette(id: "ivory", name: "Ivory", dial: RGB(hex: 0xF7F5EE), edge: RGB(hex: 0xE6E1D4), caseColor: RGB(hex: 0xD9D3C4), marker: RGB(hex: 0x1C1C1C), hand: RGB(hex: 0x222222), second: RGB(hex: 0x8E2F2F), text: RGB(hex: 0x2A2A2A), accent: RGB(hex: 0x8E8A82)),
        DialPalette(id: "arctic", name: "Arctic", dial: RGB(hex: 0xF3F6F8), edge: RGB(hex: 0xD5E0E6), caseColor: RGB(hex: 0xC3D0D8), marker: RGB(hex: 0x1A2830), hand: RGB(hex: 0x1A2830), second: RGB(hex: 0xC2453A), text: RGB(hex: 0x24343C), accent: RGB(hex: 0x6E8C9A)),
        DialPalette(id: "glacier", name: "Glacier", dial: RGB(hex: 0xD7E6F0), edge: RGB(hex: 0xB9D0E0), caseColor: RGB(hex: 0x9BB6C8), marker: RGB(hex: 0x143044), hand: RGB(hex: 0x102838), second: RGB(hex: 0xB23A32), text: RGB(hex: 0x143044), accent: RGB(hex: 0xF4FAFD)),
        DialPalette(id: "sage", name: "Sage", dial: RGB(hex: 0xCDD6C6), edge: RGB(hex: 0xB3C0AC), caseColor: RGB(hex: 0x96A690), marker: RGB(hex: 0x1E2A20), hand: RGB(hex: 0x1A241C), second: RGB(hex: 0x8C3A2F), text: RGB(hex: 0x1E2A20), accent: RGB(hex: 0xEEF3EA)),
        DialPalette(id: "pistachio", name: "Pistachio", dial: RGB(hex: 0xE3EDD6), edge: RGB(hex: 0xC9D8B6), caseColor: RGB(hex: 0xAFC498), marker: RGB(hex: 0x243024), hand: RGB(hex: 0x2C3828), second: RGB(hex: 0xA14A38), text: RGB(hex: 0x243024), accent: RGB(hex: 0x6E7F62)),
        DialPalette(id: "sand", name: "Sand", dial: RGB(hex: 0xE8D5B6), edge: RGB(hex: 0xD4BC96), caseColor: RGB(hex: 0xC2A67C), marker: RGB(hex: 0x3A2A1C), hand: RGB(hex: 0x3A2A1C), second: RGB(hex: 0x8E342C), text: RGB(hex: 0x3A2A1C), accent: RGB(hex: 0xF6E8D0)),
        DialPalette(id: "amber", name: "Amber", dial: RGB(hex: 0xE8C27A), edge: RGB(hex: 0xD4A85A), caseColor: RGB(hex: 0xC49240), marker: RGB(hex: 0x2E1E10), hand: RGB(hex: 0x2A1810), second: RGB(hex: 0x6E221C), text: RGB(hex: 0x2E1E10), accent: RGB(hex: 0xF8E7C2)),
        DialPalette(id: "blush", name: "Blush", dial: RGB(hex: 0xF1DCD6), edge: RGB(hex: 0xE4C4BC), caseColor: RGB(hex: 0xD4AAA2), marker: RGB(hex: 0x4A2428), hand: RGB(hex: 0x5A3034), second: RGB(hex: 0x8E2430), text: RGB(hex: 0x4A2428), accent: RGB(hex: 0xF8ECE8)),
        DialPalette(id: "lavender", name: "Lavender", dial: RGB(hex: 0xDAD6EA), edge: RGB(hex: 0xC6C0DA), caseColor: RGB(hex: 0xB0A8C6), marker: RGB(hex: 0x2A2440), hand: RGB(hex: 0x2A2440), second: RGB(hex: 0x9E2E4A), text: RGB(hex: 0x2A2440), accent: RGB(hex: 0xF2EEF8)),
        DialPalette(id: "graphite", name: "Graphite", dial: RGB(hex: 0x4A5158), edge: RGB(hex: 0x3A4046), caseColor: RGB(hex: 0x2A3034), marker: RGB(hex: 0xE8EAEC), hand: RGB(hex: 0xF4F6F7), second: RGB(hex: 0xFFB4A8), text: RGB(hex: 0xE4E6E8), accent: RGB(hex: 0xC8CED4)),
        DialPalette(id: "slate", name: "Slate", dial: RGB(hex: 0x3C4A58), edge: RGB(hex: 0x31404C), caseColor: RGB(hex: 0x24323C), marker: RGB(hex: 0xE6EEF4), hand: RGB(hex: 0xF7FBFD), second: RGB(hex: 0xF3C4B8), text: RGB(hex: 0xE0E8EE), accent: RGB(hex: 0x9BB0C0)),
        DialPalette(id: "ink", name: "Ink", dial: RGB(hex: 0x14161A), edge: RGB(hex: 0x0C0E12), caseColor: RGB(hex: 0x07080A), marker: RGB(hex: 0xE8E6E1), hand: RGB(hex: 0xF4F1EA), second: RGB(hex: 0xD06050), text: RGB(hex: 0xD8D4CC), accent: RGB(hex: 0xA89060)),
        DialPalette(id: "navy", name: "Navy", dial: RGB(hex: 0x1B2A44), edge: RGB(hex: 0x121E33), caseColor: RGB(hex: 0x0C1626), marker: RGB(hex: 0xF0E6D2), hand: RGB(hex: 0xF7F1E4), second: RGB(hex: 0xE0A15A), text: RGB(hex: 0xF0E6D2), accent: RGB(hex: 0xC6A15A)),
        DialPalette(id: "midnight", name: "Midnight", dial: RGB(hex: 0x14182B), edge: RGB(hex: 0x0E1220), caseColor: RGB(hex: 0x080A14), marker: RGB(hex: 0xD6E4F6), hand: RGB(hex: 0xEEF4FC), second: RGB(hex: 0x8FD0FF), text: RGB(hex: 0xD6E4F6), accent: RGB(hex: 0x7E93B0)),
        DialPalette(id: "espresso", name: "Espresso", dial: RGB(hex: 0x3A2A22), edge: RGB(hex: 0x2C1F19), caseColor: RGB(hex: 0x1E1511), marker: RGB(hex: 0xF3E6D4), hand: RGB(hex: 0xF8F0E4), second: RGB(hex: 0xE08558), text: RGB(hex: 0xF3E6D4), accent: RGB(hex: 0xC4A072)),
        DialPalette(id: "crimson", name: "Crimson", dial: RGB(hex: 0x6E2430), edge: RGB(hex: 0x561C26), caseColor: RGB(hex: 0x3C121A), marker: RGB(hex: 0xF8E8DC), hand: RGB(hex: 0xFBF4EC), second: RGB(hex: 0xF0C27A), text: RGB(hex: 0xF8E8DC), accent: RGB(hex: 0xE7C27A)),
        DialPalette(id: "olive", name: "Olive", dial: RGB(hex: 0x4A5332), edge: RGB(hex: 0x3A4226), caseColor: RGB(hex: 0x2A311C), marker: RGB(hex: 0xF0EAD6), hand: RGB(hex: 0xF7F3E6), second: RGB(hex: 0xF6C7A4), text: RGB(hex: 0xF0EAD6), accent: RGB(hex: 0xC6B48A))
    ]

    static func resolve(_ id: String) -> DialPalette {
        all.first { $0.id == id } ?? all[0]
    }

    /// Darken the enamel so a day palette still tints the night dial.
    func nightSurfaces() -> (dial: RGB, edge: RGB, caseColor: RGB) {
        let black = RGB(hex: 0x050505)
        let amount = dial.luminance > 0.45 ? 0.90 : (dial.luminance > 0.12 ? 0.72 : 0.42)
        return (
            dial.mixed(toward: black, amount: amount),
            edge.mixed(toward: black, amount: min(0.96, amount + 0.03)),
            caseColor.mixed(toward: black, amount: min(0.96, amount + 0.06))
        )
    }

    func screenCase(night: Bool) -> RGB {
        night ? nightSurfaces().caseColor : caseColor
    }
}
