import Foundation

enum LevelFilter: Hashable, Sendable {
    case all
    case unlocked
    case completed
    case incomplete
    case perfect
    case rule(MirrorRuleKind)
    case tile(TileKind)

    var title: String {
        switch self {
        case .all: return "All"
        case .unlocked: return "Unlocked"
        case .completed: return "Completed"
        case .incomplete: return "In Progress"
        case .perfect: return "Perfect"
        case .rule(let rule): return rule.shortName
        case .tile(let kind): return kind.displayName
        }
    }
}

struct LevelListItem: Sendable {
    let level: LevelDefinition
    let result: LevelResult?
    let isUnlocked: Bool
    let validation: LevelValidationReport?

    var statusTitle: String {
        guard isUnlocked else { return "LOCKED" }
        guard let result else { return "NEW" }
        return result.stars == 3 ? "PERFECT" : "CLEARED"
    }

    var statusColor: UInt32 {
        guard isUnlocked else { return 0x53687A }
        guard let result else { return level.mirrorRule.accentHex }
        return result.stars == 3 ? 0xFFD166 : 0x55D8C7
    }
}

struct LevelSearchResult: Sendable {
    let items: [LevelListItem]
    let matchedQuery: String
    let activeFilter: LevelFilter

    var count: Int { items.count }
}

final class ContentCatalog {
    private let repository: LevelRepository
    private let validator: LevelIntegrityValidator

    init(repository: LevelRepository, validator: LevelIntegrityValidator = LevelIntegrityValidator()) {
        self.repository = repository
        self.validator = validator
    }

    func items(progress: PlayerProgress, filter: LevelFilter = .all, query: String = "") -> [LevelListItem] {
        let reports = Dictionary(uniqueKeysWithValues: repository.validationReports().map { ($0.levelID, $0) })
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return repository.allLevels().compactMap { level in
            let result = progress.results[level.id]
            let unlocked = level.id <= progress.unlockedLevel
            guard matches(level: level, result: result, unlocked: unlocked, filter: filter) else { return nil }
            guard normalizedQuery.isEmpty || searchableText(for: level).contains(normalizedQuery) else { return nil }
            return LevelListItem(level: level, result: result, isUnlocked: unlocked, validation: reports[level.id])
        }
    }

    func search(progress: PlayerProgress, query: String, filter: LevelFilter = .all) -> LevelSearchResult {
        LevelSearchResult(items: items(progress: progress, filter: filter, query: query), matchedQuery: query, activeFilter: filter)
    }

    func chapterItems(progress: PlayerProgress, chapterID: Int) -> [LevelListItem] {
        items(progress: progress).filter { $0.level.chapter == chapterID }
    }

    func neighboringLevels(around levelID: Int, progress: PlayerProgress, radius: Int = 2) -> [LevelListItem] {
        items(progress: progress).filter { abs($0.level.id - levelID) <= radius }.sorted { $0.level.id < $1.level.id }
    }

    func ruleFilters() -> [LevelFilter] {
        MirrorRuleKind.allCases.map(LevelFilter.rule)
    }

    func tileFilters() -> [LevelFilter] {
        TileKind.allCases.map(LevelFilter.tile)
    }

    func diagnostics() -> ContentDiagnostics {
        let reports = repository.validationReports()
        let fatal = reports.filter { $0.issues.contains { $0.severity == .fatal } }.count
        let errors = reports.filter { $0.issues.contains { $0.severity == .error } }.count
        let warnings = reports.reduce(0) { $0 + $1.issues.filter { $0.severity == .warning }.count }
        let missingSolutions = repository.allLevels().filter { $0.solution == nil }.map(\.id)
        return ContentDiagnostics(
            levelCount: reports.count,
            fatalLevels: fatal,
            errorLevels: errors,
            warningCount: warnings,
            missingSolutionLevelIDs: missingSolutions,
            highestSeverity: reports.compactMap(\.highestSeverity).max()
        )
    }

    private func matches(level: LevelDefinition, result: LevelResult?, unlocked: Bool, filter: LevelFilter) -> Bool {
        switch filter {
        case .all: return true
        case .unlocked: return unlocked
        case .completed: return result != nil
        case .incomplete: return unlocked && result == nil
        case .perfect: return result?.stars == 3
        case .rule(let rule): return level.mirrorRule == rule
        case .tile(let tile): return level.tiles.contains { $0.kind == tile }
        }
    }

    private func searchableText(for level: LevelDefinition) -> String {
        [level.name, level.subtitle, level.mirrorRule.displayName, level.mirrorRule.rawValue, level.tiles.map(\.kind.rawValue).joined(separator: " ")]
            .joined(separator: " ")
            .lowercased()
    }
}

struct ContentDiagnostics: Sendable {
    let levelCount: Int
    let fatalLevels: Int
    let errorLevels: Int
    let warningCount: Int
    let missingSolutionLevelIDs: [Int]
    let highestSeverity: LevelValidationSeverity?

    var isHealthy: Bool { fatalLevels == 0 && errorLevels == 0 }

    var summary: String {
        if isHealthy && warningCount == 0 { return "All \(levelCount) levels are clean and ready." }
        return "\(fatalLevels) fatal levels, \(errorLevels) error levels, \(warningCount) warnings."
    }
}
