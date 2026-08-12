import Foundation

struct CollisionContext: Sendable {
    let level: LevelDefinition
    let side: WorldSide
    let world: WorldState
    let tile: TileState
    let destination: GridCoordinate
    let direction: MoveDirection
}

enum CollisionDecision: Sendable {
    case allow
    case blocked(FailureReason?)
    case push(tileID: String)
}

final class TileCollisionDetector {
    func decision(for context: CollisionContext) -> CollisionDecision {
        guard context.level.contains(context.destination) else {
            return .blocked(.tileFell)
        }
        let objects = context.world.activeObjects(at: context.destination)
        if context.world.containsBlockingObject(at: context.destination, for: context.tile, direction: context.direction) {
            if objects.contains(where: { $0.definition.kind == .laser }) && context.tile.kind.isFragile {
                return .blocked(.laserHit)
            }
            return .blocked(nil)
        }
        guard let occupyingTile = context.world.tile(at: context.destination, excluding: context.tile.id) else {
            return .allow
        }
        guard occupyingTile.kind.canBePushed, context.tile.kind != .sticky else { return .blocked(.deadlock) }
        let pushedDestination = context.destination.moved(context.direction)
        guard context.level.contains(pushedDestination),
              context.world.tile(at: pushedDestination) == nil,
              !context.world.containsBlockingObject(at: pushedDestination, for: occupyingTile, direction: context.direction)
        else { return .blocked(.deadlock) }
        return .push(tileID: occupyingTile.id)
    }
}
