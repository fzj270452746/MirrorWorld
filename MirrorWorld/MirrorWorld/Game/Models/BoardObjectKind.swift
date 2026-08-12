import Foundation

enum BoardObjectKind: String, Codable, CaseIterable, Sendable {
    case wall
    case mirrorGate
    case portal
    case switchButton
    case pressurePlate
    case laser
    case movingWall
    case gravityZone
    case oneWayDoor
    case rotatingPlatform
    case spring
    case magneticField
    case fog
    case clock
    case iceFloor
    case conveyor

    var blocksMovement: Bool {
        switch self {
        case .wall, .movingWall, .laser:
            return true
        default:
            return false
        }
    }

    var glyph: String {
        switch self {
        case .wall: return "■"
        case .mirrorGate: return "◇"
        case .portal: return "◎"
        case .switchButton: return "●"
        case .pressurePlate: return "▣"
        case .laser: return "✦"
        case .movingWall: return "▤"
        case .gravityZone: return "↓"
        case .oneWayDoor: return "▷"
        case .rotatingPlatform: return "↻"
        case .spring: return "⌁"
        case .magneticField: return "⊕"
        case .fog: return "≈"
        case .clock: return "◷"
        case .iceFloor: return "❄"
        case .conveyor: return "»"
        }
    }
}

