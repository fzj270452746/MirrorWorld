import Foundation

struct MoveNotation: Hashable, Sendable {
    let tileID: String
    let direction: MoveDirection
    let sourceCoordinate: GridCoordinate?
    let destinationCoordinate: GridCoordinate?
    let mirrorDirection: MoveDirection?
    let mirrorCoordinate: GridCoordinate?

    var compact: String {
        let tile = tileID.replacingOccurrences(of: "tile-", with: "T")
        let source = sourceCoordinate.map { "\($0.column),\($0.row)" } ?? "?"
        let destination = destinationCoordinate.map { "\($0.column),\($0.row)" } ?? "?"
        return "\(tile) \(direction.symbol) \(source)→\(destination)"
    }

    var explanation: String {
        let moveText = "Move \(tileID.replacingOccurrences(of: "-", with: " ")) \(direction.rawValue)."
        guard let mirrorDirection else { return moveText + " No reflection crossed this pulse." }
        return moveText + " The mirror answers \(mirrorDirection.rawValue)."
    }
}

struct MoveNotationParser {
    func parse(_ text: String) -> MoveNotation? {
        let parts = text.split(whereSeparator: { $0 == " " || $0 == "→" }).map(String.init)
        guard parts.count >= 2 else { return nil }
        let tileID = parts[0].replacingOccurrences(of: "T", with: "tile-")
        guard let direction = MoveDirection(symbol: parts[1]) ?? MoveDirection(rawValue: parts[1]) else { return nil }
        return MoveNotation(tileID: tileID, direction: direction, sourceCoordinate: nil, destinationCoordinate: nil, mirrorDirection: nil, mirrorCoordinate: nil)
    }

    func format(_ notation: MoveNotation) -> String {
        notation.compact
    }

    func format(_ move: GameMove, in world: WorldState, mirrored: GameMove? = nil) -> MoveNotation {
        let source = world.tiles[move.tileID]?.coordinate
        let destination = source?.moved(move.direction)
        return MoveNotation(
            tileID: move.tileID,
            direction: move.direction,
            sourceCoordinate: source,
            destinationCoordinate: destination,
            mirrorDirection: mirrored?.direction,
            mirrorCoordinate: mirrored.flatMap { world.tiles[$0.tileID]?.coordinate.moved($0.direction) }
        )
    }

    func transcript(_ moves: [GameMove], in world: WorldState) -> String {
        moves.map { format($0, in: world).compact }.joined(separator: "\n")
    }
}

extension MoveDirection {
    init?(symbol: String) {
        switch symbol {
        case "↑": self = .up
        case "↓": self = .down
        case "←": self = .left
        case "→": self = .right
        default: return nil
        }
    }

    var symbol: String {
        switch self {
        case .up: return "↑"
        case .down: return "↓"
        case .left: return "←"
        case .right: return "→"
        }
    }

    var spokenName: String {
        switch self {
        case .up: return "up"
        case .down: return "down"
        case .left: return "left"
        case .right: return "right"
        }
    }
}
