import Foundation

enum MirrorRuleKind: String, Codable, CaseIterable, Sendable {
    case perfect
    case horizontal
    case vertical
    case delayed
    case rotated
    case random
    case broken
    case oneWay
    case echo
    case ghost

    var displayName: String {
        switch self {
        case .perfect: return "Perfect Mirror"
        case .horizontal: return "Horizontal Mirror"
        case .vertical: return "Vertical Mirror"
        case .delayed: return "Delayed Mirror"
        case .rotated: return "Rotating Mirror"
        case .random: return "Flux Mirror"
        case .broken: return "Broken Mirror"
        case .oneWay: return "One-way Mirror"
        case .echo: return "Echo Mirror"
        case .ghost: return "Ghost Mirror"
        }
    }

    var shortName: String {
        switch self {
        case .perfect: return "SYNC"
        case .horizontal: return "FLIP H"
        case .vertical: return "FLIP V"
        case .delayed: return "DELAY"
        case .rotated: return "ROTATE"
        case .random: return "FLUX"
        case .broken: return "BROKEN"
        case .oneWay: return "ONE WAY"
        case .echo: return "ECHO"
        case .ghost: return "GHOST"
        }
    }

    var explanation: String {
        switch self {
        case .perfect: return "Both worlds move in the same direction."
        case .horizontal: return "Horizontal movement reverses in the mirror."
        case .vertical: return "Vertical movement reverses in the mirror."
        case .delayed: return "The mirror follows one beat later."
        case .rotated: return "Mirror movement rotates clockwise."
        case .random: return "The mirror rule changes every few moves."
        case .broken: return "Some reflections are lost. Watch the pulse."
        case .oneWay: return "Only actions in the real world are propagated."
        case .echo: return "Every reflection repeats twice."
        case .ghost: return "Reflected tiles fade after completing a move."
        }
    }

    var accentHex: UInt32 {
        switch self {
        case .perfect: return 0x54D6C6
        case .horizontal: return 0x6A9DFF
        case .vertical: return 0x9D7BFF
        case .delayed: return 0xFFB45E
        case .rotated: return 0xFF7EA8
        case .random: return 0x5BE28C
        case .broken: return 0xFF6677
        case .oneWay: return 0x8FA7BF
        case .echo: return 0x4DD9FF
        case .ghost: return 0xB9B5FF
        }
    }
}

