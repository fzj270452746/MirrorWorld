import Foundation

struct PlayerProgress: Codable, Hashable, Sendable {
    var unlockedLevel: Int
    var results: [Int: LevelResult]
    var achievements: Set<AchievementID>
    var selectedTheme: ThemeID
    var settings: GameSettings
    var statistics: LifetimeStatistics

    static let fresh = PlayerProgress(
        unlockedLevel: 1,
        results: [:],
        achievements: [],
        selectedTheme: .midnight,
        settings: .default,
        statistics: .empty
    )

    var totalStars: Int {
        results.values.reduce(0) { $0 + $1.stars }
    }

    mutating func record(_ result: LevelResult) {
        let previous = results[result.levelID]
        if previous == nil || result.stars > previous!.stars || result.moves < previous!.moves {
            results[result.levelID] = result
        }
        unlockedLevel = max(unlockedLevel, min(120, result.levelID + 1))
        statistics.completedLevels += 1
        statistics.totalMoves += result.moves
        statistics.totalPlayTime += result.elapsedTime
        statistics.totalUndos += result.undoCount
        statistics.bestEfficiency = max(statistics.bestEfficiency, result.efficiency)
        if result.isPerfect { statistics.perfectLevels += 1 }
    }
}

struct GameSettings: Codable, Hashable, Sendable {
    var soundEnabled: Bool
    var musicEnabled: Bool
    var hapticsEnabled: Bool
    var reduceMotion: Bool
    var showMoveHints: Bool

    static let `default` = GameSettings(
        soundEnabled: true,
        musicEnabled: true,
        hapticsEnabled: true,
        reduceMotion: false,
        showMoveHints: true
    )
}

struct LifetimeStatistics: Codable, Hashable, Sendable {
    var completedLevels: Int
    var perfectLevels: Int
    var totalMoves: Int
    var totalUndos: Int
    var totalPlayTime: TimeInterval
    var bestEfficiency: Double

    static let empty = LifetimeStatistics(
        completedLevels: 0,
        perfectLevels: 0,
        totalMoves: 0,
        totalUndos: 0,
        totalPlayTime: 0,
        bestEfficiency: 0
    )
}

enum ThemeID: String, Codable, CaseIterable, Sendable {
    case midnight
    case jade
    case porcelain
    case sunset

    var title: String { rawValue.capitalized }
}

enum AchievementID: String, Codable, CaseIterable, Sendable {
    case firstReflection
    case mirrorMaster
    case twinSolver
    case noMistake
    case speedRunner
    case perfectReflection
    case timeTraveler
    case ghostWalker

    var title: String {
        switch self {
        case .firstReflection: return "First Reflection"
        case .mirrorMaster: return "Mirror Master"
        case .twinSolver: return "Twin Solver"
        case .noMistake: return "No Mistake"
        case .speedRunner: return "Speed Runner"
        case .perfectReflection: return "Perfect Reflection"
        case .timeTraveler: return "Time Traveler"
        case .ghostWalker: return "Ghost Walker"
        }
    }
}

