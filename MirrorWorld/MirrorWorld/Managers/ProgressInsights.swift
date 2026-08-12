import Foundation

struct ChapterProgressInsight: Hashable, Sendable {
    let chapterID: Int
    let title: String
    let completedLevels: Int
    let totalLevels: Int
    let stars: Int
    let possibleStars: Int
    let averageMoves: Double
    let averageEfficiency: Double
    let isUnlocked: Bool

    var completion: Double {
        guard totalLevels > 0 else { return 0 }
        return Double(completedLevels) / Double(totalLevels)
    }

    var starCompletion: Double {
        guard possibleStars > 0 else { return 0 }
        return Double(stars) / Double(possibleStars)
    }
}

struct ProgressInsightReport: Sendable {
    let totalLevels: Int
    let completedLevels: Int
    let totalStars: Int
    let possibleStars: Int
    let perfectLevels: Int
    let averageMoves: Double
    let averageEfficiency: Double
    let strongestRule: MirrorRuleKind?
    let weakestRule: MirrorRuleKind?
    let chapterInsights: [ChapterProgressInsight]

    var completion: Double {
        guard totalLevels > 0 else { return 0 }
        return Double(completedLevels) / Double(totalLevels)
    }

    var starCompletion: Double {
        guard possibleStars > 0 else { return 0 }
        return Double(totalStars) / Double(possibleStars)
    }

    var headline: String {
        if completedLevels == 0 { return "Your first reflection is waiting." }
        if completion >= 1 { return "Every world has been brought into focus." }
        return "\(completedLevels) of \(totalLevels) reflections are aligned."
    }
}

final class ProgressInsights {
    func report(progress: PlayerProgress, repository: LevelRepository) -> ProgressInsightReport {
        let levels = repository.allLevels()
        let results = progress.results
        let completed = levels.filter { results[$0.id] != nil }
        let allMoves = completed.compactMap { results[$0.id]?.moves }
        let efficiencies = completed.compactMap { results[$0.id]?.efficiency }
        let ruleGroups = Dictionary(grouping: completed) { $0.mirrorRule }
        let ruleAverages = ruleGroups.mapValues { levelsForRule in
            let ruleResults = levelsForRule.compactMap { results[$0.id] }
            guard !ruleResults.isEmpty else { return 0.0 }
            return ruleResults.reduce(0) { $0 + $1.efficiency } / Double(ruleResults.count)
        }
        let strongest = ruleAverages.max { $0.value < $1.value }?.key
        let weakest = ruleAverages.min { $0.value < $1.value }?.key
        let chapters = repository.chapters.map { chapter in
            let chapterLevels = chapter.levels
            let chapterResults = chapterLevels.compactMap { results[$0.id] }
            let chapterMoves = chapterResults.map(\.moves)
            let chapterEfficiency = chapterResults.map(\.efficiency)
            return ChapterProgressInsight(
                chapterID: chapter.id,
                title: chapter.title,
                completedLevels: chapterResults.count,
                totalLevels: chapterLevels.count,
                stars: chapterResults.reduce(0) { $0 + $1.stars },
                possibleStars: chapterLevels.count * 3,
                averageMoves: chapterMoves.isEmpty ? 0 : Double(chapterMoves.reduce(0, +)) / Double(chapterMoves.count),
                averageEfficiency: chapterEfficiency.isEmpty ? 0 : chapterEfficiency.reduce(0, +) / Double(chapterEfficiency.count),
                isUnlocked: chapterLevels.first?.id ?? Int.max <= progress.unlockedLevel
            )
        }
        return ProgressInsightReport(
            totalLevels: levels.count,
            completedLevels: completed.count,
            totalStars: progress.totalStars,
            possibleStars: levels.count * 3,
            perfectLevels: results.values.filter(\.isPerfect).count,
            averageMoves: allMoves.isEmpty ? 0 : Double(allMoves.reduce(0, +)) / Double(allMoves.count),
            averageEfficiency: efficiencies.isEmpty ? 0 : efficiencies.reduce(0, +) / Double(efficiencies.count),
            strongestRule: strongest,
            weakestRule: weakest,
            chapterInsights: chapters
        )
    }

    func result(for level: LevelDefinition, progress: PlayerProgress) -> LevelResult? {
        progress.results[level.id]
    }

    func completionMessage(for result: LevelResult) -> String {
        switch result.stars {
        case 3: return "Every choice aligned. That was a perfect reflection."
        case 2: return "The two worlds agree. A little more precision can reveal another star."
        default: return "The route is open. Revisit it when you want to refine the reflection."
        }
    }
}
