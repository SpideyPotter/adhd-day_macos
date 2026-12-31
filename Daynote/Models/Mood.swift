import SwiftUI

enum Mood: Int, Codable, CaseIterable, Identifiable, Hashable {
    case rough = 1
    case low = 2
    case okay = 3
    case good = 4
    case great = 5

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .rough: return "Rough"
        case .low: return "Low"
        case .okay: return "Okay"
        case .good: return "Good"
        case .great: return "Great"
        }
    }

    var color: Color {
        switch self {
        case .rough: return Color(hex: 0xC86432)
        case .low: return Color(hex: 0x8A64B8)
        case .okay: return Color(hex: 0x3676B5)
        case .good: return Color(hex: 0x1F8A64)
        case .great: return Color(hex: 0x2C9F6E)
        }
    }
}
