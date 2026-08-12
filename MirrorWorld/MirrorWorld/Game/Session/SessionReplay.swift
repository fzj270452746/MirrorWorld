import Foundation

struct ReplayMove: Codable, Hashable, Sendable {
    let index: Int
    let tileID: String
    let direction: MoveDirection
    let elapsedTime: TimeInterval
    let energyAfterMove: Int
    let leftCoordinate: GridCoordinate
    let rightCoordinate: GridCoordinate?
    let mirrorRule: MirrorRuleKind
    let eventNames: [String]
}

struct ReplayMarker: Codable, Hashable, Sendable {
    let index: Int
    let title: String
    let detail: String
    let elapsedTime: TimeInterval
}

struct SessionReplay: Codable, Hashable, Sendable {
    let levelID: Int
    let seed: UInt64
    let startedAt: Date
    let completedAt: Date?
    let moves: [ReplayMove]
    let markers: [ReplayMarker]

    var duration: TimeInterval {
        guard let first = moves.first else { return 0 }
        let last = moves.last ?? first
        return max(0, last.elapsedTime - first.elapsedTime)
    }

    var moveCount: Int { moves.count }

    var uniqueTiles: Int {
        Set(moves.map(\.tileID)).count
    }

    var ruleChanges: Int {
        guard moves.count > 1 else { return 0 }
        return zip(moves, moves.dropFirst()).filter { $0.0.mirrorRule != $0.1.mirrorRule }.count
    }

    var eventFrequency: [String: Int] {
        moves.flatMap(\.eventNames).reduce(into: [:]) { result, event in
            result[event, default: 0] += 1
        }
    }

    func frame(at index: Int) -> ReplayMove? {
        moves[safe: index]
    }

    func clipped(to count: Int) -> SessionReplay {
        let clippedMoves = Array(moves.prefix(max(0, count)))
        let lastIndex = clippedMoves.last?.index ?? -1
        return SessionReplay(
            levelID: levelID,
            seed: seed,
            startedAt: startedAt,
            completedAt: clippedMoves.count == moves.count ? completedAt : nil,
            moves: clippedMoves,
            markers: markers.filter { $0.index <= lastIndex }
        )
    }
}

final class SessionReplayRecorder {
    private let levelID: Int
    private let seed: UInt64
    private let startedAt: Date
    private var moves: [ReplayMove] = []
    private var markers: [ReplayMarker] = []
    private var completionDate: Date?

    init(level: LevelDefinition, startedAt: Date = Date()) {
        levelID = level.id
        seed = level.randomSeed
        self.startedAt = startedAt
    }

    var count: Int { moves.count }

    func record(
        move: GameMove,
        level: LevelDefinition,
        elapsedTime: TimeInterval,
        energy: Int,
        leftCoordinate: GridCoordinate,
        rightCoordinate: GridCoordinate?,
        events: [GameEvent]
    ) {
        let eventNames = events.map { ReplayEventName.name(for: $0) }
        moves.append(ReplayMove(
            index: moves.count,
            tileID: move.tileID,
            direction: move.direction,
            elapsedTime: elapsedTime,
            energyAfterMove: energy,
            leftCoordinate: leftCoordinate,
            rightCoordinate: rightCoordinate,
            mirrorRule: level.mirrorRule,
            eventNames: eventNames
        ))
    }

    func mark(title: String, detail: String, elapsedTime: TimeInterval) {
        markers.append(ReplayMarker(index: moves.count, title: title, detail: detail, elapsedTime: elapsedTime))
    }

    func markCompleted(at date: Date = Date()) {
        completionDate = date
    }

    func undoLastMove() {
        guard !moves.isEmpty else { return }
        moves.removeLast()
        markers.removeAll { $0.index >= moves.count }
        completionDate = nil
    }

    func reset(startedAt date: Date = Date()) {
        moves.removeAll(keepingCapacity: true)
        markers.removeAll(keepingCapacity: true)
        completionDate = nil
    }

    func build() -> SessionReplay {
        SessionReplay(
            levelID: levelID,
            seed: seed,
            startedAt: startedAt,
            completedAt: completionDate,
            moves: moves,
            markers: markers
        )
    }
}

