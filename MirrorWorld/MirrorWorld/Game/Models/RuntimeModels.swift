import Foundation

struct TileState: Codable, Hashable, Sendable {
    let id: String
    let kind: TileKind
    var coordinate: GridCoordinate
    var isLocked: Bool
    var isVisible: Bool
    var isBroken: Bool
    var lastDirection: MoveDirection?
    var consecutiveMoves: Int
    var interactionCount: Int

    init(definition: TileDefinition, side: WorldSide) {
        id = definition.id
        kind = definition.kind
        coordinate = side == .left ? definition.left : definition.right
        isLocked = definition.locked
        isVisible = true
        isBroken = false
        lastDirection = nil
        consecutiveMoves = 0
        interactionCount = 0
    }
}

struct ObjectState: Codable, Hashable, Sendable {
    let definition: BoardObjectDefinition
    var isActive: Bool
    var phase: Int
    var coordinate: GridCoordinate
    var activationCount: Int

    init(definition: BoardObjectDefinition) {
        self.definition = definition
        isActive = definition.initiallyActive
        phase = 0
        coordinate = definition.coordinate
        activationCount = 0
    }
}

struct WorldState: Codable, Hashable, Sendable {
    let side: WorldSide
    var tiles: [String: TileState]
    var objects: [String: ObjectState]

    init(side: WorldSide, level: LevelDefinition) {
        self.side = side
        tiles = Dictionary(uniqueKeysWithValues: level.tiles.map {
            ($0.id, TileState(definition: $0, side: side))
        })
        objects = Dictionary(uniqueKeysWithValues: level.objects
            .filter { $0.side == nil || $0.side == side }
            .map { ($0.id, ObjectState(definition: $0)) })
    }

    func tile(at coordinate: GridCoordinate, excluding excludedID: String? = nil) -> TileState? {
        tiles.values.first {
            $0.id != excludedID && !$0.isBroken && $0.coordinate == coordinate
        }
    }

    func activeObjects(at coordinate: GridCoordinate) -> [ObjectState] {
        objects.values.filter { $0.isActive && $0.coordinate == coordinate }
    }

    func objects(at coordinate: GridCoordinate) -> [ObjectState] {
        objects.values.filter { $0.coordinate == coordinate }
    }

    func containsBlockingObject(at coordinate: GridCoordinate, for tile: TileState, direction: MoveDirection) -> Bool {
        activeObjects(at: coordinate).contains { object in
            switch object.definition.kind {
            case .wall, .movingWall:
                return tile.kind != .shadow
            case .laser:
                return tile.kind != .shadow && tile.kind != .explosive
            case .mirrorGate:
                return tile.kind != .mirror && tile.kind != .shadow
            case .oneWayDoor:
                guard let allowedDirection = object.definition.direction else { return false }
                return direction != allowedDirection && tile.kind != .shadow
            default:
                return false
            }
        }
    }
}

struct GameSnapshot: Codable, Hashable, Sendable {
    let leftWorld: WorldState
    let rightWorld: WorldState
    let moveCount: Int
    let elapsedTime: TimeInterval
    let energy: Int
    let randomStep: Int
    let pendingMirrorMoves: [PendingMirrorMove]
}

struct GameMove: Codable, Hashable, Sendable {
    let tileID: String
    let direction: MoveDirection
    let side: WorldSide
    let timestamp: TimeInterval
}

struct PendingMirrorMove: Codable, Hashable, Sendable {
    let move: GameMove
    let executeAt: TimeInterval
    let sequence: Int
}

struct MoveOutcome: Sendable {
    let didMove: Bool
    let events: [GameEvent]
    let failure: FailureReason?

    static func blocked(_ reason: FailureReason? = nil) -> MoveOutcome {
        MoveOutcome(didMove: false, events: [.movementBlocked], failure: reason)
    }
}
