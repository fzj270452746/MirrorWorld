import Foundation

enum WorldSide: String, Codable, CaseIterable, Sendable {
    case left
    case right

    var opposite: WorldSide {
        self == .left ? .right : .left
    }

    var title: String {
        self == .left ? "REAL WORLD" : "MIRROR WORLD"
    }
}

