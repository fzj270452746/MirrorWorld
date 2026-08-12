import Foundation

struct SimulatedMoveResult: Sendable {
    let index: Int
    let step: SolutionStep
    let didMove: Bool
    let moveOutcome: MoveOutcome
    let elapsedTime: TimeInterval
    let remainingTargets: Int
    let leftCoordinate: GridCoordinate?
    let rightCoordinate: GridCoordinate?
}

struct SolutionSimulation: Sendable {
    let levelID: Int
    let expectedSteps: Int
    let executedSteps: Int
    let moves: [SimulatedMoveResult]
    let completed: Bool
    let failure: FailureReason?
    let finalResult: LevelResult?

    var isValid: Bool {
        completed && failure == nil && executedSteps == expectedSteps
    }

    var firstBlockedStep: SimulatedMoveResult? {
        moves.first { !$0.didMove }
    }

    var summary: String {
        if completed { return "Level \(levelID) completed in \(executedSteps) simulated steps." }
        if let failure { return "Level \(levelID) stopped at step \(executedSteps + 1): \(failure.message)" }
        return "Level \(levelID) did not reach both target worlds."
    }
}

final class SolutionSimulator {
    func simulate(level: LevelDefinition, timeStep: TimeInterval = 0.1) -> SolutionSimulation {
        let session = GameSession(level: level)
        let steps = level.solution ?? []
        var results: [SimulatedMoveResult] = []
        var failure: FailureReason?
        for (index, step) in steps.enumerated() {
            let outcome = session.makeMove(tileID: step.tileID, direction: step.direction)
            session.update(deltaTime: timeStep)
            let result = SimulatedMoveResult(
                index: index,
                step: step,
                didMove: outcome.didMove,
                moveOutcome: outcome,
                elapsedTime: session.elapsedTime,
                remainingTargets: remainingTargets(session),
                leftCoordinate: session.leftWorld.tiles[step.tileID]?.coordinate,
                rightCoordinate: session.rightWorld.tiles[step.tileID]?.coordinate
            )
            results.append(result)
            if !outcome.didMove {
                failure = outcome.failure ?? session.failure
                break
            }
            if let sessionFailure = session.failure {
                failure = sessionFailure
                break
            }
            if session.isComplete { break }
        }
        return SolutionSimulation(
            levelID: level.id,
            expectedSteps: steps.count,
            executedSteps: results.count,
            moves: results,
            completed: session.isComplete,
            failure: failure,
            finalResult: session.result()
        )
    }

    func simulateAll(levels: [LevelDefinition]) -> [SolutionSimulation] {
        levels.compactMap { level in
            guard level.solution != nil else { return nil }
            return simulate(level: level)
        }
    }

    func validate(level: LevelDefinition) -> SolutionValidationReport {
        guard level.solution != nil else {
            return SolutionValidationReport(levelID: level.id, status: .missing, message: "No authored solution is attached.", blockedStep: nil)
        }
        let simulation = simulate(level: level)
        if simulation.isValid {
            return SolutionValidationReport(levelID: level.id, status: .valid, message: simulation.summary, blockedStep: nil)
        }
        let blocked = simulation.firstBlockedStep?.index
        return SolutionValidationReport(levelID: level.id, status: .invalid, message: simulation.summary, blockedStep: blocked)
    }

    private func remainingTargets(_ session: GameSession) -> Int {
        let validator = DualWorldValidator()
        return validator.remainingTargets(world: session.leftWorld, side: .left, level: session.level).count +
            validator.remainingTargets(world: session.rightWorld, side: .right, level: session.level).count
    }
}

enum SolutionValidationStatus: String, Sendable {
    case valid
    case invalid
    case missing
}

struct SolutionValidationReport: Sendable {
    let levelID: Int
    let status: SolutionValidationStatus
    let message: String
    let blockedStep: Int?
}
