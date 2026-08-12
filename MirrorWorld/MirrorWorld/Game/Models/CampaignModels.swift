import Foundation

struct CampaignBlueprint: Codable, Sendable {
    let version: Int
    let chapters: [ChapterBlueprint]
}

struct ChapterBlueprint: Codable, Hashable, Sendable {
    let id: Int
    let title: String
    let subtitle: String
    let startLevel: Int
    let levelCount: Int
    let boardSizes: [Int]
    let rules: [MirrorRuleKind]
    let tileKinds: [TileKind]
    let objectKinds: [BoardObjectKind]
    let baseMoveLimit: Int
    let colorHex: String

    var levelRange: ClosedRange<Int> {
        startLevel...(startLevel + levelCount - 1)
    }
}

struct CampaignChapter: Hashable, Sendable {
    let blueprint: ChapterBlueprint
    let levels: [LevelDefinition]

    var id: Int { blueprint.id }
    var title: String { blueprint.title }
    var subtitle: String { blueprint.subtitle }
}

