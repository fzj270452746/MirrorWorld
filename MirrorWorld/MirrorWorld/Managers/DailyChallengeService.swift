import Foundation

struct DailyChallenge: Codable, Hashable, Sendable {
    let dateKey: String
    let seed: UInt64
    let sourceLevelID: Int
    let title: String
    let subtitle: String
    let modifier: DailyChallengeModifier
    let targetStars: Int

    var identifier: String { "daily-\(dateKey)" }
}

enum DailyChallengeModifier: String, Codable, CaseIterable, Sendable {
    case steadyHands
    case noUndo
    case mirrorRush
    case fragileEcho
    case quietBoard

    var title: String {
        switch self {
        case .steadyHands: return "Steady Hands"
        case .noUndo: return "No Undo"
        case .mirrorRush: return "Mirror Rush"
        case .fragileEcho: return "Fragile Echo"
        case .quietBoard: return "Quiet Board"
        }
    }

    var explanation: String {
        switch self {
        case .steadyHands: return "Complete the route without touching the same tile twice in a row."
        case .noUndo: return "Undo is disabled for this daily board."
        case .mirrorRush: return "Finish before the shorter reflection timer expires."
        case .fragileEcho: return "Glass tiles are present in every mirrored pulse."
        case .quietBoard: return "Mechanism feedback is softened; read the board carefully."
        }
    }
}

struct DailyChallengeResult: Codable, Hashable, Sendable {
    let dateKey: String
    let stars: Int
    let moves: Int
    let elapsedTime: TimeInterval
    let completedAt: Date

    var isComplete: Bool { stars > 0 }
}

final class DailyChallengeService {
    private let defaults: UserDefaults
    private let resultKey = "mirror-world.daily-results.v1"
    private let calendar: Calendar
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
    }

    func challenge(for date: Date = Date(), repository: LevelRepository) -> DailyChallenge? {
        let levels = repository.allLevels()
        guard !levels.isEmpty else { return nil }
        let dateKey = key(for: date)
        let seed = stableSeed(for: dateKey)
        let index = Int(seed % UInt64(levels.count))
        let source = levels[index]
        let modifier = DailyChallengeModifier.allCases[Int((seed / 11) % UInt64(DailyChallengeModifier.allCases.count))]
        return DailyChallenge(
            dateKey: dateKey,
            seed: seed,
            sourceLevelID: source.id,
            title: "Daily Reflection \(dateKey)",
            subtitle: "\(source.name) · \(modifier.title)",
            modifier: modifier,
            targetStars: 3
        )
    }

    func result(for date: Date = Date()) -> DailyChallengeResult? {
        let key = key(for: date)
        return storedResults()[key]
    }

    func result(for challenge: DailyChallenge) -> DailyChallengeResult? {
        storedResults()[challenge.dateKey]
    }

    func record(
        challenge: DailyChallenge,
        stars: Int,
        moves: Int,
        elapsedTime: TimeInterval,
        date: Date = Date()
    ) {
        var results = storedResults()
        let result = DailyChallengeResult(
            dateKey: challenge.dateKey,
            stars: max(0, min(3, stars)),
            moves: max(0, moves),
            elapsedTime: max(0, elapsedTime),
            completedAt: date
        )
        if let previous = results[challenge.dateKey], previous.stars > result.stars { return }
        results[challenge.dateKey] = result
        guard let data = try? encoder.encode(results) else { return }
        defaults.set(data, forKey: resultKey)
        NotificationCenter.default.post(name: .dailyChallengeDidChange, object: result)
    }

    func streak(asOf date: Date = Date()) -> Int {
        var current = date
        var count = 0
        while let result = result(for: current), result.isComplete {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: current) else { break }
            current = previous
        }
        return count
    }

    func completedDates() -> [String] {
        storedResults().values.filter(\.isComplete).map(\.dateKey).sorted(by: >)
    }

    func reset() {
        defaults.removeObject(forKey: resultKey)
        NotificationCenter.default.post(name: .dailyChallengeDidChange, object: nil)
    }

    private func storedResults() -> [String: DailyChallengeResult] {
        guard let data = defaults.data(forKey: resultKey),
              let results = try? decoder.decode([String: DailyChallengeResult].self, from: data)
        else { return [:] }
        return results
    }

    private func key(for date: Date) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }

    private func stableSeed(for key: String) -> UInt64 {
        key.utf8.reduce(UInt64(2_166_136_261)) { value, byte in
            (value ^ UInt64(byte)) &* 16_777_619
        }
    }
}

extension Notification.Name {
    static let dailyChallengeDidChange = Notification.Name("mirror-world.daily-challenge-did-change")
}
