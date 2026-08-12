import GameplayKit

enum GamePhase: String, Sendable {
    case idle
    case dragging
    case moving
    case reflecting
    case delayed
    case completed
    case failed
    case paused
}

protocol GameStateMachineDelegate: AnyObject {
    func gameStateMachine(_ machine: GameStateMachine, didEnter phase: GamePhase)
}

final class GameStateMachine: GKStateMachine {
    weak var phaseDelegate: GameStateMachineDelegate?

    init() {
        super.init(states: [
            IdleGameState(),
            DraggingGameState(),
            MovingGameState(),
            ReflectingGameState(),
            DelayedGameState(),
            CompletedGameState(),
            FailedGameState(),
            PausedGameState()
        ])
    }

    var phase: GamePhase {
        (currentState as? GamePhaseState)?.phase ?? .idle
    }

    @discardableResult
    func enter(_ phase: GamePhase) -> Bool {
        let entered: Bool
        switch phase {
        case .idle: entered = super.enter(IdleGameState.self)
        case .dragging: entered = super.enter(DraggingGameState.self)
        case .moving: entered = super.enter(MovingGameState.self)
        case .reflecting: entered = super.enter(ReflectingGameState.self)
        case .delayed: entered = super.enter(DelayedGameState.self)
        case .completed: entered = super.enter(CompletedGameState.self)
        case .failed: entered = super.enter(FailedGameState.self)
        case .paused: entered = super.enter(PausedGameState.self)
        }
        if entered { phaseDelegate?.gameStateMachine(self, didEnter: phase) }
        return entered
    }
}

private class GamePhaseState: GKState {
    let phase: GamePhase

    init(phase: GamePhase) {
        self.phase = phase
        super.init()
    }
}

private final class IdleGameState: GamePhaseState { init() { super.init(phase: .idle) } }
private final class DraggingGameState: GamePhaseState { init() { super.init(phase: .dragging) } }
private final class MovingGameState: GamePhaseState { init() { super.init(phase: .moving) } }
private final class ReflectingGameState: GamePhaseState { init() { super.init(phase: .reflecting) } }
private final class DelayedGameState: GamePhaseState { init() { super.init(phase: .delayed) } }
private final class CompletedGameState: GamePhaseState { init() { super.init(phase: .completed) } }
private final class FailedGameState: GamePhaseState { init() { super.init(phase: .failed) } }
private final class PausedGameState: GamePhaseState { init() { super.init(phase: .paused) } }
