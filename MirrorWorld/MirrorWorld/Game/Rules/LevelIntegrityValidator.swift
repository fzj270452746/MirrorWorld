import Foundation

enum LevelValidationSeverity: Int, Codable, Comparable, Sendable {
    case information
    case warning
    case error
    case fatal

    static func < (lhs: LevelValidationSeverity, rhs: LevelValidationSeverity) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

enum LevelValidationCode: String, Codable, Sendable {
    case invalidIdentifier
    case invalidBoardSize
    case invalidMoveLimit
    case invalidParMoves
    case invalidTimeLimit
    case duplicateTileIdentifier
    case duplicateTargetIdentifier
    case duplicateObjectIdentifier
    case tileOutsideBoard
    case targetOutsideBoard
    case objectOutsideBoard
    case overlappingTiles
    case targetWithoutTileKind
    case missingTargetForTile
    case unreachableTarget
    case invalidPortalDestination
    case portalDestinationBlocked
    case missingChannel
    case channelWithoutReceiver
    case directionalObjectMissingDirection
    case delayedRuleMissingDelay
    case unexpectedDelay
    case tutorialRequirementInvalid
    case solutionTileMissing
    case solutionExceedsMoveLimit
    case unsafeInitialPosition
    case noPlayableTiles
    case unsatisfiedInitialState
}

struct LevelValidationIssue: Codable, Hashable, Sendable {
    let severity: LevelValidationSeverity
    let code: LevelValidationCode
    let message: String
    let levelID: Int
    let relatedIdentifier: String?
    let coordinate: GridCoordinate?
}

struct LevelValidationReport: Codable, Sendable {
    let levelID: Int
    let issues: [LevelValidationIssue]

    var isPlayable: Bool {
        !issues.contains { $0.severity >= .fatal }
    }

    var hasErrors: Bool {
        issues.contains { $0.severity >= .error }
    }

    var highestSeverity: LevelValidationSeverity? {
        issues.map(\.severity).max()
    }

    var summary: String {
        if issues.isEmpty { return "Level \(levelID) passed every integrity check." }
        let grouped = Dictionary(grouping: issues, by: \.severity)
        let fatalCount = grouped[.fatal]?.count ?? 0
        let errorCount = grouped[.error]?.count ?? 0
        let warningCount = grouped[.warning]?.count ?? 0
        return "Level \(levelID): \(fatalCount) fatal, \(errorCount) errors, \(warningCount) warnings."
    }
}

final class LevelIntegrityValidator {
    private let boardAnalyzer: BoardAnalyzer

    init(boardAnalyzer: BoardAnalyzer = BoardAnalyzer()) {
        self.boardAnalyzer = boardAnalyzer
    }

    func validate(_ level: LevelDefinition) -> LevelValidationReport {
        var issues: [LevelValidationIssue] = []
        validateMetadata(level, issues: &issues)
        validateIdentifiers(level, issues: &issues)
        validateCoordinates(level, issues: &issues)
        validateTargets(level, issues: &issues)
        validateObjects(level, issues: &issues)
        validateRuleConfiguration(level, issues: &issues)
        validateTutorial(level, issues: &issues)
        validateSolution(level, issues: &issues)
        validateReachability(level, issues: &issues)
        return LevelValidationReport(levelID: level.id, issues: issues.sorted(by: issueSort))
    }

    func validate(_ levels: [LevelDefinition]) -> [LevelValidationReport] {
        levels.map(validate)
    }

    private func validateMetadata(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        if level.id <= 0 {
            append(.fatal, .invalidIdentifier, "Level identifiers must be positive.", level, to: &issues)
        }
        if level.width < 3 || level.height < 3 || level.width > 12 || level.height > 12 {
            append(.fatal, .invalidBoardSize, "Board dimensions must be between 3 and 12 cells.", level, to: &issues)
        }
        if level.moveLimit <= 0 {
            append(.fatal, .invalidMoveLimit, "Move limit must be greater than zero.", level, to: &issues)
        }
        if level.parMoves <= 0 || level.parMoves > level.moveLimit {
            append(.error, .invalidParMoves, "Par moves must be positive and no greater than the move limit.", level, to: &issues)
        }
        if let timeLimit = level.timeLimit, timeLimit < 10 {
            append(.warning, .invalidTimeLimit, "Time limits below ten seconds may be inaccessible.", level, to: &issues)
        }
        if level.tiles.isEmpty {
            append(.fatal, .noPlayableTiles, "A puzzle needs at least one tile.", level, to: &issues)
        }
    }

