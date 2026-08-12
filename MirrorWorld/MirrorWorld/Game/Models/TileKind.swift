import Foundation

enum TileKind: String, Codable, CaseIterable, Sendable {
    case simple
    case heavy
    case ice
    case sticky
    case metal
    case glass
    case shadow
    case mirror
    case teleport
    case explosive

    var displayName: String {
        rawValue.capitalized
    }

    var glyph: String {
        switch self {
        case .simple: return "中"
        case .heavy: return "山"
        case .ice: return "雪"
        case .sticky: return "竹"
        case .metal: return "金"
        case .glass: return "晶"
        case .shadow: return "影"
        case .mirror: return "鏡"
        case .teleport: return "空"
        case .explosive: return "火"
        }
    }

    var movementCost: Int {
        switch self {
        case .heavy: return 2
        case .sticky: return 2
        default: return 1
        }
    }

    var canBePushed: Bool {
        self != .heavy && self != .sticky
    }

    var isFragile: Bool {
        self == .glass
    }

    var hasMomentum: Bool {
        self == .ice
    }
}

