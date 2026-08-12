import Foundation

enum LocalEventKind: String, Codable, CaseIterable, Sendable {
    case appOpened
    case campaignStarted
    case levelStarted
    case moveMade
    case hintViewed
    case undoUsed
    case levelCompleted
    case levelFailed
    case dailyOpened
    case dailyCompleted
    case themeChanged
    case settingsChanged
}

struct LocalEvent: Codable, Hashable, Sendable {
    let id: UUID
    let kind: LocalEventKind
    let timestamp: Date
    let levelID: Int?
    let value: Int?
    let detail: String?
}

struct EventLogSummary: Sendable {
    let totalEvents: Int
    let moves: Int
    let hints: Int
    let undos: Int
    let completions: Int
    let failures: Int
    let mostPlayedLevelID: Int?
    let activityByDay: [String: Int]
}

final class LocalEventLog {
    private let defaults: UserDefaults
    private let key = "mirror-world.event-log.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let calendar: Calendar
    private(set) var events: [LocalEvent]

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
        if let data = defaults.data(forKey: key), let decoded = try? decoder.decode([LocalEvent].self, from: data) {
            events = decoded
        } else {
            events = []
        }
    }

    func record(
        _ kind: LocalEventKind,
        levelID: Int? = nil,
        value: Int? = nil,
        detail: String? = nil,
        timestamp: Date = Date()
    ) {
        events.append(LocalEvent(id: UUID(), kind: kind, timestamp: timestamp, levelID: levelID, value: value, detail: detail))
        trimAndPersist()
    }

    func recordMove(levelID: Int, tileID: String, direction: MoveDirection, timestamp: Date = Date()) {
        record(.moveMade, levelID: levelID, detail: "\(tileID):\(direction.rawValue)", timestamp: timestamp)
    }

    func summary() -> EventLogSummary {
        let levelCounts = events.compactMap(\.levelID).reduce(into: [:]) { result, levelID in result[levelID, default: 0] += 1 }
        let activity = events.reduce(into: [String: Int]()) { result, event in
            let components = calendar.dateComponents([.year, .month, .day], from: event.timestamp)
            let key = String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
            result[key, default: 0] += 1
        }
        return EventLogSummary(
            totalEvents: events.count,
            moves: events.filter { $0.kind == .moveMade }.count,
            hints: events.filter { $0.kind == .hintViewed }.count,
            undos: events.filter { $0.kind == .undoUsed }.count,
            completions: events.filter { $0.kind == .levelCompleted }.count,
            failures: events.filter { $0.kind == .levelFailed }.count,
            mostPlayedLevelID: levelCounts.max { $0.value < $1.value }?.key,
            activityByDay: activity
        )
    }

    func events(for levelID: Int) -> [LocalEvent] {
        events.filter { $0.levelID == levelID }
    }

    func events(on date: Date) -> [LocalEvent] {
        events.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
    }

    func exportJSON() -> Data? {
        try? encoder.encode(events)
    }

    func clear() {
        events.removeAll(keepingCapacity: true)
        persist()
    }

    private func trimAndPersist() {
        if events.count > 2_000 {
            events.removeFirst(events.count - 2_000)
        }
        persist()
    }

    private func persist() {
        guard let data = try? encoder.encode(events) else { return }
        defaults.set(data, forKey: key)
    }
}
