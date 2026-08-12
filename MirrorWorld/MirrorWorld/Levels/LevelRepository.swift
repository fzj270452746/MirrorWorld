import Foundation

enum LevelRepositoryError: LocalizedError {
    case missingResource(String)
    case invalidCampaign
    case levelNotFound(Int)

    var errorDescription: String? {
        switch self {
        case .missingResource(let name): return "Missing bundled resource: \(name)."
        case .invalidCampaign: return "The campaign contains no playable levels."
        case .levelNotFound(let id): return "Level \(id) could not be found."
        }
    }
}

final class LevelRepository {
    private let decoder: JSONDecoder
    private let builder: ProceduralLevelBuilder
    private(set) var chapters: [CampaignChapter] = []
    private var levelsByID: [Int: LevelDefinition] = [:]

    init(decoder: JSONDecoder = JSONDecoder(), builder: ProceduralLevelBuilder = ProceduralLevelBuilder()) {
        self.decoder = decoder
        self.builder = builder
    }

    func load() throws {
        let campaign: CampaignBlueprint = try decodeResource(named: "Campaign", extension: "json")
        let tutorials: [LevelDefinition] = try decodeResource(named: "TutorialLevels", extension: "json")
        let authoredLevels = (try? decodeResource(named: "Levels", extension: "json")) as [LevelDefinition]?
        let tutorialMap = Dictionary(uniqueKeysWithValues: tutorials.map { ($0.id, $0) })
        let authoredMap = Dictionary(uniqueKeysWithValues: (authoredLevels ?? []).map { ($0.id, $0) })
        chapters = campaign.chapters.map { blueprint in
            let generated = builder.buildLevels(from: blueprint).map { tutorialMap[$0.id] ?? authoredMap[$0.id] ?? $0 }
            return CampaignChapter(blueprint: blueprint, levels: generated)
        }
        levelsByID = Dictionary(uniqueKeysWithValues: chapters.flatMap(\.levels).map { ($0.id, $0) })
        guard !levelsByID.isEmpty else { throw LevelRepositoryError.invalidCampaign }
    }

    func level(id: Int) throws -> LevelDefinition {
        guard let level = levelsByID[id] else { throw LevelRepositoryError.levelNotFound(id) }
        return level
    }

    func nextLevel(after id: Int) -> LevelDefinition? {
        levelsByID[id + 1]
    }

    func chapter(id: Int) -> CampaignChapter? {
        chapters.first { $0.id == id }
    }

    var levelCount: Int {
        levelsByID.count
    }

    func allLevels() -> [LevelDefinition] {
        levelsByID.values.sorted { $0.id < $1.id }
    }

    func validationReports() -> [LevelValidationReport] {
        LevelIntegrityValidator().validate(allLevels())
    }

    private func decodeResource<T: Decodable>(named name: String, extension fileExtension: String) throws -> T {
        guard let url = Bundle.main.url(forResource: name, withExtension: fileExtension) else {
            throw LevelRepositoryError.missingResource("\(name).\(fileExtension)")
        }
        let data = try Data(contentsOf: url)
        return try decoder.decode(T.self, from: data)
    }
}
