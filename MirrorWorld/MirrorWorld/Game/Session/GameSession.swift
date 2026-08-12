import Foundation

protocol GameSessionDelegate: AnyObject {
    func gameSession(_ session: GameSession, didProduce events: [GameEvent])
    func gameSession(_ session: GameSession, didUpdate progress: SessionProgress)
}

struct SessionProgress: Sendable {
    let level: LevelDefinition
    let moveCount: Int
    let undoCount: Int
    let elapsedTime: TimeInterval
    let energy: Int
    let pendingReflections: Int
    let remainingTargets: Int
    let phase: GamePhase
}

final class GameSession {
    let level: LevelDefinition
    weak var delegate: GameSessionDelegate?

    private(set) var leftWorld: WorldState
    private(set) var rightWorld: WorldState
    private(set) var moveCount = 0
    private(set) var undoCount = 0
    private(set) var elapsedTime: TimeInterval = 0
    private(set) var energy: Int
    private(set) var isComplete = false
    private(set) var failure: FailureReason?
    private(set) var lastEvents: [GameEvent] = []
    private(set) var stateMachine = GameStateMachine()

    private let movementResolver: MirrorMovementResolver
    private let delayScheduler: MirrorDelayScheduler
    private let collisionDetector: TileCollisionDetector
    private let interactionResolver: BoardInteractionResolver
    private let validator: DualWorldValidator
    private let hintEngine: SmartHintEngine
    private let environmentController: WorldEnvironmentController
    private let deadlockDetector: DualWorldDeadlockDetector
    private var replayRecorder: SessionReplayRecorder
    private var snapshots: [GameSnapshot] = []
    private var randomStep = 0
    private var isProcessingMirror = false

    var progress: SessionProgress {
        let targets = validator.remainingTargets(world: leftWorld, side: .left, level: level).count +
            validator.remainingTargets(world: rightWorld, side: .right, level: level).count
        return SessionProgress(
            level: level,
            moveCount: moveCount,
            undoCount: undoCount,
            elapsedTime: elapsedTime,
            energy: energy,
            pendingReflections: delayScheduler.pending.count,
            remainingTargets: targets,
            phase: stateMachine.phase
        )
    }

    init(
        level: LevelDefinition,
        movementResolver: MirrorMovementResolver = MirrorMovementResolver(),
        delayScheduler: MirrorDelayScheduler = MirrorDelayScheduler(),
        collisionDetector: TileCollisionDetector = TileCollisionDetector(),
        interactionResolver: BoardInteractionResolver = BoardInteractionResolver(),
        validator: DualWorldValidator = DualWorldValidator(),
        hintEngine: SmartHintEngine = SmartHintEngine(),
        environmentController: WorldEnvironmentController = WorldEnvironmentController(),
        deadlockDetector: DualWorldDeadlockDetector = DualWorldDeadlockDetector()
    ) {
        self.level = level
        self.leftWorld = WorldState(side: .left, level: level)
        self.rightWorld = WorldState(side: .right, level: level)
        self.energy = max(8, level.width * level.height)
        self.movementResolver = movementResolver
        self.delayScheduler = delayScheduler
        self.collisionDetector = collisionDetector
        self.interactionResolver = interactionResolver
        self.validator = validator
        self.hintEngine = hintEngine
        self.environmentController = environmentController
        self.deadlockDetector = deadlockDetector
        self.replayRecorder = SessionReplayRecorder(level: level)
        self.stateMachine = GameStateMachine()
        stateMachine.enter(.idle)
    }

    func beginDragging() {
        guard !isComplete, failure == nil, stateMachine.phase != .paused else { return }
        stateMachine.enter(.dragging)
        publish()
    }

