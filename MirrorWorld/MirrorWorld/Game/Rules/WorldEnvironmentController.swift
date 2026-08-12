import Foundation

struct EnvironmentUpdate: Sendable {
    let events: [GameEvent]
    let failure: FailureReason?
    let changed: Bool

    static let unchanged = EnvironmentUpdate(events: [], failure: nil, changed: false)
}

final class WorldEnvironmentController {
    private let movingWallInterval: TimeInterval
    private let clockInterval: TimeInterval

    init(movingWallInterval: TimeInterval = 1.4, clockInterval: TimeInterval = 4) {
        self.movingWallInterval = movingWallInterval
        self.clockInterval = clockInterval
    }

    func update(world: inout WorldState, level: LevelDefinition, elapsedTime: TimeInterval) -> EnvironmentUpdate {
        var events: [GameEvent] = []
        var failure: FailureReason?
        var changed = false
        let movingWallPhase = Int(elapsedTime / movingWallInterval)
        let clockPhase = Int(elapsedTime / clockInterval)

        for key in world.objects.keys.sorted() {
            guard let object = world.objects[key] else { continue }
            switch object.definition.kind {
            case .movingWall:
                guard object.isActive, movingWallPhase > object.phase else { continue }
                let result = advanceMovingWall(objectID: key, world: &world, level: level, phase: movingWallPhase)
                events.append(contentsOf: result.events)
                failure = failure ?? result.failure
                changed = changed || result.changed
            case .clock:
                guard object.isActive, clockPhase > object.phase else { continue }
                let pulseEvents = pulseClock(objectID: key, world: &world, phase: clockPhase)
                events.append(contentsOf: pulseEvents)
                changed = changed || !pulseEvents.isEmpty
            case .pressurePlate:
                let update = updatePressurePlate(objectID: key, world: &world)
                events.append(contentsOf: update)
                changed = changed || !update.isEmpty
            case .fog:
                let update = updateFog(objectID: key, world: &world)
                events.append(contentsOf: update)
                changed = changed || !update.isEmpty
            case .laser:
                if let laserFailure = evaluateLaser(object: object, world: &world, events: &events) {
                    failure = failure ?? laserFailure
                    changed = true
                }
            case .wall, .mirrorGate, .portal, .switchButton, .gravityZone, .oneWayDoor,
                 .rotatingPlatform, .spring, .magneticField, .iceFloor, .conveyor:
                continue
            }
        }
        return EnvironmentUpdate(events: events, failure: failure, changed: changed)
    }

    func resetTransientState(world: inout WorldState) {
        for key in world.objects.keys {
            world.objects.updateValueIfPresent({ object in
                object.phase = 0
                object.coordinate = object.definition.coordinate
                object.activationCount = 0
                object.isActive = object.definition.initiallyActive
            }, forKey: key)
        }
        for key in world.tiles.keys {
            world.tiles.updateValueIfPresent({ tile in
                tile.isVisible = true
                tile.interactionCount = 0
                tile.consecutiveMoves = 0
            }, forKey: key)
        }
    }

    private func advanceMovingWall(
        objectID: String,
        world: inout WorldState,
        level: LevelDefinition,
        phase: Int
    ) -> EnvironmentUpdate {
        guard var object = world.objects[objectID] else { return .unchanged }
        var direction = object.definition.direction ?? .right
        if object.activationCount.isMultiple(of: 2) == false {
            direction = direction.opposite
        }
        var destination = object.coordinate.moved(direction)
        if !canPlaceWall(at: destination, excluding: objectID, world: world, level: level) {
            object.activationCount += 1
            direction = direction.opposite
            destination = object.coordinate.moved(direction)
        }
        guard canPlaceWall(at: destination, excluding: objectID, world: world, level: level) else {
            object.phase = phase
            world.objects[objectID] = object
            return .unchanged
        }
        let origin = object.coordinate
        object.coordinate = destination
        object.phase = phase
        world.objects[objectID] = object
        var events: [GameEvent] = [.objectMoved(side: world.side, objectID: objectID, from: origin, to: destination)]
        var failure: FailureReason?
        if let tile = world.tile(at: destination) {
            if tile.kind == .shadow {
                return EnvironmentUpdate(events: events, failure: nil, changed: true)
            }
            if let escape = escapeCoordinate(for: tile, wallDirection: direction, world: world, level: level) {
                world.tiles.updateValueIfPresent({ $0.coordinate = escape }, forKey: tile.id)
                events.append(.tilePushed(side: world.side, tileID: tile.id))
            } else {
                failure = .deadlock
            }
        }
        return EnvironmentUpdate(events: events, failure: failure, changed: true)
    }

