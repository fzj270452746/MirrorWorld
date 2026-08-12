import UIKit

struct ThemeStyle: Hashable, Sendable {
    let id: ThemeID
    let title: String
    let subtitle: String
    let backgroundHex: UInt32
    let surfaceHex: UInt32
    let surfaceBrightHex: UInt32
    let primaryHex: UInt32
    let secondaryHex: UInt32
    let textHex: UInt32
    let mutedHex: UInt32
    let dangerHex: UInt32
    let goldHex: UInt32
    let isLight: Bool

    var background: UIColor { UIColor(hex: backgroundHex) }
    var surface: UIColor { UIColor(hex: surfaceHex) }
    var surfaceBright: UIColor { UIColor(hex: surfaceBrightHex) }
    var primary: UIColor { UIColor(hex: primaryHex) }
    var secondary: UIColor { UIColor(hex: secondaryHex) }
    var text: UIColor { UIColor(hex: textHex) }
    var muted: UIColor { UIColor(hex: mutedHex) }
    var danger: UIColor { UIColor(hex: dangerHex) }
    var gold: UIColor { UIColor(hex: goldHex) }

    var previewColors: [UIColor] {
        [background, surface, primary, secondary]
    }
}

final class ThemeCatalog {
    static let shared = ThemeCatalog()

    private let styles: [ThemeID: ThemeStyle] = [
        .midnight: ThemeStyle(
            id: .midnight,
            title: "Midnight Glass",
            subtitle: "The original deep-space reflection",
            backgroundHex: 0x07111F,
            surfaceHex: 0x101E31,
            surfaceBrightHex: 0x192B42,
            primaryHex: 0x55D8C7,
            secondaryHex: 0x75A7FF,
            textHex: 0xF5F8FF,
            mutedHex: 0x8FA3B8,
            dangerHex: 0xFF6677,
            goldHex: 0xFFD166,
            isLight: false
        ),
        .jade: ThemeStyle(
            id: .jade,
            title: "Jade Garden",
            subtitle: "A calm table beneath green light",
            backgroundHex: 0x071A18,
            surfaceHex: 0x0F2A27,
            surfaceBrightHex: 0x16413A,
            primaryHex: 0x6BE3B2,
            secondaryHex: 0x80B9FF,
            textHex: 0xF3FFF9,
            mutedHex: 0x90B5A8,
            dangerHex: 0xFF7D86,
            goldHex: 0xF6D37B,
            isLight: false
        ),
        .porcelain: ThemeStyle(
            id: .porcelain,
            title: "Porcelain Day",
            subtitle: "Warm paper, ink and polished stone",
            backgroundHex: 0xEDE9E0,
            surfaceHex: 0xFAF8F3,
            surfaceBrightHex: 0xFFFFFF,
            primaryHex: 0x117B70,
            secondaryHex: 0x3C67A6,
            textHex: 0x172436,
            mutedHex: 0x6E7B87,
            dangerHex: 0xB94152,
            goldHex: 0xA46A1F,
            isLight: true
        ),
        .sunset: ThemeStyle(
            id: .sunset,
            title: "Sunset Signal",
            subtitle: "A warmer pulse for late-night solving",
            backgroundHex: 0x211321,
            surfaceHex: 0x382037,
            surfaceBrightHex: 0x4C2A42,
            primaryHex: 0xFFB26B,
            secondaryHex: 0xD89BFF,
            textHex: 0xFFF5F4,
            mutedHex: 0xC6A6B4,
            dangerHex: 0xFF7580,
            goldHex: 0xFFDC80,
            isLight: false
        )
    ]

    func style(for id: ThemeID) -> ThemeStyle {
        styles[id] ?? styles[.midnight]!
    }

    func allStyles() -> [ThemeStyle] {
        ThemeID.allCases.map { style(for: $0) }
    }

    func apply(_ id: ThemeID, to view: UIView) {
        let style = style(for: id)
        view.backgroundColor = style.background
        view.tintColor = style.primary
        view.overrideUserInterfaceStyle = style.isLight ? .light : .dark
        view.accessibilityValue = style.title
    }

    func color(_ key: ThemeColorKey, for id: ThemeID) -> UIColor {
        let style = style(for: id)
        switch key {
        case .background: return style.background
        case .surface: return style.surface
        case .surfaceBright: return style.surfaceBright
        case .primary: return style.primary
        case .secondary: return style.secondary
        case .text: return style.text
        case .muted: return style.muted
        case .danger: return style.danger
        case .gold: return style.gold
        }
    }
}

enum ThemeColorKey: String, CaseIterable, Sendable {
    case background
    case surface
    case surfaceBright
    case primary
    case secondary
    case text
    case muted
    case danger
    case gold
}

extension UIColor {
    static func mirror(_ key: ThemeColorKey, theme: ThemeID = .midnight) -> UIColor {
        ThemeCatalog.shared.color(key, for: theme)
    }
}
