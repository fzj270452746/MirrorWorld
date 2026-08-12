import Foundation

final class AchievementManager {
    func evaluate(result: LevelResult, level: LevelDefinition, progress: PlayerProgress) -> Set<AchievementID> {
        var earned: Set<AchievementID> = []
        if result.levelID == 1 { earned.insert(.firstReflection) }
        if result.undoCount == 0 { earned.insert(.noMistake) }
        if result.elapsedTime < 20 { earned.insert(.speedRunner) }
        if result.isPerfect { earned.insert(.perfectReflection) }
        if level.mirrorRule == .delayed { earned.insert(.timeTraveler) }
        if level.mirrorRule == .ghost { earned.insert(.ghostWalker) }
        if progress.results.count >= 20 { earned.insert(.twinSolver) }
        if progress.totalStars >= 180 { earned.insert(.mirrorMaster) }
        return earned.subtracting(progress.achievements)
    }
}

