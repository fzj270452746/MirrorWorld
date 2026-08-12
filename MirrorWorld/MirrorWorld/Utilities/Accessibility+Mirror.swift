import UIKit

enum MirrorAccessibility {
    static func configure(_ view: UIView, label: String, hint: String? = nil, value: String? = nil, traits: UIAccessibilityTraits = []) {
        view.isAccessibilityElement = true
        view.accessibilityLabel = label
        view.accessibilityHint = hint
        view.accessibilityValue = value
        view.accessibilityTraits = traits
    }

    static func configureButton(_ button: UIButton, label: String, hint: String? = nil, selected: Bool = false) {
        configure(button, label: label, hint: hint, traits: selected ? [.button, .selected] : [.button])
    }

    static func tileLabel(id: String, kind: TileKind, side: WorldSide, coordinate: GridCoordinate, isTarget: Bool) -> String {
        let world = side == .left ? "real world" : "mirror world"
        let target = isTarget ? " on a target" : ""
        return "\(kind.displayName) tile \(id.replacingOccurrences(of: "-", with: " ")) in the \(world), column \(coordinate.column + 1), row \(coordinate.row + 1)\(target)"
    }

    static func objectLabel(_ object: ObjectState, side: WorldSide) -> String {
        let state = object.isActive ? "active" : "inactive"
        return "\(object.definition.kind.rawValue) in the \(side.rawValue) world, \(state), column \(object.coordinate.column + 1), row \(object.coordinate.row + 1)"
    }

    static func postMove(tile: TileState, side: WorldSide, destination: GridCoordinate) {
        let world = side == .left ? "real" : "mirror"
        UIAccessibility.post(notification: .announcement, argument: "\(tile.kind.displayName) moved in the \(world) world to column \(destination.column + 1), row \(destination.row + 1)")
    }

    static func postEvent(_ event: GameEvent) {
        let message: String
        switch event {
        case .mirrorQueued: message = "Reflection queued"
        case .mirrorExecuted: message = "Delayed reflection executed"
        case .levelCompleted: message = "Reflection complete"
        case .levelFailed(let reason): message = reason.message
        case .explosion: message = "Explosion disabled a nearby mechanism"
        case .tileTeleported: message = "Tile teleported"
        case .tileBroken: message = "A fragile tile broke"
        default: return
        }
        UIAccessibility.post(notification: .announcement, argument: message)
    }
}
