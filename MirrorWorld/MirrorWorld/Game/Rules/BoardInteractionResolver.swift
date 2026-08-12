import Foundation

struct InteractionResult: Sendable {
    let extraMovement: MoveDirection?
    let extraMovementLimit: Int
    let energyDelta: Int
    let events: [GameEvent]
    let failure: FailureReason?
}

final class BoardInteractionResolver {
    func resolve(tile: TileState, world: inout WorldState, level: LevelDefinition) -> InteractionResult {
        let objects = world.activeObjects(at: tile.coordinate)
        var extraMovement: MoveDirection?
        var extraMovementLimit = 0
        var energyDelta = 0
        var events: [GameEvent] = []
        var failure: FailureReason?
        for object in objects {
            switch object.definition.kind {
            case .portal:
                if let destination = object.definition.linkedCoordinate {
                    let isFree = world.tile(at: destination, excluding: tile.id) == nil
                    let isBlocked = world.containsBlockingObject(at: destination, for: tile, direction: tile.lastDirection ?? .up)
                    if isFree && !isBlocked {
                        world.tiles.updateValueIfPresent({ $0.coordinate = destination; $0.interactionCount += 1 }, forKey: tile.id)
                        events.append(.portalOpened(side: world.side, objectID: object.definition.id))
                        events.append(.tileTeleported(side: world.side, tileID: tile.id))
                    }
                }
            case .spring:
                extraMovement = object.definition.direction ?? .up
                extraMovementLimit = max(extraMovementLimit, 1)
            case .conveyor:
                extraMovement = object.definition.direction ?? .right
                extraMovementLimit = max(extraMovementLimit, 1)
            case .gravityZone:
                if tile.kind != .heavy {
                    extraMovement = object.definition.direction ?? .down
                    extraMovementLimit = max(extraMovementLimit, 1)
                }
            case .switchButton, .pressurePlate:
                events.append(.objectActivated(side: world.side, objectID: object.definition.id))
                events.append(contentsOf: toggleChannel(object.definition.channel, in: &world))
            case .laser:
                if tile.kind.isFragile {
                    world.tiles.updateValueIfPresent({ $0.isBroken = true }, forKey: tile.id)
                    events.append(.tileBroken(side: world.side, tileID: tile.id))
                    failure = .glassBroken
                } else if tile.kind == .explosive {
                    events.append(contentsOf: detonate(tile: tile, in: &world))
                }
            case .fog:
                if tile.kind != .shadow {
                    world.tiles.updateValueIfPresent({ $0.isVisible = false; $0.interactionCount += 1 }, forKey: tile.id)
                    events.append(.tileHidden(side: world.side, tileID: tile.id))
                }
            case .iceFloor:
                if tile.kind == .ice, let direction = tile.lastDirection {
                    extraMovement = direction
                    extraMovementLimit = max(extraMovementLimit, 3)
                }
            case .rotatingPlatform:
                let source = tile.lastDirection ?? object.definition.direction ?? .up
                extraMovement = object.phase.isMultiple(of: 2) ? source.rotatedClockwise : source.rotatedCounterclockwise
                extraMovementLimit = max(extraMovementLimit, 1)
                world.objects.updateValueIfPresent({ $0.phase += 1; $0.activationCount += 1 }, forKey: object.definition.id)
                events.append(.mechanismRotated(side: world.side, objectID: object.definition.id))
            case .magneticField:
                if tile.kind == .metal {
                    extraMovement = magneticDirection(for: object, tile: tile)
                    extraMovementLimit = max(extraMovementLimit, 1)
                    events.append(.tileCharged(side: world.side, tileID: tile.id))
                }
            case .mirrorGate:
                if tile.kind == .mirror {
                    energyDelta += 1
                    events.append(.tileCharged(side: world.side, tileID: tile.id))
                }
            case .clock:
                energyDelta += 2
                world.objects.updateValueIfPresent({ $0.isActive = false; $0.activationCount += 1 }, forKey: object.definition.id)
                events.append(.objectDeactivated(side: world.side, objectID: object.definition.id))
            case .movingWall, .oneWayDoor, .wall:
                break
            }
        }
        revealTileIfNeeded(tile.id, world: &world, objects: objects, events: &events)
        return InteractionResult(
            extraMovement: extraMovement,
            extraMovementLimit: extraMovementLimit,
            energyDelta: energyDelta,
            events: events,
            failure: failure
        )
    }

    private func toggleChannel(_ channel: Int?, in world: inout WorldState) -> [GameEvent] {
        guard let channel else { return [] }
        var events: [GameEvent] = []
        for key in world.objects.keys {
            guard world.objects[key]?.definition.channel == channel else { continue }
            guard world.objects[key]?.definition.kind != .switchButton,
                  world.objects[key]?.definition.kind != .pressurePlate else { continue }
            var isActive = false
            world.objects.updateValueIfPresent({
                $0.isActive.toggle()
                $0.activationCount += 1
                isActive = $0.isActive
            }, forKey: key)
            events.append(isActive ? .objectActivated(side: world.side, objectID: key) : .objectDeactivated(side: world.side, objectID: key))
            events.append(.channelToggled(side: world.side, channel: channel, isActive: isActive))
        }
        return events
    }

    private func detonate(tile: TileState, in world: inout WorldState) -> [GameEvent] {
        var events: [GameEvent] = [.explosion(side: world.side, coordinate: tile.coordinate)]
        for key in world.objects.keys {
            guard let object = world.objects[key] else { continue }
            guard object.coordinate.manhattanDistance(to: tile.coordinate) <= 1 else { continue }
            guard object.definition.kind == .laser || object.definition.kind == .movingWall else { continue }
            world.objects.updateValueIfPresent({ $0.isActive = false; $0.activationCount += 1 }, forKey: key)
            events.append(.objectDeactivated(side: world.side, objectID: key))
        }
        world.tiles.updateValueIfPresent({ $0.isBroken = true; $0.interactionCount += 1 }, forKey: tile.id)
        events.append(.tileBroken(side: world.side, tileID: tile.id))
        return events
    }

    private func magneticDirection(for object: ObjectState, tile: TileState) -> MoveDirection? {
        if let direction = object.definition.direction { return direction }
        let destination = object.definition.linkedCoordinate ?? object.coordinate
        let horizontal = destination.column - tile.coordinate.column
        let vertical = destination.row - tile.coordinate.row
        if abs(horizontal) >= abs(vertical), horizontal != 0 { return horizontal > 0 ? .right : .left }
        if vertical != 0 { return vertical > 0 ? .up : .down }
        return nil
    }

    private func revealTileIfNeeded(
        _ tileID: String,
        world: inout WorldState,
        objects: [ObjectState],
        events: inout [GameEvent]
    ) {
        guard !objects.contains(where: { $0.definition.kind == .fog }) else { return }
        guard world.tiles[tileID]?.isVisible == false else { return }
        world.tiles.updateValueIfPresent({ $0.isVisible = true }, forKey: tileID)
        events.append(.tileRevealed(side: world.side, tileID: tileID))
    }
}
