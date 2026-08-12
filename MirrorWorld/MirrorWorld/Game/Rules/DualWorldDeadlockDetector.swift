import Foundation

struct LegalDualMove: Hashable, Sendable {
    let tileID: String
    let sourceDirection: MoveDirection
    let reflectedDirections: [MoveDirection]
    let includesDelay: Bool
    let risk: Int
}

struct DeadlockAssessment: Sendable {
    let isDeadlocked: Bool
    let legalMoves: [LegalDualMove]
    let strandedTileIDs: Set<String>
    let unreachableTargetIDs: Set<String>

    var safestMove: LegalDualMove? {
        legalMoves.min {
            if $0.risk == $1.risk { return $0.tileID < $1.tileID }
            return $0.risk < $1.risk
        }
    }
}

final class DualWorldDeadlockDetector {
    private let collisionDetector: TileCollisionDetector
    private let movementResolver: MirrorMovementResolver
    private let boardAnalyzer: BoardAnalyzer

    init(
        collisionDetector: TileCollisionDetector = TileCollisionDetector(),
        movementResolver: MirrorMovementResolver = MirrorMovementResolver(),
        boardAnalyzer: BoardAnalyzer = BoardAnalyzer()
    ) {
        self.collisionDetector = collisionDetector
        self.movementResolver = movementResolver
        self.boardAnalyzer = boardAnalyzer
    }

    func assess(
        level: LevelDefinition,
        leftWorld: WorldState,
        rightWorld: WorldState,
        moveIndex: Int,
        pendingReflections: Int
    ) -> DeadlockAssessment {
        let legalMoves = legalMoves(
            level: level,
            leftWorld: leftWorld,
            rightWorld: rightWorld,
            moveIndex: moveIndex
        )
        let leftAnalysis = boardAnalyzer.analyze(world: leftWorld, level: level)
        let rightAnalysis = boardAnalyzer.analyze(world: rightWorld, level: level)
        var stranded: Set<String> = []
        for tile in leftWorld.tiles.values {
            let leftReachable = leftAnalysis.reachableCoordinates(for: tile.id)
            let rightReachable = rightAnalysis.reachableCoordinates(for: tile.id)
            if leftReachable.count <= 1 || rightReachable.count <= 1 {
                stranded.insert(tile.id)
            }
        }
        var unreachableTargets: Set<String> = []
        for target in level.targets {
            let leftCoordinate = target.left
            let rightCoordinate = target.right
            let matchingIDs = level.tiles.filter { target.accepts == nil || $0.kind == target.accepts }.map(\.id)
            let leftCanReach = matchingIDs.contains { leftAnalysis.reachableCoordinates(for: $0).contains(leftCoordinate) }
            let rightCanReach = matchingIDs.contains { rightAnalysis.reachableCoordinates(for: $0).contains(rightCoordinate) }
            if !leftCanReach || !rightCanReach { unreachableTargets.insert(target.id) }
        }
        return DeadlockAssessment(
            isDeadlocked: legalMoves.isEmpty && pendingReflections == 0,
            legalMoves: legalMoves,
            strandedTileIDs: stranded,
            unreachableTargetIDs: unreachableTargets
        )
    }

    func legalMoves(
        level: LevelDefinition,
        leftWorld: WorldState,
        rightWorld: WorldState,
        moveIndex: Int
    ) -> [LegalDualMove] {
        var moves: [LegalDualMove] = []
        for leftTile in leftWorld.tiles.values where !leftTile.isLocked && !leftTile.isBroken {
            for direction in MoveDirection.allCases {
                let leftDestination = leftTile.coordinate.moved(direction)
                let leftContext = CollisionContext(
                    level: level,
                    side: .left,
                    world: leftWorld,
                    tile: leftTile,
                    destination: leftDestination,
                    direction: direction
                )
                if case .blocked = collisionDetector.decision(for: leftContext) { continue }
                let sourceMove = GameMove(tileID: leftTile.id, direction: direction, side: .left, timestamp: 0)
                let resolution = movementResolver.resolve(move: sourceMove, level: level, moveIndex: moveIndex)
                var mirrorIsLegal = true
                var risk = riskScore(at: leftDestination, tile: leftTile, world: leftWorld)
                for reflected in resolution.movements where reflected.visibility != .ignore {
                    guard let rightTile = rightWorld.tiles[leftTile.id] else {
                        mirrorIsLegal = false
                        break
                    }
                    let rightDestination = rightTile.coordinate.moved(reflected.direction)
                    let rightContext = CollisionContext(
                        level: level,
                        side: .right,
                        world: rightWorld,
                        tile: rightTile,
                        destination: rightDestination,
                        direction: reflected.direction
                    )
                    if case .blocked = collisionDetector.decision(for: rightContext) {
                        if level.mirrorRule != .broken {
                            mirrorIsLegal = false
                            break
                        }
                    }
                    risk += riskScore(at: rightDestination, tile: rightTile, world: rightWorld)
                    if reflected.delay > 0 { risk += 1 }
                }
                if mirrorIsLegal {
                    moves.append(LegalDualMove(
                        tileID: leftTile.id,
                        sourceDirection: direction,
                        reflectedDirections: resolution.movements.map(\.direction),
                        includesDelay: resolution.movements.contains { $0.delay > 0 },
                        risk: risk
                    ))
                }
            }
        }
        return moves.sorted {
            if $0.risk == $1.risk {
                if $0.tileID == $1.tileID { return order($0.sourceDirection) < order($1.sourceDirection) }
                return $0.tileID < $1.tileID
            }
            return $0.risk < $1.risk
        }
    }

    private func riskScore(at coordinate: GridCoordinate, tile: TileState, world: WorldState) -> Int {
        var risk = 0
        for object in world.activeObjects(at: coordinate) {
            switch object.definition.kind {
            case .laser:
                risk += tile.kind == .shadow || tile.kind == .explosive ? 1 : 8
            case .movingWall:
                risk += 6
            case .gravityZone, .spring, .conveyor, .rotatingPlatform:
                risk += 2
            case .fog:
                risk += tile.kind == .shadow ? 0 : 1
            case .portal, .clock, .magneticField, .iceFloor, .mirrorGate, .oneWayDoor,
                 .switchButton, .pressurePlate, .wall:
                break
            }
        }
        return risk
    }

    private func order(_ direction: MoveDirection) -> Int {
        switch direction {
        case .up: return 0
        case .right: return 1
        case .down: return 2
        case .left: return 3
        }
    }
}
