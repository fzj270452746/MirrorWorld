import Foundation

final class MirrorMovementResolver {
    private let randomRuleSequence: [MirrorRuleKind] = [.perfect, .horizontal, .vertical, .rotated, .echo]

    func resolve(
        move: GameMove,
        level: LevelDefinition,
        moveIndex: Int
    ) -> MirrorResolution {
        let rule = effectiveRule(for: level.mirrorRule, moveIndex: moveIndex)
        guard move.side == .left else {
            return MirrorResolution(rule: rule, movements: [], delay: 0)
        }
        switch rule {
        case .perfect:
            return single(move: move, direction: move.direction, rule: rule, delay: 0)
        case .horizontal:
            return single(move: move, direction: move.direction.horizontalReflection, rule: rule, delay: 0)
        case .vertical:
            return single(move: move, direction: move.direction.verticalReflection, rule: rule, delay: 0)
        case .delayed:
            return single(move: move, direction: move.direction, rule: rule, delay: level.delay)
        case .rotated:
            return single(move: move, direction: move.direction.rotatedClockwise, rule: rule, delay: 0)
        case .random:
            return single(move: move, direction: move.direction, rule: rule, delay: 0)
        case .broken:
            if moveIndex.isMultiple(of: 3) {
                return single(move: move, direction: move.direction, rule: rule, delay: 0)
            }
            return MirrorResolution(rule: rule, movements: [], delay: 0)
        case .oneWay:
            return single(move: move, direction: move.direction, rule: rule, delay: 0)
        case .echo:
            let first = MirroredMovement(
                tileID: move.tileID,
                sourceDirection: move.direction,
                direction: move.direction,
                delay: 0,
                repeatIndex: 0,
                visibility: .visible
            )
            let second = MirroredMovement(
                tileID: move.tileID,
                sourceDirection: move.direction,
                direction: move.direction,
                delay: 0.18,
                repeatIndex: 1,
                visibility: .visible
            )
            return MirrorResolution(rule: rule, movements: [first, second], delay: 0)
        case .ghost:
            return single(move: move, direction: move.direction, rule: rule, delay: 0, visibility: .fadeAfterMove)
        }
    }

    private func effectiveRule(for rule: MirrorRuleKind, moveIndex: Int) -> MirrorRuleKind {
        guard rule == .random else { return rule }
        return randomRuleSequence[moveIndex % randomRuleSequence.count]
    }

    private func single(
        move: GameMove,
        direction: MoveDirection,
        rule: MirrorRuleKind,
        delay: TimeInterval,
        visibility: MirroredMovement.VisibilityInstruction = .visible
    ) -> MirrorResolution {
        let mirrored = MirroredMovement(
            tileID: move.tileID,
            sourceDirection: move.direction,
            direction: direction,
            delay: delay,
            repeatIndex: 0,
            visibility: visibility
        )
        return MirrorResolution(rule: rule, movements: [mirrored], delay: delay)
    }
}

