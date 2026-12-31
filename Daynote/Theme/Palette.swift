import SwiftUI

struct Palette {
    var window: Color
    var sidebar: Color
    var sidebarBorder: Color
    var toolbar: Color
    var toolbarBorder: Color
    var surface: Color
    var surfaceSubtle: Color
    var surfaceHover: Color
    var surfaceSelected: Color
    var cardBorder: Color
    var divider: Color
    var textPrimary: Color
    var textSecondary: Color
    var textTertiary: Color
    var accent: Color
    var accentSoft: Color
    var accentText: Color
    var pill: Color
    var pillBorder: Color
    var badge: Color
    var moodLocked: Color
    var sheetOverlay: Color

    static func make(theme: ThemeID, dark: Bool) -> Palette {
        if dark {
            return darkPalette(theme: theme)
        }
        return lightPalette(theme: theme)
    }

    private static func lightPalette(theme: ThemeID) -> Palette {
        var palette = Palette(
            window: Color(hex: 0xFAF9F5),
            sidebar: Color(hex: 0xF2EFE7).opacity(0.92),
            sidebarBorder: Color(hex: 0x282218).opacity(0.08),
            toolbar: Color(hex: 0xFAF9F5).opacity(0.94),
            toolbarBorder: Color(hex: 0x282218).opacity(0.08),
            surface: .white,
            surfaceSubtle: Color(hex: 0xF3F1EA),
            surfaceHover: Color(hex: 0x282218).opacity(0.045),
            surfaceSelected: Color(hex: 0x282218).opacity(0.085),
            cardBorder: Color(hex: 0x282218).opacity(0.08),
            divider: Color(hex: 0x282218).opacity(0.09),
            textPrimary: Color(hex: 0x1F1D18),
            textSecondary: Color(hex: 0x5E5A50),
            textTertiary: Color(hex: 0x8D887C),
            accent: Color(hex: 0x3D3A33),
            accentSoft: Color(hex: 0x3D3A33).opacity(0.10),
            accentText: Color(hex: 0xFAF9F5),
            pill: Color(hex: 0xEFEDE6),
            pillBorder: Color(hex: 0x282218).opacity(0.12),
            badge: Color(hex: 0x282218).opacity(0.07),
            moodLocked: Color(hex: 0xB9B8B2),
            sheetOverlay: Color(hex: 0x1C1914).opacity(0.24)
        )

        switch theme {
        case .paper:
            break
        case .sage:
            palette.window = Color(hex: 0xF6F8F5)
            palette.sidebar = Color(hex: 0xE8EEE7).opacity(0.94)
            palette.toolbar = Color(hex: 0xF6F8F5).opacity(0.94)
            palette.surfaceSubtle = Color(hex: 0xEAF0E9)
            palette.pill = Color(hex: 0xE5ECE4)
            palette.accent = Color(hex: 0x2F5443)
            palette.accentSoft = Color(hex: 0x2F5443).opacity(0.12)
        case .dusk:
            palette.window = Color(hex: 0xF8F6FA)
            palette.sidebar = Color(hex: 0xEDE9F4).opacity(0.94)
            palette.toolbar = Color(hex: 0xF8F6FA).opacity(0.94)
            palette.surfaceSubtle = Color(hex: 0xEEEAF5)
            palette.pill = Color(hex: 0xEBE6F3)
            palette.accent = Color(hex: 0x5C4678)
            palette.accentSoft = Color(hex: 0x5C4678).opacity(0.12)
        case .ocean:
            palette.window = Color(hex: 0xF5F8FB)
            palette.sidebar = Color(hex: 0xE6EDF5).opacity(0.94)
            palette.toolbar = Color(hex: 0xF5F8FB).opacity(0.94)
            palette.surfaceSubtle = Color(hex: 0xE9EFF6)
            palette.pill = Color(hex: 0xE3ECF4)
            palette.accent = Color(hex: 0x29567D)
            palette.accentSoft = Color(hex: 0x29567D).opacity(0.12)
        case .blush:
            palette.window = Color(hex: 0xFAF6F6)
            palette.sidebar = Color(hex: 0xF4EAEB).opacity(0.94)
            palette.toolbar = Color(hex: 0xFAF6F6).opacity(0.94)
            palette.surfaceSubtle = Color(hex: 0xF2E8E9)
            palette.pill = Color(hex: 0xEFE3E4)
            palette.accent = Color(hex: 0x7F434E)
            palette.accentSoft = Color(hex: 0x7F434E).opacity(0.12)
        }
        return palette
    }

