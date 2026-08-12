import Foundation

enum HintConfidence: String, Codable, Sendable {
    case authored
    case strategic
    case exploratory
}

struct GameHint: Codable, Hashable, Sendable {
    let title: String
    let message: String
    let tileID: String?
    let direction: MoveDirection?
    let confidence: HintConfidence
    let warnsAboutMirror: Bool
}

struct CandidateMove: Hashable, Sendable {
    let tileID: String
    let direction: MoveDirection
    let leftDestination: GridCoordinate
    let rightDestination: GridCoordinate?
    let score: Double
    let reasons: [String]
    let isHazardous: Bool
}

final class SmartHintEngine {
    private let analyzer: BoardAnalyzer
    private let mirrorResolver: MirrorMovementResolver
    private let collisionDetector: TileCollisionDetector

    init(
        analyzer: BoardAnalyzer = BoardAnalyzer(),
        mirrorResolver: MirrorMovementResolver = MirrorMovementResolver(),
        collisionDetector: TileCollisionDetector = TileCollisionDetector()
    ) {
        self.analyzer = analyzer
        self.mirrorResolver = mirrorResolver
        self.collisionDetector = collisionDetector
    }

    func hint(
        level: LevelDefinition,
        leftWorld: WorldState,
        rightWorld: WorldState,
        moveCount: Int
    ) -> GameHint {
        if let tutorial = level.tutorial {
            return GameHint(
                title: "Guided Reflection",
                message: tutorial.message,
                tileID: tutorial.requiredTileID,
                direction: tutorial.requiredDirection,
                confidence: .authored,
                warnsAboutMirror: level.mirrorRule != .perfect
            )
        }
        if let authored = authoredHint(level: level, moveCount: moveCount) {
            return authored
        }
        let candidates = rankedMoves(
            level: level,
            leftWorld: leftWorld,
            rightWorld: rightWorld,
            moveCount: moveCount
        )
        guard let best = candidates.first else {
            return GameHint(
                title: "Read the Board",
                message: level.hint,
                tileID: nil,
                direction: nil,
                confidence: .exploratory,
                warnsAboutMirror: true
            )
        }
        let tileName = best.tileID.replacingOccurrences(of: "-", with: " ").capitalized
        let warning = best.isHazardous ? " This route touches an active mechanism, so watch both worlds." : ""
        let rationale = best.reasons.first.map { " \($0)" } ?? ""
        return GameHint(
            title: "Suggested Move",
            message: "Move \(tileName) \(best.direction.rawValue).\(rationale)\(warning)",
            tileID: best.tileID,
            direction: best.direction,
            confidence: .strategic,
            warnsAboutMirror: level.mirrorRule != .perfect || best.rightDestination == nil
        )
    }

    func rankedMoves(
        level: LevelDefinition,
        leftWorld: WorldState,
        rightWorld: WorldState,
        moveCount: Int
    ) -> [CandidateMove] {
        let leftAnalysis = analyzer.analyze(world: leftWorld, level: level)
        let rightAnalysis = analyzer.analyze(world: rightWorld, level: level)
        var candidates: [CandidateMove] = []

        for tile in leftWorld.tiles.values where !tile.isLocked && !tile.isBroken {
            for direction in MoveDirection.allCases {
                guard let candidate = evaluate(
                    tile: tile,
                    direction: direction,
                    level: level,
                    leftWorld: leftWorld,
                    rightWorld: rightWorld,
                    leftAnalysis: leftAnalysis,
                    rightAnalysis: rightAnalysis,
                    moveCount: moveCount
                ) else { continue }
                candidates.append(candidate)
            }
        }
        return candidates.sorted {
            if $0.score == $1.score {
                if $0.isHazardous != $1.isHazardous { return !$0.isHazardous }
                if $0.tileID != $1.tileID { return $0.tileID < $1.tileID }
                return directionOrder($0.direction) < directionOrder($1.direction)
            }
            return $0.score > $1.score
        }
    }

    private func authoredHint(level: LevelDefinition, moveCount: Int) -> GameHint? {
        guard let solution = level.solution, !solution.isEmpty else { return nil }
        let index = min(moveCount, solution.count - 1)
        let step = solution[index]
        return GameHint(
            title: "Solution Thread",
            message: "Move \(step.tileID.replacingOccurrences(of: "-", with: " ").capitalized) \(step.direction.rawValue). Think through how \(level.mirrorRule.displayName.lowercased()) translates it.",
            tileID: step.tileID,
            direction: step.direction,
            confidence: .authored,
            warnsAboutMirror: level.mirrorRule != .perfect
        )
    }

