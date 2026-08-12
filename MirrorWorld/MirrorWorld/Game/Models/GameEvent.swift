import Foundation

enum GameEvent: Hashable, Sendable {
    case tileMoved(side: WorldSide, tileID: String, from: GridCoordinate, to: GridCoordinate)
    case tilePushed(side: WorldSide, tileID: String)
    case tileTeleported(side: WorldSide, tileID: String)
    case tileBroken(side: WorldSide, tileID: String)
    case tileHidden(side: WorldSide, tileID: String)
    case tileRevealed(side: WorldSide, tileID: String)
    case tileLocked(side: WorldSide, tileID: String)
    case tileUnlocked(side: WorldSide, tileID: String)
    case tileCharged(side: WorldSide, tileID: String)
    case tileSlid(side: WorldSide, tileID: String, distance: Int)
    case objectActivated(side: WorldSide, objectID: String)
    case objectDeactivated(side: WorldSide, objectID: String)
    case objectMoved(side: WorldSide, objectID: String, from: GridCoordinate, to: GridCoordinate)
    case channelToggled(side: WorldSide, channel: Int, isActive: Bool)
    case portalOpened(side: WorldSide, objectID: String)
    case mechanismRotated(side: WorldSide, objectID: String)
    case explosion(side: WorldSide, coordinate: GridCoordinate)
    case energyChanged(Int)
    case targetSatisfied(side: WorldSide, targetID: String)
    case targetReleased(side: WorldSide, targetID: String)
    case mirrorQueued(delay: TimeInterval)
    case mirrorExecuted
    case mirrorRuleChanged(MirrorRuleKind)
    case movementBlocked
    case undo
    case reset
    case pause
    case resume
    case levelCompleted(LevelResult)
    case levelFailed(FailureReason)
}

enum FailureReason: String, Codable, Hashable, Sendable {
    case moveLimit
    case timeLimit
    case tileFell
    case glassBroken
    case laserHit
    case deadlock
    case mirrorConflict

    var message: String {
        switch self {
        case .moveLimit: return "The mirror ran out of moves."
        case .timeLimit: return "The clock sealed both worlds."
        case .tileFell: return "A tile fell beyond the world."
        case .glassBroken: return "A glass tile shattered."
        case .laserHit: return "A tile crossed an active laser."
        case .deadlock: return "No legal synchronized move remains."
        case .mirrorConflict: return "The two worlds entered a mirror conflict."
        }
    }
}

struct LevelResult: Codable, Hashable, Sendable {
    let levelID: Int
    let stars: Int
    let moves: Int
    let elapsedTime: TimeInterval
    let undoCount: Int
    let efficiency: Double

    var isPerfect: Bool {
        stars == 3 && undoCount == 0
    }
}