enum ReplayEventName {
    static func name(for event: GameEvent) -> String {
        switch event {
        case .tileMoved: return "tile-moved"
        case .tilePushed: return "tile-pushed"
        case .tileTeleported: return "teleport"
        case .tileBroken: return "tile-broken"
        case .tileHidden: return "tile-hidden"
        case .tileRevealed: return "tile-revealed"
        case .tileLocked: return "tile-locked"
        case .tileUnlocked: return "tile-unlocked"
        case .tileCharged: return "tile-charged"
        case .tileSlid: return "tile-slid"
        case .objectActivated: return "object-activated"
        case .objectDeactivated: return "object-deactivated"
        case .objectMoved: return "object-moved"
        case .channelToggled: return "channel-toggled"
        case .portalOpened: return "portal-opened"
        case .mechanismRotated: return "mechanism-rotated"
        case .explosion: return "explosion"
        case .energyChanged: return "energy-changed"
        case .targetSatisfied: return "target-satisfied"
        case .targetReleased: return "target-released"
        case .mirrorQueued: return "mirror-queued"
        case .mirrorExecuted: return "mirror-executed"
        case .mirrorRuleChanged: return "mirror-rule-changed"
        case .movementBlocked: return "movement-blocked"
        case .undo: return "undo"
        case .reset: return "reset"
        case .pause: return "pause"
        case .resume: return "resume"
        case .levelCompleted: return "level-completed"
        case .levelFailed: return "level-failed"
        }
    }
}

struct ReplaySummary: Sendable {
    let headline: String
    let detail: String
    let routeQuality: Double
    let eventHighlights: [String]
}

final class ReplayFormatter {
    func summary(for replay: SessionReplay, level: LevelDefinition) -> ReplaySummary {
        let parQuality = Double(level.parMoves) / Double(max(level.parMoves, replay.moveCount))
        let explorationBonus = min(0.12, Double(replay.uniqueTiles) / Double(max(1, level.tiles.count * 10)))
        let routeQuality = min(1, parQuality * 0.88 + explorationBonus)
        let headline: String
        if replay.moveCount == 0 {
            headline = "The board is waiting for its first decision."
        } else if routeQuality > 0.9 {
            headline = "A remarkably direct reflection."
        } else if routeQuality > 0.65 {
            headline = "A patient route with room to refine."
        } else {
            headline = "A useful exploration of the board."
        }
        var highlights: [String] = []
        if replay.uniqueTiles == 1 { highlights.append("You focused on one tile at a time.") }
        if replay.ruleChanges > 0 { highlights.append("The active mirror rule shifted \(replay.ruleChanges) time(s).") }
        if replay.eventFrequency["tile-slid", default: 0] > 0 { highlights.append("Momentum helped carry at least one route.") }
        if replay.eventFrequency["undo", default: 0] > 0 { highlights.append("Undo kept the experiment reversible.") }
        if highlights.isEmpty { highlights.append("The cleanest route is often the one you can explain afterward.") }
        return ReplaySummary(
            headline: headline,
            detail: "\(replay.moveCount) moves · \(formatTime(replay.duration)) · \(replay.uniqueTiles) tile(s) explored",
            routeQuality: routeQuality,
            eventHighlights: highlights
        )
    }

    func transcript(for replay: SessionReplay) -> String {
        var lines: [String] = [
            "MAHJONG MIRROR REPLAY",
            "LEVEL \(replay.levelID)",
            "SEED \(replay.seed)",
            "MOVES \(replay.moveCount)",
            ""
        ]
        for move in replay.moves {
            let right = move.rightCoordinate?.debugDescription ?? "pending"
            lines.append(String(format: "%03d  %@  %@  L%@  R%@", move.index + 1, move.tileID, move.direction.rawValue, move.leftCoordinate.debugDescription, right))
        }
        return lines.joined(separator: "\n")
    }

    private func formatTime(_ value: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(value) / 60, Int(value) % 60)
    }
}

final class ReplayIntegrityChecker {
    func check(_ replay: SessionReplay, level: LevelDefinition) -> [String] {
        var issues: [String] = []
        if replay.levelID != level.id { issues.append("Replay level identifier does not match the selected level.") }
        if replay.seed != level.randomSeed { issues.append("Replay seed does not match the selected level.") }
        for move in replay.moves {
            if !level.tiles.contains(where: { $0.id == move.tileID }) {
                issues.append("Replay references missing tile \(move.tileID) at step \(move.index + 1).")
            }
            if move.index < 0 { issues.append("Replay contains a negative step index.") }
        }
        if replay.moves.map(\.index) != Array(0..<replay.moves.count) {
            issues.append("Replay step indices are not contiguous.")
        }
        return issues
    }
}
