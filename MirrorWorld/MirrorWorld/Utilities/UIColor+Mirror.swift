import UIKit

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }

    convenience init?(hexString: String) {
        let cleaned = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard let value = UInt32(cleaned, radix: 16) else { return nil }
        self.init(hex: value)
    }

    static let mirrorBackground = UIColor(hex: 0x07111F)
    static let mirrorSurface = UIColor(hex: 0x101E31)
    static let mirrorSurfaceBright = UIColor(hex: 0x192B42)
    static let mirrorPrimary = UIColor(hex: 0x55D8C7)
    static let mirrorSecondary = UIColor(hex: 0x75A7FF)
    static let mirrorText = UIColor(hex: 0xF5F8FF)
    static let mirrorMutedText = UIColor(hex: 0x8FA3B8)
    static let mirrorDanger = UIColor(hex: 0xFF6677)
    static let mirrorGold = UIColor(hex: 0xFFD166)
}

