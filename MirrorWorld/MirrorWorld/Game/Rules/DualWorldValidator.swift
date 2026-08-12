import Foundation

final class DualWorldValidator {
    func isComplete(left: WorldState, right: WorldState, level: LevelDefinition) -> Bool {
        targetsAreSatisfied(world: left, side: .left, level: level) &&
        targetsAreSatisfied(world: right, side: .right, level: level)
    }

    func remainingTargets(world: WorldState, side: WorldSide, level: LevelDefinition) -> [TargetDefinition] {
        level.targets.filter { target in
            let coordinate = side == .left ? target.left : target.right
            guard let tile = world.tiles.values.first(where: { !$0.isBroken && $0.coordinate == coordinate }) else { return true }
            if let accepts = target.accepts { return tile.kind != accepts }
            return false
        }
    }

    func score(level: LevelDefinition, moves: Int, elapsed: TimeInterval, undos: Int) -> LevelResult {
        let moveRatio = Double(level.parMoves) / Double(max(1, moves))
        let moveStars = moveRatio >= 1 ? 3 : moveRatio >= 0.75 ? 2 : 1
        let timeStars: Int
        if let timeLimit = level.timeLimit {
            timeStars = elapsed <= timeLimit * 0.5 ? 3 : elapsed <= timeLimit * 0.8 ? 2 : 1
        } else {
            timeStars = elapsed <= 30 ? 3 : elapsed <= 90 ? 2 : 1
        }
        let undoPenalty = undos == 0 ? 0 : 1
        let stars = max(1, min(moveStars, timeStars) - undoPenalty)
        let efficiency = min(1, (Double(level.parMoves) / Double(max(level.parMoves, moves))) * (undos == 0 ? 1 : 0.85))
        return LevelResult(levelID: level.id, stars: stars, moves: moves, elapsedTime: elapsed, undoCount: undos, efficiency: efficiency)
    }

    private func targetsAreSatisfied(world: WorldState, side: WorldSide, level: LevelDefinition) -> Bool {
        remainingTargets(world: world, side: side, level: level).isEmpty
    }
}