    @discardableResult
    func makeMove(tileID: String, direction: MoveDirection, now: TimeInterval? = nil) -> MoveOutcome {
        guard !isComplete, failure == nil, stateMachine.phase != .paused else { return .blocked(failure) }
        guard moveCount < level.moveLimit else {
            fail(.moveLimit)
            return .blocked(.moveLimit)
        }
        guard leftWorld.tiles[tileID] != nil else { return .blocked() }
        let timestamp = now ?? elapsedTime
        let sourceMove = GameMove(tileID: tileID, direction: direction, side: .left, timestamp: timestamp)
        let snapshot = currentSnapshot()
        stateMachine.enter(.moving)
        var events: [GameEvent] = []
        guard apply(sourceMove, to: &leftWorld, events: &events, automaticMovesRemaining: 4) else {
            stateMachine.enter(.idle)
            if let failure {
                fail(failure)
                return MoveOutcome(didMove: false, events: [.levelFailed(failure)], failure: failure)
            }
            publish(events: events)
            return MoveOutcome.blocked()
        }
        snapshots.append(snapshot)
        moveCount += 1
        energy = max(0, energy - (leftWorld.tiles[tileID]?.kind.movementCost ?? 1))
        stateMachine.enter(.reflecting)
        let resolution = movementResolver.resolve(move: sourceMove, level: level, moveIndex: randomStep)
        randomStep += 1
        if resolution.rule != level.mirrorRule || level.mirrorRule == .random {
            events.append(.mirrorRuleChanged(resolution.rule))
        }
        for movement in resolution.movements {
            if movement.visibility == .ignore { continue }
            if movement.delay > 0 {
                delayScheduler.schedule(movement, tileID: tileID, now: elapsedTime)
                events.append(.mirrorQueued(delay: movement.delay))
            } else {
                let mirrorMove = GameMove(tileID: tileID, direction: movement.direction, side: .right, timestamp: timestamp)
                isProcessingMirror = true
                let didMove = apply(mirrorMove, to: &rightWorld, events: &events, automaticMovesRemaining: 4)
                isProcessingMirror = false
                if !didMove {
                    restore(snapshot)
                    fail(.mirrorConflict)
                    return MoveOutcome(didMove: false, events: [.levelFailed(.mirrorConflict)], failure: .mirrorConflict)
                }
                if movement.visibility == .fadeAfterMove {
                    rightWorld.tiles.updateValueIfPresent({ $0.isVisible = false }, forKey: tileID)
                    events.append(.tileHidden(side: .right, tileID: tileID))
                }
            }
        }
        if resolution.movements.contains(where: { $0.delay > 0 }) {
            stateMachine.enter(.delayed)
        } else {
            stateMachine.enter(.idle)
        }
        replayRecorder.record(
            move: sourceMove,
            level: level,
            elapsedTime: elapsedTime,
            energy: energy,
            leftCoordinate: leftWorld.tiles[tileID]?.coordinate ?? GridCoordinate(column: 0, row: 0),
            rightCoordinate: rightWorld.tiles[tileID]?.coordinate,
            events: events
        )
        events.append(contentsOf: completionEvents())
        if !isComplete, failure == nil, delayScheduler.pending.isEmpty {
            let assessment = deadlockDetector.assess(
                level: level,
                leftWorld: leftWorld,
                rightWorld: rightWorld,
                moveIndex: randomStep,
                pendingReflections: delayScheduler.pending.count
            )
            if assessment.isDeadlocked {
                fail(.deadlock)
            }
        }
        publish(events: events)
        return MoveOutcome(didMove: true, events: events, failure: failure)
    }

    func update(deltaTime: TimeInterval) {
        guard !isComplete, failure == nil, stateMachine.phase != .paused else { return }
        let safeDelta = min(max(deltaTime, 0), 0.2)
        elapsedTime += safeDelta
        if let timeLimit = level.timeLimit, elapsedTime >= timeLimit {
            fail(.timeLimit)
            return
        }
        let leftEnvironment = environmentController.update(world: &leftWorld, level: level, elapsedTime: elapsedTime)
        let rightEnvironment = environmentController.update(world: &rightWorld, level: level, elapsedTime: elapsedTime)
        let environmentEvents = leftEnvironment.events + rightEnvironment.events
        if let environmentFailure = leftEnvironment.failure ?? rightEnvironment.failure {
            fail(environmentFailure)
            return
        }
        if !environmentEvents.isEmpty {
            publish(events: environmentEvents)
        }
        for pending in delayScheduler.popReady(at: elapsedTime) {
            var events: [GameEvent] = []
            isProcessingMirror = true
            let didMove = apply(pending.move, to: &rightWorld, events: &events, automaticMovesRemaining: 4)
            isProcessingMirror = false
            if !didMove {
                fail(.mirrorConflict)
                return
            }
            events.append(.mirrorExecuted)
            events.append(contentsOf: completionEvents())
            publish(events: events)
        }
        if delayScheduler.pending.isEmpty && !isComplete {
            stateMachine.enter(.idle)
        }
        publish()
    }

    @discardableResult
    func undo() -> Bool {
        guard let snapshot = snapshots.popLast(), !isComplete else { return false }
        restore(snapshot)
        undoCount += 1
        replayRecorder.undoLastMove()
        delayScheduler.reset()
        environmentController.resetTransientState(world: &leftWorld)
        environmentController.resetTransientState(world: &rightWorld)
        stateMachine.enter(.idle)
        publish(events: [.undo])
        return true
    }

    func reset() {
        leftWorld = WorldState(side: .left, level: level)
        rightWorld = WorldState(side: .right, level: level)
        moveCount = 0
        undoCount = 0
        elapsedTime = 0
        energy = max(8, level.width * level.height)
        isComplete = false
        failure = nil
        randomStep = 0
        replayRecorder = SessionReplayRecorder(level: level)
        snapshots.removeAll(keepingCapacity: true)
        delayScheduler.reset()
        stateMachine.enter(.idle)
        publish(events: [.reset])
    }

    func pause() {
        guard !isComplete, failure == nil, stateMachine.phase != .paused else { return }
        stateMachine.enter(.paused)
        publish(events: [.pause])
    }

