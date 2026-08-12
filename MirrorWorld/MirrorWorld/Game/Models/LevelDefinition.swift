import Foundation

struct LevelDefinition: Codable, Hashable, Sendable {
    let id: Int
    let chapter: Int
    let name: String
    let subtitle: String
    let width: Int
    let height: Int
    let moveLimit: Int
    let parMoves: Int
    let timeLimit: TimeInterval?
    let mirrorRule: MirrorRuleKind
    let delay: TimeInterval
    let randomSeed: UInt64
    let tiles: [TileDefinition]
    let targets: [TargetDefinition]
    let objects: [BoardObjectDefinition]
    let hint: String
    let tutorial: TutorialDefinition?
    let solution: [SolutionStep]?

    var boardBounds: ClosedRange<Int> {
        0...(max(width, height) - 1)
    }

    func contains(_ coordinate: GridCoordinate) -> Bool {
        coordinate.column >= 0 && coordinate.column < width &&
        coordinate.row >= 0 && coordinate.row < height
    }
}

struct TileDefinition: Codable, Hashable, Sendable {
    let id: String
    let kind: TileKind
    let left: GridCoordinate
    let right: GridCoordinate
    let locked: Bool

    init(
        id: String,
        kind: TileKind,
        left: GridCoordinate,
        right: GridCoordinate,
        locked: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.left = left
        self.right = right
        self.locked = locked
    }
}

struct TargetDefinition: Codable, Hashable, Sendable {
    let id: String
    let accepts: TileKind?
    let left: GridCoordinate
    let right: GridCoordinate
}

struct BoardObjectDefinition: Codable, Hashable, Sendable {
    let id: String
    let kind: BoardObjectKind
    let side: WorldSide?
    let coordinate: GridCoordinate
    let linkedCoordinate: GridCoordinate?
    let direction: MoveDirection?
    let channel: Int?
    let initiallyActive: Bool

    init(
        id: String,
        kind: BoardObjectKind,
        side: WorldSide? = nil,
        coordinate: GridCoordinate,
        linkedCoordinate: GridCoordinate? = nil,
        direction: MoveDirection? = nil,
        channel: Int? = nil,
        initiallyActive: Bool = true
    ) {
        self.id = id
        self.kind = kind
        self.side = side
        self.coordinate = coordinate
        self.linkedCoordinate = linkedCoordinate
        self.direction = direction
        self.channel = channel
        self.initiallyActive = initiallyActive
    }
}

struct TutorialDefinition: Codable, Hashable, Sendable {
    let focus: String
    let message: String
    let requiredTileID: String?
    let requiredDirection: MoveDirection?
}

struct SolutionStep: Codable, Hashable, Sendable {
    let tileID: String
    let direction: MoveDirection
}