    private func evaluate(
        tile: TileState,
        direction: MoveDirection,
        level: LevelDefinition,
        leftWorld: WorldState,
        rightWorld: WorldState,
        leftAnalysis: BoardAnalysis,
        rightAnalysis: BoardAnalysis,
        moveCount: Int
    ) -> CandidateMove? {
        let leftDestination = tile.coordinate.moved(direction)
        let leftContext = CollisionContext(
            level: level,
            side: .left,
            world: leftWorld,
            tile: tile,
            destination: leftDestination,
            direction: direction
        )
        if case .blocked = collisionDetector.decision(for: leftContext) { return nil }

        let source = GameMove(tileID: tile.id, direction: direction, side: .left, timestamp: 0)
        let mirror = mirrorResolver.resolve(move: source, level: level, moveIndex: moveCount)
        let immediateMovement = mirror.movements.first { $0.visibility != .ignore }
        var rightDestination: GridCoordinate?
        var rightIsBlocked = false
        if let mirrored = immediateMovement, let rightTile = rightWorld.tiles[tile.id] {
            let destination = rightTile.coordinate.moved(mirrored.direction)
            rightDestination = destination
            let context = CollisionContext(
                level: level,
                side: .right,
                world: rightWorld,
                tile: rightTile,
                destination: destination,
                direction: mirrored.direction
            )
            if case .blocked = collisionDetector.decision(for: context) { rightIsBlocked = true }
        }
        if rightIsBlocked && level.mirrorRule != .broken { return nil }

        let beforeLeft = leftAnalysis.distanceToClosestTarget(from: tile.coordinate, kind: tile.kind) ?? 0
        let afterLeft = leftAnalysis.distanceToClosestTarget(from: leftDestination, kind: tile.kind) ?? 0
        var score = Double(beforeLeft - afterLeft) * 12
        var reasons: [String] = []
        if afterLeft < beforeLeft {
            reasons.append("It shortens the real-world route.")
        }
        if let rightTile = rightWorld.tiles[tile.id], let rightDestination {
            let beforeRight = rightAnalysis.distanceToClosestTarget(from: rightTile.coordinate, kind: tile.kind) ?? 0
            let afterRight = rightAnalysis.distanceToClosestTarget(from: rightDestination, kind: tile.kind) ?? 0
            score += Double(beforeRight - afterRight) * 12
            if afterRight < beforeRight {
                reasons.append("The reflection also approaches its target.")
            }
        }
        let leftCell = leftAnalysis.cell(at: leftDestination)
        let rightCell = rightDestination.flatMap(rightAnalysis.cell(at:))
        let hazardous = isHazardous(leftCell) || isHazardous(rightCell)
        if hazardous { score -= 18 }
        if leftCell?.target != nil { score += 20; reasons.append("It lands on a target ring.") }
        if rightCell?.target != nil { score += 20; reasons.append("The mirror lands on a target ring.") }
        if leftCell?.activeObjectKinds.contains(.portal) == true { score += 4; reasons.append("A portal can reshape the route.") }
        if leftCell?.activeObjectKinds.contains(.pressurePlate) == true { score += 6; reasons.append("It activates a pressure channel.") }
        if leftCell?.activeObjectKinds.contains(.switchButton) == true { score += 6; reasons.append("It toggles linked mechanisms.") }
        if tile.kind == .heavy && direction == tile.lastDirection { score -= 2 }
        if tile.kind == .ice { score += 1 }
        if level.mirrorRule == .delayed && !mirror.movements.isEmpty { score -= 1 }
        if level.mirrorRule == .broken && mirror.movements.isEmpty { score -= 8; reasons.append("This pulse may not reflect.") }

        return CandidateMove(
            tileID: tile.id,
            direction: direction,
            leftDestination: leftDestination,
            rightDestination: rightDestination,
            score: score,
            reasons: reasons,
            isHazardous: hazardous
        )
    }

    private func isHazardous(_ cell: BoardCell?) -> Bool {
        guard let cell else { return false }
        let hazards: Set<BoardObjectKind> = [.laser, .gravityZone, .movingWall, .clock]
        return !cell.activeObjectKinds.isDisjoint(with: hazards)
    }

    private func directionOrder(_ direction: MoveDirection) -> Int {
        switch direction {
        case .up: return 0
        case .right: return 1
        case .down: return 2
        case .left: return 3
        }
    }
}