    func resume() {
        guard !isComplete, failure == nil, stateMachine.phase == .paused else { return }
        stateMachine.enter(delayScheduler.pending.isEmpty ? .idle : .delayed)
        publish(events: [.resume])
    }

    func hint() -> String {
        hintDetail().message
    }

    func hintDetail() -> GameHint {
        hintEngine.hint(
            level: level,
            leftWorld: leftWorld,
            rightWorld: rightWorld,
            moveCount: moveCount
        )
    }

    func result() -> LevelResult? {
        guard isComplete else { return nil }
        return validator.score(level: level, moves: moveCount, elapsed: elapsedTime, undos: undoCount)
    }

    func replay() -> SessionReplay {
        replayRecorder.build()
    }

    private func apply(
        _ move: GameMove,
        to world: inout WorldState,
        events: inout [GameEvent],
        automaticMovesRemaining: Int
    ) -> Bool {
        guard var tile = world.tiles[move.tileID], !tile.isLocked, !tile.isBroken else { return false }
        let destination = tile.coordinate.moved(move.direction)
        let context = CollisionContext(level: level, side: world.side, world: world, tile: tile, destination: destination, direction: move.direction)
        switch collisionDetector.decision(for: context) {
        case .blocked:
            events.append(.movementBlocked)
            return false
        case .push(let pushedTileID):
            let pushedDestination = destination.moved(move.direction)
            world.tiles.updateValueIfPresent({
                $0.coordinate = pushedDestination
                $0.lastDirection = move.direction
                $0.consecutiveMoves += 1
            }, forKey: pushedTileID)
            events.append(.tilePushed(side: world.side, tileID: pushedTileID))
        case .allow:
            break
        }
        let from = tile.coordinate
        tile.coordinate = destination
        tile.lastDirection = move.direction
        tile.consecutiveMoves += 1
        world.tiles[move.tileID] = tile
        events.append(.tileMoved(side: world.side, tileID: move.tileID, from: from, to: destination))
        let interaction = interactionResolver.resolve(tile: tile, world: &world, level: level)
        events.append(contentsOf: interaction.events)
        if interaction.energyDelta != 0, world.side == .left {
            energy = max(0, energy + interaction.energyDelta)
            events.append(.energyChanged(energy))
        }
        if let failureReason = interaction.failure {
            failure = failureReason
            return false
        }
        if let extraMovement = interaction.extraMovement, automaticMovesRemaining > 0 {
            let extraMove = GameMove(tileID: move.tileID, direction: extraMovement, side: world.side, timestamp: move.timestamp)
            let before = world.tiles[move.tileID]?.coordinate
            if apply(
                extraMove,
                to: &world,
                events: &events,
                automaticMovesRemaining: min(automaticMovesRemaining - 1, max(0, interaction.extraMovementLimit - 1))
            ), let before, let after = world.tiles[move.tileID]?.coordinate {
                let distance = max(1, before.manhattanDistance(to: after))
                events.append(.tileSlid(side: world.side, tileID: move.tileID, distance: distance))
            }
        }
        if tile.kind == .explosive && world.activeObjects(at: tile.coordinate).contains(where: { $0.definition.kind == .laser }) {
            world.tiles.updateValueIfPresent({ $0.isBroken = true }, forKey: tile.id)
            events.append(.tileBroken(side: world.side, tileID: tile.id))
        }
        return true
    }

    private func completionEvents() -> [GameEvent] {
        guard validator.isComplete(left: leftWorld, right: rightWorld, level: level) else {
            if moveCount >= level.moveLimit { fail(.moveLimit) }
            return []
        }
        isComplete = true
        stateMachine.enter(.completed)
        replayRecorder.markCompleted()
        guard let levelResult = result() else { return [] }
        return [.levelCompleted(levelResult)]
    }

    private func fail(_ reason: FailureReason) {
        failure = reason
        stateMachine.enter(.failed)
        let event = GameEvent.levelFailed(reason)
        publish(events: [event])
    }

    private func currentSnapshot() -> GameSnapshot {
        GameSnapshot(
            leftWorld: leftWorld,
            rightWorld: rightWorld,
            moveCount: moveCount,
            elapsedTime: elapsedTime,
            energy: energy,
            randomStep: randomStep,
            pendingMirrorMoves: delayScheduler.pending
        )
    }

    private func restore(_ snapshot: GameSnapshot) {
        leftWorld = snapshot.leftWorld
        rightWorld = snapshot.rightWorld
        moveCount = snapshot.moveCount
        elapsedTime = snapshot.elapsedTime
        energy = snapshot.energy
        randomStep = snapshot.randomStep
        delayScheduler.restore(snapshot.pendingMirrorMoves)
        isComplete = false
        failure = nil
    }

    private func publish(events: [GameEvent] = []) {
        lastEvents = events
        delegate?.gameSession(self, didUpdate: progress)
        if !events.isEmpty { delegate?.gameSession(self, didProduce: events) }
    }
}
