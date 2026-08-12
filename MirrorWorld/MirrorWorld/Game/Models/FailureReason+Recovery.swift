import Foundation

extension FailureReason {
    var recoveryTitle: String {
        switch self {
        case .moveLimit: return "Slow the route"
        case .timeLimit: return "Watch the clock"
        case .tileFell: return "Stay inside the frame"
        case .glassBroken: return "Protect fragile tiles"
        case .laserHit: return "Read the beam"
        case .deadlock: return "Unwind the knot"
        case .mirrorConflict: return "Leave space for the reflection"
        }
    }

    var recoveryHint: String {
        switch self {
        case .moveLimit: return "Use Hint to compare your next move with the authored route."
        case .timeLimit: return "Pause before committing to a long chain of automatic movement."
        case .tileFell: return "Check the destination cell and remember the mirror's translated direction."
        case .glassBroken: return "Move glass away from active lasers before solving the target route."
        case .laserHit: return "Shadow and explosive tiles interact with lasers differently."
        case .deadlock: return "Undo one complete decision and try a lower-risk candidate."
        case .mirrorConflict: return "Leave a clear destination in both worlds before the pulse arrives."
        }
    }
}
