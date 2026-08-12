import SpriteKit
import UIKit

enum ScenePalette {
    static let background = SKColor(hex: 0x07111F)
    static let panel = SKColor(hex: 0x101E31)
    static let panelHighlight = SKColor(hex: 0x172A42)
    static let grid = SKColor(hex: 0x29435B)
    static let target = SKColor(hex: 0x55D8C7)
    static let mirrorTarget = SKColor(hex: 0x75A7FF)
    static let text = SKColor(hex: 0xF5F8FF)
    static let muted = SKColor(hex: 0x8FA3B8)
    static let danger = SKColor(hex: 0xFF6677)
    static let gold = SKColor(hex: 0xFFD166)
    static let tileFront = SKColor(hex: 0xF4F1E8)
    static let tileSide = SKColor(hex: 0xC7C2B7)
    static let tileShadow = SKColor.black.withAlphaComponent(0.24)
}

private extension SKColor {
    convenience init(hex: UInt32) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, alpha: 1)
    }
}