    private static func darkPalette(theme: ThemeID) -> Palette {
        var palette = Palette(
            window: Color(hex: 0x1E1D1A),
            sidebar: Color(hex: 0x262420).opacity(0.94),
            sidebarBorder: Color.white.opacity(0.08),
            toolbar: Color(hex: 0x1E1D1A).opacity(0.94),
            toolbarBorder: Color.white.opacity(0.08),
            surface: Color(hex: 0x282622),
            surfaceSubtle: Color(hex: 0x2E2B26),
            surfaceHover: Color.white.opacity(0.06),
            surfaceSelected: Color.white.opacity(0.11),
            cardBorder: Color.white.opacity(0.09),
            divider: Color.white.opacity(0.09),
            textPrimary: Color(hex: 0xF2EFE8),
            textSecondary: Color(hex: 0xAAA599),
            textTertiary: Color(hex: 0x736F65),
            accent: Color(hex: 0xE8E2D5),
            accentSoft: Color(hex: 0xE8E2D5).opacity(0.14),
            accentText: Color(hex: 0x1C1B18),
            pill: Color(hex: 0x2F2C27),
            pillBorder: Color.white.opacity(0.12),
            badge: Color.white.opacity(0.10),
            moodLocked: Color(hex: 0x59564F),
            sheetOverlay: Color.black.opacity(0.50)
        )

        switch theme {
        case .paper:
            break
        case .sage:
            palette.window = Color(hex: 0x171E1A)
            palette.sidebar = Color(hex: 0x1C241F).opacity(0.94)
            palette.toolbar = Color(hex: 0x171E1A).opacity(0.94)
            palette.surface = Color(hex: 0x202924)
            palette.surfaceSubtle = Color(hex: 0x25302A)
            palette.accent = Color(hex: 0x7EC2A0)
            palette.accentSoft = Color(hex: 0x7EC2A0).opacity(0.15)
            palette.accentText = Color(hex: 0x112119)
        case .dusk:
            palette.window = Color(hex: 0x1C1824)
            palette.sidebar = Color(hex: 0x241E2E).opacity(0.94)
            palette.toolbar = Color(hex: 0x1C1824).opacity(0.94)
            palette.surface = Color(hex: 0x262030)
            palette.surfaceSubtle = Color(hex: 0x2D2638)
            palette.accent = Color(hex: 0xB79CE0)
            palette.accentSoft = Color(hex: 0xB79CE0).opacity(0.16)
            palette.accentText = Color(hex: 0x1B1228)
        case .ocean:
            palette.window = Color(hex: 0x161D26)
            palette.sidebar = Color(hex: 0x1A222C).opacity(0.94)
            palette.toolbar = Color(hex: 0x161D26).opacity(0.94)
            palette.surface = Color(hex: 0x1E2834)
            palette.surfaceSubtle = Color(hex: 0x24303E)
            palette.accent = Color(hex: 0x7CB4E3)
            palette.accentSoft = Color(hex: 0x7CB4E3).opacity(0.15)
            palette.accentText = Color(hex: 0x0F1E2B)
        case .blush:
            palette.window = Color(hex: 0x21181A)
            palette.sidebar = Color(hex: 0x2A1E21).opacity(0.94)
            palette.toolbar = Color(hex: 0x21181A).opacity(0.94)
            palette.surface = Color(hex: 0x2C2023)
            palette.surfaceSubtle = Color(hex: 0x342629)
            palette.accent = Color(hex: 0xE09CA8)
            palette.accentSoft = Color(hex: 0xE09CA8).opacity(0.15)
            palette.accentText = Color(hex: 0x271115)
        }
        return palette
    }
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue = Palette.make(theme: .paper, dark: false)
}

extension EnvironmentValues {
    var palette: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension ThemeID {
    var swatchBackground: Color {
        switch self {
        case .paper: return Color(hex: 0xFAF9F5)
        case .sage: return Color(hex: 0xEEF3EE)
        case .dusk: return Color(hex: 0xF1EDF6)
        case .ocean: return Color(hex: 0xEDF3F9)
        case .blush: return Color(hex: 0xF7ECEE)
        }
    }

    var swatchDot: Color {
        switch self {
        case .paper: return Color(hex: 0x5C5A52)
        case .sage: return Color(hex: 0x35614D)
        case .dusk: return Color(hex: 0x654C85)
        case .ocean: return Color(hex: 0x2D5D88)
        case .blush: return Color(hex: 0x8D4955)
        }
    }
}
