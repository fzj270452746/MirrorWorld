import Foundation

final class SaveManager {
    private let defaults: UserDefaults
    private let key = "mirror-world.player-progress.v1"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private(set) var progress: PlayerProgress

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let decoded = try? decoder.decode(PlayerProgress.self, from: data) {
            progress = decoded
        } else {
            progress = .fresh
        }
    }

    func update(_ change: (inout PlayerProgress) -> Void) {
        change(&progress)
        persist()
        NotificationCenter.default.post(name: .playerProgressDidChange, object: progress)
    }

    func record(result: LevelResult) {
        update { $0.record(result) }
    }

    func reset() {
        progress = .fresh
        persist()
        NotificationCenter.default.post(name: .playerProgressDidChange, object: progress)
    }

    private func persist() {
        guard let data = try? encoder.encode(progress) else { return }
        defaults.set(data, forKey: key)
    }
}

extension Notification.Name {
    static let playerProgressDidChange = Notification.Name("mirror-world.player-progress-did-change")
}

