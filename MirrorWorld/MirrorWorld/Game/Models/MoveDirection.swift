import Foundation

enum MoveDirection: String, Codable, CaseIterable, Sendable {
    case up
    case down
    case left
    case right

    var columnDelta: Int {
        switch self {
        case .left: return -1
        case .right: return 1
        case .up, .down: return 0
        }
    }

    var rowDelta: Int {
        switch self {
        case .up: return 1
        case .down: return -1
        case .left, .right: return 0
        }
    }

    var opposite: MoveDirection {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        }
    }

    var rotatedClockwise: MoveDirection {
        switch self {
        case .up: return .right
        case .right: return .down
        case .down: return .left
        case .left: return .up
        }
    }

    var rotatedCounterclockwise: MoveDirection {
        rotatedClockwise.opposite
    }

    var horizontalReflection: MoveDirection {
        switch self {
        case .left, .right: return opposite
        case .up, .down: return self
        }
    }

    var verticalReflection: MoveDirection {
        switch self {
        case .up, .down: return opposite
        case .left, .right: return self
        }
    }

    static func from(translationX: CGFloat, translationY: CGFloat) -> MoveDirection? {
        let horizontalMagnitude = abs(translationX)
        let verticalMagnitude = abs(translationY)
        guard max(horizontalMagnitude, verticalMagnitude) >= 14 else { return nil }
        if horizontalMagnitude > verticalMagnitude {
            return translationX > 0 ? .right : .left
        }
        return translationY > 0 ? .up : .down
    }
}

