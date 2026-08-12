import Foundation

struct MirroredMovement: Hashable, Sendable {
    let tileID: String
    let sourceDirection: MoveDirection
    let direction: MoveDirection
    let delay: TimeInterval
    let repeatIndex: Int
    let visibility: VisibilityInstruction

    enum VisibilityInstruction: String, Hashable, Sendable {
        case visible
        case fadeAfterMove
        case ignore
    }
}

struct MirrorResolution: Sendable {
    let rule: MirrorRuleKind
    let movements: [MirroredMovement]
    let delay: TimeInterval
}

