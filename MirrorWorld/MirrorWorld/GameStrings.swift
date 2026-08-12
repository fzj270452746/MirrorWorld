import Foundation

/// The top-level representation of `game_strings.json`.
struct GameStrings: Codable, Sendable {
    let appVersion: String
    let metadata: GameStringsMetadata
    let strings: [GameStringEntry]

    /// Returns the localized text for a key, when the key exists in the catalog.
    func text(for key: String) -> String? {
        strings.first { $0.key == key }?.text
    }

    /// Returns all entries belonging to a category.
    func strings(in category: String) -> [GameStringEntry] {
        strings.filter { $0.category == category }
    }

    /// A convenient lookup table for consumers that need repeated key access.
    var textByKey: [String: String] {
        Dictionary(uniqueKeysWithValues: strings.map { ($0.key, $0.text) })
    }
}

struct GameStringsMetadata: Codable, Sendable {
    let name: String
    let totalUniqueStrings: Int
    let categoryCounts: [String: Int]
    let notes: [String]
}

struct GameStringEntry: Codable, Hashable, Sendable {
    let key: String
    let text: String
    let category: String
    let sources: [String]
}

extension GameStrings {
    /// The categories currently present in the catalog.
    enum Category: String, CaseIterable, Codable, Sendable {
        case accessibilityAndTime = "accessibility_and_time"
        case gameTerms = "game_terms"
        case levelContent = "level_content"
        case levels
        case progressAndDaily = "progress_and_daily"
        case replay
        case rulesAndFeedback = "rules_and_feedback"
        case ui
    }

    func strings(in category: Category) -> [GameStringEntry] {
        strings(in: category.rawValue)
    }
}