    private func pulseClock(objectID: String, world: inout WorldState, phase: Int) -> [GameEvent] {
        guard var clock = world.objects[objectID] else { return [] }
        clock.phase = phase
        clock.activationCount += 1
        world.objects[objectID] = clock
        guard let channel = clock.definition.channel else {
            return [.objectActivated(side: world.side, objectID: objectID)]
        }
        var events: [GameEvent] = [.objectActivated(side: world.side, objectID: objectID)]
        for key in world.objects.keys.sorted() {
            guard key != objectID, world.objects[key]?.definition.channel == channel else { continue }
            guard world.objects[key]?.definition.kind != .clock else { continue }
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

    private func updatePressurePlate(objectID: String, world: inout WorldState) -> [GameEvent] {
        guard var plate = world.objects[objectID], plate.definition.kind == .pressurePlate else { return [] }
        let isPressed = world.tile(at: plate.coordinate) != nil
        let recordedPressedState = plate.activationCount % 2 == 1
        guard isPressed != recordedPressedState else { return [] }
        plate.activationCount += 1
        world.objects[objectID] = plate
        guard let channel = plate.definition.channel else {
            return [isPressed ? .objectActivated(side: world.side, objectID: objectID) : .objectDeactivated(side: world.side, objectID: objectID)]
        }
        var events: [GameEvent] = [isPressed ? .objectActivated(side: world.side, objectID: objectID) : .objectDeactivated(side: world.side, objectID: objectID)]
        for key in world.objects.keys.sorted() {
            guard key != objectID, world.objects[key]?.definition.channel == channel else { continue }
            guard world.objects[key]?.definition.kind != .pressurePlate else { continue }
            world.objects.updateValueIfPresent({ $0.isActive = isPressed; $0.activationCount += 1 }, forKey: key)
            events.append(isPressed ? .objectActivated(side: world.side, objectID: key) : .objectDeactivated(side: world.side, objectID: key))
        }
        events.append(.channelToggled(side: world.side, channel: channel, isActive: isPressed))
        return events
    }

    private func updateFog(objectID: String, world: inout WorldState) -> [GameEvent] {
        guard let fog = world.objects[objectID], fog.isActive else { return [] }
        var events: [GameEvent] = []
        for key in world.tiles.keys.sorted() {
            guard let tile = world.tiles[key] else { continue }
            let shouldHide = tile.coordinate == fog.coordinate && tile.kind != .shadow
            if shouldHide && tile.isVisible {
                world.tiles.updateValueIfPresent({ $0.isVisible = false }, forKey: key)
                events.append(.tileHidden(side: world.side, tileID: key))
            } else if !shouldHide && !tile.isVisible {
                let isInsideOtherFog = world.objects.values.contains {
                    $0.isActive && $0.definition.kind == .fog && $0.coordinate == tile.coordinate
                }
                if !isInsideOtherFog {
                    world.tiles.updateValueIfPresent({ $0.isVisible = true }, forKey: key)
                    events.append(.tileRevealed(side: world.side, tileID: key))
                }
            }
        }
        return events
    }

    private func evaluateLaser(object: ObjectState, world: inout WorldState, events: inout [GameEvent]) -> FailureReason? {
        guard object.isActive, let tile = world.tile(at: object.coordinate) else { return nil }
        if tile.kind == .shadow { return nil }
        if tile.kind == .explosive {
            world.objects.updateValueIfPresent({ $0.isActive = false; $0.activationCount += 1 }, forKey: object.definition.id)
            world.tiles.updateValueIfPresent({ $0.isBroken = true }, forKey: tile.id)
            events.append(.explosion(side: world.side, coordinate: tile.coordinate))
            events.append(.objectDeactivated(side: world.side, objectID: object.definition.id))
            events.append(.tileBroken(side: world.side, tileID: tile.id))
            return nil
        }
        if tile.kind.isFragile {
            world.tiles.updateValueIfPresent({ $0.isBroken = true }, forKey: tile.id)
            events.append(.tileBroken(side: world.side, tileID: tile.id))
            return .glassBroken
        }
        return .laserHit
    }

    private func canPlaceWall(
        at coordinate: GridCoordinate,
        excluding objectID: String,
        world: WorldState,
        level: LevelDefinition
    ) -> Bool {
        guard level.contains(coordinate) else { return false }
        return world.objects.values.allSatisfy { object in
            guard object.definition.id != objectID, object.isActive else { return true }
            guard object.coordinate == coordinate else { return true }
            return object.definition.kind != .wall && object.definition.kind != .movingWall
        }
    }

    private func escapeCoordinate(
        for tile: TileState,
        wallDirection: MoveDirection,
        world: WorldState,
        level: LevelDefinition
    ) -> GridCoordinate? {
        let preferred = [wallDirection, wallDirection.rotatedClockwise, wallDirection.rotatedCounterclockwise, wallDirection.opposite]
        for direction in preferred {
            let coordinate = tile.coordinate.moved(direction)
            guard level.contains(coordinate), world.tile(at: coordinate) == nil else { continue }
            guard !world.containsBlockingObject(at: coordinate, for: tile, direction: direction) else { continue }
            return coordinate
        }
        return nil
    }
}
