import Foundation

struct ProgressArchive: Codable, Sendable {
    let schemaVersion: Int
    let exportedAt: Date
    let progress: PlayerProgress
    let dailyResults: [String: DailyChallengeResult]
    let events: [LocalEvent]

    static let currentSchemaVersion = 2
}

enum ProgressArchiveError: LocalizedError {
    case invalidData
    case unsupportedVersion(Int)
    case emptyArchive

    var errorDescription: String? {
        switch self {
        case .invalidData: return "The selected archive is not a Mahjong Mirror archive."
        case .unsupportedVersion(let version): return "Archive version \(version) is newer than this app."
        case .emptyArchive: return "The archive does not contain playable progress."
        }
    }
}

final class ProgressArchiveService {
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init() {
        encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    func makeArchive(
        progress: PlayerProgress,
        dailyResults: [String: DailyChallengeResult] = [:],
        events: [LocalEvent] = []
    ) -> ProgressArchive {
        ProgressArchive(
            schemaVersion: ProgressArchive.currentSchemaVersion,
            exportedAt: Date(),
            progress: progress,
            dailyResults: dailyResults,
            events: events
        )
    }

    func export(
        progress: PlayerProgress,
        dailyResults: [String: DailyChallengeResult] = [:],
        events: [LocalEvent] = []
    ) throws -> Data {
        let archive = makeArchive(progress: progress, dailyResults: dailyResults, events: events)
        return try encoder.encode(archive)
    }

    func decode(_ data: Data) throws -> ProgressArchive {
        guard !data.isEmpty else { throw ProgressArchiveError.emptyArchive }
        let archive: ProgressArchive
        do {
            archive = try decoder.decode(ProgressArchive.self, from: data)
        } catch {
            throw ProgressArchiveError.invalidData
        }
        guard archive.schemaVersion <= ProgressArchive.currentSchemaVersion else {
            throw ProgressArchiveError.unsupportedVersion(archive.schemaVersion)
        }
        guard archive.progress.unlockedLevel > 0 else { throw ProgressArchiveError.emptyArchive }
        return archive
    }

    func merge(_ archive: ProgressArchive, into progress: PlayerProgress) -> PlayerProgress {
        var merged = progress
        merged.unlockedLevel = max(merged.unlockedLevel, archive.progress.unlockedLevel)
        for (levelID, result) in archive.progress.results {
            guard let existing = merged.results[levelID] else {
                merged.results[levelID] = result
                continue
            }
            if result.stars > existing.stars || (result.stars == existing.stars && result.moves < existing.moves) {
                merged.results[levelID] = result
            }
        }
        merged.achievements.formUnion(archive.progress.achievements)
        merged.selectedTheme = archive.progress.selectedTheme
        merged.settings = archive.progress.settings
        merged.statistics.completedLevels = max(merged.statistics.completedLevels, archive.progress.statistics.completedLevels)
        merged.statistics.perfectLevels = max(merged.statistics.perfectLevels, archive.progress.statistics.perfectLevels)
        merged.statistics.totalMoves = max(merged.statistics.totalMoves, archive.progress.statistics.totalMoves)
        merged.statistics.totalUndos = max(merged.statistics.totalUndos, archive.progress.statistics.totalUndos)
        merged.statistics.totalPlayTime = max(merged.statistics.totalPlayTime, archive.progress.statistics.totalPlayTime)
        merged.statistics.bestEfficiency = max(merged.statistics.bestEfficiency, archive.progress.statistics.bestEfficiency)
        return merged
    }

    func prettySummary(_ archive: ProgressArchive) -> String {
        let resultCount = archive.progress.results.count
        let achievementCount = archive.progress.achievements.count
        let dailyCount = archive.dailyResults.values.filter(\.isComplete).count
        return "Exported \(archive.exportedAt.formatted(date: .abbreviated, time: .shortened)) · \(resultCount) level results · \(achievementCount) badges · \(dailyCount) daily boards"
    }
}
