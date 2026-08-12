import Foundation

final class ProceduralLevelBuilder {
    func buildLevels(from chapter: ChapterBlueprint) -> [LevelDefinition] {
        chapter.levelRange.map { buildLevel(id: $0, chapter: chapter) }
    }

    private func buildLevel(id: Int, chapter: ChapterBlueprint) -> LevelDefinition {
        let random = SeededRandom(seed: UInt64(id * 7_919 + chapter.id * 101))
        let localIndex = id - chapter.startLevel
        let size = chapter.boardSizes[localIndex % chapter.boardSizes.count]
        let rule = chapter.rules[localIndex % chapter.rules.count]
        let tileCount = min(1 + localIndex / 5, min(4, max(1, size - 3)))
        let solutionLength = min(3 + localIndex / 3, 9)
        let generated = buildTilesAndTargets(
            count: tileCount,
            size: size,
            solutionLength: solutionLength,
            rule: rule,
            random: random
        )
        let objects = buildObjects(
            chapter: chapter,
            levelID: id,
            size: size,
            occupied: generated.occupied,
            random: random
        )
        let delay: TimeInterval = rule == .delayed ? 0.7 : 0
        let timeLimit: TimeInterval? = chapter.id >= 7 ? Double(50 + size * 5) : nil
        let parMoves = generated.solutionMoveCount
        return LevelDefinition(
            id: id,
            chapter: chapter.id,
            name: levelName(id: id, rule: rule),
            subtitle: levelSubtitle(rule: rule, localIndex: localIndex),
            width: size,
            height: size,
            moveLimit: max(chapter.baseMoveLimit + localIndex / 4, parMoves + 3),
            parMoves: parMoves,
            timeLimit: timeLimit,
            mirrorRule: rule,
            delay: delay,
            randomSeed: UInt64(id * 104_729),
            tiles: generated.tiles,
            targets: generated.targets,
            objects: objects,
            hint: hint(rule: rule, objects: objects),
            tutorial: nil,
            solution: nil
        )
    }

    private func buildTilesAndTargets(
        count: Int,
        size: Int,
        solutionLength: Int,
        rule: MirrorRuleKind,
        random: SeededRandom
    ) -> (tiles: [TileDefinition], targets: [TargetDefinition], occupied: Set<GridCoordinate>, solutionMoveCount: Int) {
        var tiles: [TileDefinition] = []
        var targets: [TargetDefinition] = []
        var occupied: Set<GridCoordinate> = []
        var totalMoves = 0
        for index in 0..<count {
            let row = min(size - 2, 1 + index)
            let leftStart = GridCoordinate(column: 1, row: row)
            let rightStart = initialRightCoordinate(left: leftStart, size: size, rule: rule)
            let horizontalDistance = min(size - 2, max(1, solutionLength - index))
            let verticalDistance = (index + solutionLength) % 2
            let leftTarget = GridCoordinate(
                column: min(size - 1, leftStart.column + horizontalDistance),
                row: min(size - 1, leftStart.row + verticalDistance)
            )
            let rightTarget = targetRightCoordinate(
                start: rightStart,
                horizontalDistance: horizontalDistance,
                verticalDistance: verticalDistance,
                size: size,
                rule: rule
            )
            let kindPool: [TileKind] = [.simple, .heavy, .ice, .sticky, .metal, .glass, .shadow, .mirror, .teleport, .explosive]
            let unlockedCount = min(kindPool.count, max(1, 1 + (solutionLength + index) / 3))
            let kind = random.element(from: Array(kindPool.prefix(unlockedCount))) ?? .simple
            let tileID = "tile-\(index + 1)"
            tiles.append(TileDefinition(id: tileID, kind: kind, left: leftStart, right: rightStart))
            targets.append(TargetDefinition(id: "target-\(index + 1)", accepts: kind, left: leftTarget, right: rightTarget))
            occupied.formUnion([leftStart, rightStart, leftTarget, rightTarget])
            totalMoves += horizontalDistance + verticalDistance
        }
        return (tiles, targets, occupied, max(1, totalMoves))
    }

