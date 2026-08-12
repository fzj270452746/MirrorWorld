import Foundation

final class MirrorDelayScheduler {
    private(set) var pending: [PendingMirrorMove] = []
    private var sequence = 0

    func schedule(_ movement: MirroredMovement, tileID: String, now: TimeInterval) {
        sequence += 1
        let move = GameMove(tileID: tileID, direction: movement.direction, side: .right, timestamp: now)
        pending.append(PendingMirrorMove(move: move, executeAt: now + movement.delay, sequence: sequence))
        pending.sort { lhs, rhs in
            if lhs.executeAt == rhs.executeAt { return lhs.sequence < rhs.sequence }
            return lhs.executeAt < rhs.executeAt
        }
    }

    func popReady(at time: TimeInterval) -> [PendingMirrorMove] {
        let ready = pending.prefix { $0.executeAt <= time }
        pending.removeFirst(ready.count)
        return Array(ready)
    }

    func reset() {
        pending.removeAll(keepingCapacity: true)
        sequence = 0
    }

    func restore(_ moves: [PendingMirrorMove]) {
        pending = moves.sorted { lhs, rhs in
            if lhs.executeAt == rhs.executeAt { return lhs.sequence < rhs.sequence }
            return lhs.executeAt < rhs.executeAt
        }
        sequence = pending.map(\.sequence).max() ?? 0
    }
}