    private func validateIdentifiers(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        findDuplicates(level.tiles.map(\.id)).forEach {
            append(.fatal, .duplicateTileIdentifier, "Tile identifier \($0) is duplicated.", level, related: $0, to: &issues)
        }
        findDuplicates(level.targets.map(\.id)).forEach {
            append(.fatal, .duplicateTargetIdentifier, "Target identifier \($0) is duplicated.", level, related: $0, to: &issues)
        }
        findDuplicates(level.objects.map(\.id)).forEach {
            append(.fatal, .duplicateObjectIdentifier, "Object identifier \($0) is duplicated.", level, related: $0, to: &issues)
        }
    }

    private func validateCoordinates(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        for tile in level.tiles {
            for coordinate in [tile.left, tile.right] where !level.contains(coordinate) {
                append(.fatal, .tileOutsideBoard, "Tile \(tile.id) starts outside the board.", level, related: tile.id, coordinate: coordinate, to: &issues)
            }
        }
        for side in WorldSide.allCases {
            let starts = level.tiles.map { side == .left ? $0.left : $0.right }
            findDuplicateCoordinates(starts).forEach {
                append(.fatal, .overlappingTiles, "Multiple tiles overlap in the \(side.rawValue) world.", level, coordinate: $0, to: &issues)
            }
        }
        for target in level.targets {
            for coordinate in [target.left, target.right] where !level.contains(coordinate) {
                append(.fatal, .targetOutsideBoard, "Target \(target.id) is outside the board.", level, related: target.id, coordinate: coordinate, to: &issues)
            }
        }
        for object in level.objects where !level.contains(object.coordinate) {
            append(.fatal, .objectOutsideBoard, "Object \(object.id) is outside the board.", level, related: object.id, coordinate: object.coordinate, to: &issues)
        }
    }

    private func validateTargets(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        let targetKinds = level.targets.compactMap(\.accepts)
        let tileKinds = level.tiles.map(\.kind)
        for kind in Set(tileKinds) where !targetKinds.contains(kind) && !level.targets.contains(where: { $0.accepts == nil }) {
            append(.warning, .missingTargetForTile, "No target accepts the \(kind.displayName) tile type.", level, related: kind.rawValue, to: &issues)
        }
        if level.targets.isEmpty {
            append(.fatal, .unsatisfiedInitialState, "A puzzle needs at least one target.", level, to: &issues)
        }
    }

    private func validateObjects(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        let directionalKinds: Set<BoardObjectKind> = [.oneWayDoor, .rotatingPlatform, .spring, .conveyor, .laser, .movingWall]
        let channelKinds: Set<BoardObjectKind> = [.switchButton, .pressurePlate]
        for object in level.objects {
            if directionalKinds.contains(object.kind), object.direction == nil {
                append(.warning, .directionalObjectMissingDirection, "Object \(object.id) uses its default direction.", level, related: object.id, coordinate: object.coordinate, to: &issues)
            }
            if channelKinds.contains(object.kind), object.channel == nil {
                append(.warning, .missingChannel, "Trigger \(object.id) has no channel.", level, related: object.id, coordinate: object.coordinate, to: &issues)
            }
            if object.kind == .portal {
                guard let destination = object.linkedCoordinate else {
                    append(.error, .invalidPortalDestination, "Portal \(object.id) has no destination.", level, related: object.id, coordinate: object.coordinate, to: &issues)
                    continue
                }
                if !level.contains(destination) {
                    append(.fatal, .invalidPortalDestination, "Portal \(object.id) exits outside the board.", level, related: object.id, coordinate: destination, to: &issues)
                }
                if level.objects.contains(where: { $0.coordinate == destination && $0.kind == .wall && $0.initiallyActive }) {
                    append(.error, .portalDestinationBlocked, "Portal \(object.id) exits into an active wall.", level, related: object.id, coordinate: destination, to: &issues)
                }
            }
        }
        let triggers = level.objects.filter { channelKinds.contains($0.kind) }
        for trigger in triggers {
            guard let channel = trigger.channel else { continue }
            let receivers = level.objects.filter { $0.channel == channel && $0.id != trigger.id }
            if receivers.isEmpty {
                append(.information, .channelWithoutReceiver, "Channel \(channel) has no linked receiver.", level, related: trigger.id, to: &issues)
            }
        }
    }