    private func initialRightCoordinate(left: GridCoordinate, size: Int, rule: MirrorRuleKind) -> GridCoordinate {
        switch rule {
        case .horizontal:
            return left.mirroredHorizontally(boardWidth: size)
        case .vertical:
            return left.mirroredVertically(boardHeight: size)
        default:
            return left
        }
    }

    private func targetRightCoordinate(
        start: GridCoordinate,
        horizontalDistance: Int,
        verticalDistance: Int,
        size: Int,
        rule: MirrorRuleKind
    ) -> GridCoordinate {
        let horizontalDirection: MoveDirection = rule == .horizontal ? .left : (rule == .rotated ? .down : .right)
        let verticalDirection: MoveDirection = rule == .vertical ? .down : (rule == .rotated ? .right : .up)
        var coordinate = start
        for _ in 0..<horizontalDistance {
            let candidate = coordinate.moved(horizontalDirection)
            if isInside(candidate, size: size) { coordinate = candidate }
        }
        for _ in 0..<verticalDistance {
            let candidate = coordinate.moved(verticalDirection)
            if isInside(candidate, size: size) { coordinate = candidate }
        }
        return coordinate
    }

    private func buildObjects(
        chapter: ChapterBlueprint,
        levelID: Int,
        size: Int,
        occupied: Set<GridCoordinate>,
        random: SeededRandom
    ) -> [BoardObjectDefinition] {
        guard !chapter.objectKinds.isEmpty, levelID % 3 != 0 else { return [] }
        let desiredCount = min(1 + chapter.id / 2, 4)
        var objects: [BoardObjectDefinition] = []
        var reserved = occupied
        for index in 0..<desiredCount {
            guard let kind = random.element(from: chapter.objectKinds) else { continue }
            guard let coordinate = freeCoordinate(size: size, reserved: reserved, random: random) else { continue }
            reserved.insert(coordinate)
            let linked = kind == .portal ? freeCoordinate(size: size, reserved: reserved, random: random) : nil
            if let linked { reserved.insert(linked) }
            objects.append(BoardObjectDefinition(
                id: "object-\(index + 1)",
                kind: kind,
                coordinate: coordinate,
                linkedCoordinate: linked,
                direction: random.element(from: MoveDirection.allCases),
                channel: index % 2,
                initiallyActive: kind != .movingWall || index % 2 == 0
            ))
        }
        return objects
    }

    private func freeCoordinate(size: Int, reserved: Set<GridCoordinate>, random: SeededRandom) -> GridCoordinate? {
        let candidates = (0..<size).flatMap { row in
            (0..<size).map { GridCoordinate(column: $0, row: row) }
        }.filter { !reserved.contains($0) }
        return random.element(from: candidates)
    }

    private func isInside(_ coordinate: GridCoordinate, size: Int) -> Bool {
        coordinate.column >= 0 && coordinate.column < size && coordinate.row >= 0 && coordinate.row < size
    }

    private func levelName(id: Int, rule: MirrorRuleKind) -> String {
        let nouns = ["Pulse", "Passage", "Parallax", "Chamber", "Circuit", "Threshold", "Prism", "Labyrinth"]
        return "\(nouns[id % nouns.count]) \(String(format: "%03d", id))"
    }

    private func levelSubtitle(rule: MirrorRuleKind, localIndex: Int) -> String {
        let stages = ["Observe the pattern", "Find the shared route", "Balance both outcomes", "Break the obvious path"]
        return "\(rule.displayName) · \(stages[localIndex % stages.count])"
    }

    private func hint(rule: MirrorRuleKind, objects: [BoardObjectDefinition]) -> String {
        if let object = objects.first {
            return "Account for the \(object.kind.rawValue) before committing the mirrored route."
        }
        return rule.explanation
    }
}
