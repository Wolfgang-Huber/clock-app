import Foundation

/// A night-watch lume pigment. The dial face goes dark; markers and hands use these colors.
struct LumeColor: Identifiable, Hashable, Sendable {
    var id: String
    var name: String
    /// Bright core, close to white mixed with the pigment.
    var core: RGB
    /// Halo around the core.
    var glow: RGB

    static let all: [LumeColor] = [
        LumeColor(id: "c3", name: "C3 Green", core: RGB(hex: 0xE9FFD8), glow: RGB(hex: 0x6DFF4A)),
        LumeColor(id: "bgw9", name: "BGW9", core: RGB(hex: 0xE4FFF6), glow: RGB(hex: 0x5CFFD0)),
        LumeColor(id: "ice", name: "Ice", core: RGB(hex: 0xF5FBFF), glow: RGB(hex: 0xC5E6FF)),
        LumeColor(id: "vintage", name: "Vintage", core: RGB(hex: 0xF4E6C2), glow: RGB(hex: 0xE0C888)),
        LumeColor(id: "amber", name: "Amber", core: RGB(hex: 0xFFE8C0), glow: RGB(hex: 0xFFC15A)),
        LumeColor(id: "pumpkin", name: "Pumpkin", core: RGB(hex: 0xFFE0CC), glow: RGB(hex: 0xFF8A3C)),
        LumeColor(id: "cyan", name: "Cyan", core: RGB(hex: 0xE4FAFF), glow: RGB(hex: 0x5CE4FF)),
        LumeColor(id: "azure", name: "Azure", core: RGB(hex: 0xE6EEFF), glow: RGB(hex: 0x7AA6FF)),
        LumeColor(id: "violet", name: "Violet", core: RGB(hex: 0xF2E8FF), glow: RGB(hex: 0xC9A6FF)),
        LumeColor(id: "magenta", name: "Magenta", core: RGB(hex: 0xFFE4F4), glow: RGB(hex: 0xFF7AD4)),
        LumeColor(id: "candle", name: "Candle", core: RGB(hex: 0xFFF6D2), glow: RGB(hex: 0xFFE56A)),
        LumeColor(id: "teal", name: "Teal", core: RGB(hex: 0xE2FFF8), glow: RGB(hex: 0x3EE6C8)),
        LumeColor(id: "ruby", name: "Ruby", core: RGB(hex: 0xFFE4E6), glow: RGB(hex: 0xFF5C6C)),
        LumeColor(id: "champagne", name: "Champagne", core: RGB(hex: 0xFBF4E4), glow: RGB(hex: 0xF0D9A8))
    ]

    static func resolve(_ id: String) -> LumeColor {
        all.first { $0.id == id } ?? all[0]
    }
}