    private func validateRuleConfiguration(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        if level.mirrorRule == .delayed && level.delay <= 0 {
            append(.fatal, .delayedRuleMissingDelay, "Delayed mirror levels need a positive delay.", level, to: &issues)
        }
        if level.mirrorRule != .delayed && level.delay > 0 {
            append(.information, .unexpectedDelay, "The configured delay is unused by this mirror rule.", level, to: &issues)
        }
    }

    private func validateTutorial(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        guard let tutorial = level.tutorial else { return }
        if let tileID = tutorial.requiredTileID, !level.tiles.contains(where: { $0.id == tileID }) {
            append(.error, .tutorialRequirementInvalid, "Tutorial references missing tile \(tileID).", level, related: tileID, to: &issues)
        }
        if tutorial.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            append(.warning, .tutorialRequirementInvalid, "Tutorial message is empty.", level, to: &issues)
        }
    }

    private func validateSolution(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        guard let solution = level.solution else { return }
        if solution.count > level.moveLimit {
            append(.error, .solutionExceedsMoveLimit, "The authored solution exceeds the move limit.", level, to: &issues)
        }
        for step in solution where !level.tiles.contains(where: { $0.id == step.tileID }) {
            append(.fatal, .solutionTileMissing, "Solution references missing tile \(step.tileID).", level, related: step.tileID, to: &issues)
        }
    }

    private func validateReachability(_ level: LevelDefinition, issues: inout [LevelValidationIssue]) {
        for side in WorldSide.allCases {
            let world = WorldState(side: side, level: level)
            let analysis = boardAnalyzer.analyze(world: world, level: level)
            for target in level.targets {
                let targetCoordinate = side == .left ? target.left : target.right
                let candidates = world.tiles.values.filter { target.accepts == nil || target.accepts == $0.kind }
                let reachable = candidates.contains { analysis.reachableCoordinates(for: $0.id).contains(targetCoordinate) }
                if !reachable {
                    append(.warning, .unreachableTarget, "Target \(target.id) may be unreachable in the \(side.rawValue) world.", level, related: target.id, coordinate: targetCoordinate, to: &issues)
                }
            }
            for tile in world.tiles.values {
                let activeObjects = world.activeObjects(at: tile.coordinate)
                if activeObjects.contains(where: { $0.definition.kind == .laser }) && tile.kind.isFragile {
                    append(.error, .unsafeInitialPosition, "Fragile tile \(tile.id) starts on a laser.", level, related: tile.id, coordinate: tile.coordinate, to: &issues)
                }
            }
        }
    }

    private func findDuplicates(_ values: [String]) -> [String] {
        Dictionary(grouping: values, by: { $0 }).filter { $0.value.count > 1 }.map(\.key).sorted()
    }

    private func findDuplicateCoordinates(_ values: [GridCoordinate]) -> [GridCoordinate] {
        Dictionary(grouping: values, by: { $0 }).filter { $0.value.count > 1 }.map(\.key)
    }

    private func issueSort(_ lhs: LevelValidationIssue, _ rhs: LevelValidationIssue) -> Bool {
        if lhs.severity != rhs.severity { return lhs.severity > rhs.severity }
        if lhs.code != rhs.code { return lhs.code.rawValue < rhs.code.rawValue }
        return lhs.message < rhs.message
    }

    private func append(
        _ severity: LevelValidationSeverity,
        _ code: LevelValidationCode,
        _ message: String,
        _ level: LevelDefinition,
        related: String? = nil,
        coordinate: GridCoordinate? = nil,
        to issues: inout [LevelValidationIssue]
    ) {
        issues.append(LevelValidationIssue(
            severity: severity,
            code: code,
            message: message,
            levelID: level.id,
            relatedIdentifier: related,
            coordinate: coordinate
        ))
    }
}
