import Foundation

struct BoardCell: Hashable, Sendable {
    let coordinate: GridCoordinate
    let tile: TileState?
    let objects: [ObjectState]
    let target: TargetDefinition?
    let isInsideBoard: Bool

    var isOccupied: Bool {
        tile != nil
    }

    var hasBlockingObject: Bool {
        objects.contains { $0.isActive && $0.definition.kind.blocksMovement }
    }

    var activeObjectKinds: Set<BoardObjectKind> {
        Set(objects.filter(\.isActive).map(\.definition.kind))
    }

    var isTargetSatisfied: Bool {
        guard let target, let tile else { return false }
        guard !tile.isBroken else { return false }
        guard let acceptedKind = target.accepts else { return true }
        return acceptedKind == tile.kind
    }
}

struct BoardAnalysis: Sendable {
    let side: WorldSide
    let width: Int
    let height: Int
    let cells: [GridCoordinate: BoardCell]
    let reachableCoordinatesByTile: [String: Set<GridCoordinate>]
    let unsatisfiedTargets: [TargetDefinition]
    let hazards: Set<GridCoordinate>
    let interactionCells: Set<GridCoordinate>

    func cell(at coordinate: GridCoordinate) -> BoardCell? {
        cells[coordinate]
    }

    func reachableCoordinates(for tileID: String) -> Set<GridCoordinate> {
        reachableCoordinatesByTile[tileID] ?? []
    }

    func targetCoordinate(_ target: TargetDefinition) -> GridCoordinate {
        side == .left ? target.left : target.right
    }

    func distanceToClosestTarget(from coordinate: GridCoordinate, kind: TileKind) -> Int? {
        unsatisfiedTargets
            .filter { $0.accepts == nil || $0.accepts == kind }
            .map { coordinate.manhattanDistance(to: targetCoordinate($0)) }
            .min()
    }
}

final class BoardAnalyzer {
    func analyze(world: WorldState, level: LevelDefinition) -> BoardAnalysis {
        var cells: [GridCoordinate: BoardCell] = [:]
        var hazards: Set<GridCoordinate> = []
        var interactions: Set<GridCoordinate> = []

        for row in 0..<level.height {
            for column in 0..<level.width {
                let coordinate = GridCoordinate(column: column, row: row)
                let objects = world.objects.values.filter { $0.coordinate == coordinate }
                let target = level.targets.first {
                    let targetCoordinate = world.side == .left ? $0.left : $0.right
                    return targetCoordinate == coordinate
                }
                let cell = BoardCell(
                    coordinate: coordinate,
                    tile: world.tile(at: coordinate),
                    objects: objects,
                    target: target,
                    isInsideBoard: true
                )
                cells[coordinate] = cell
                if objects.contains(where: { isHazard($0) }) {
                    hazards.insert(coordinate)
                }
                if objects.contains(where: { isInteraction($0.definition.kind) }) {
                    interactions.insert(coordinate)
                }
            }
        }

        let reachable = Dictionary(uniqueKeysWithValues: world.tiles.values.map { tile in
            (tile.id, floodFill(tile: tile, world: world, level: level))
        })
        let unsatisfied = level.targets.filter { target in
            let coordinate = world.side == .left ? target.left : target.right
            guard let tile = world.tile(at: coordinate), !tile.isBroken else { return true }
            return target.accepts.map { $0 != tile.kind } ?? false
        }
        return BoardAnalysis(
            side: world.side,
            width: level.width,
            height: level.height,
            cells: cells,
            reachableCoordinatesByTile: reachable,
            unsatisfiedTargets: unsatisfied,
            hazards: hazards,
            interactionCells: interactions
        )
    }

    func shortestPath(
        for tile: TileState,
        to destination: GridCoordinate,
        world: WorldState,
        level: LevelDefinition
    ) -> [MoveDirection]? {
        guard level.contains(tile.coordinate), level.contains(destination) else { return nil }
        if tile.coordinate == destination { return [] }
        var frontier: [GridCoordinate] = [tile.coordinate]
        var visited: Set<GridCoordinate> = [tile.coordinate]
        var parent: [GridCoordinate: (GridCoordinate, MoveDirection)] = [:]

        while !frontier.isEmpty {
            let current = frontier.removeFirst()
            for direction in MoveDirection.allCases {
                let next = current.moved(direction)
                guard !visited.contains(next) else { continue }
                guard canTraverse(
                    tile: tile,
                    from: current,
                    to: next,
                    direction: direction,
                    world: world,
                    level: level,
                    destination: destination
                ) else { continue }
                visited.insert(next)
                parent[next] = (current, direction)
                if next == destination {
                    return reconstructPath(from: tile.coordinate, to: destination, parent: parent)
                }
                frontier.append(next)
            }
        }
        return nil
    }

    func connectedComponents(world: WorldState, level: LevelDefinition) -> [[GridCoordinate]] {
        var remaining = Set((0..<level.height).flatMap { row in
            (0..<level.width).map { GridCoordinate(column: $0, row: row) }
        })
        var components: [[GridCoordinate]] = []

        while let start = remaining.first {
            var component: [GridCoordinate] = []
            var frontier = [start]
            remaining.remove(start)
            while let current = frontier.popLast() {
                component.append(current)
                for direction in MoveDirection.allCases {
                    let next = current.moved(direction)
                    guard remaining.contains(next) else { continue }
                    let objects = world.activeObjects(at: next)
                    guard objects.allSatisfy({ !$0.definition.kind.blocksMovement }) else { continue }
                    remaining.remove(next)
                    frontier.append(next)
                }
            }
            components.append(component)
        }
        return components.sorted { $0.count > $1.count }
    }

    private func floodFill(tile: TileState, world: WorldState, level: LevelDefinition) -> Set<GridCoordinate> {
        guard !tile.isBroken, level.contains(tile.coordinate) else { return [] }
        var visited: Set<GridCoordinate> = [tile.coordinate]
        var frontier: [GridCoordinate] = [tile.coordinate]

        while !frontier.isEmpty {
            let current = frontier.removeFirst()
            for direction in MoveDirection.allCases {
                let next = current.moved(direction)
                guard !visited.contains(next) else { continue }
                guard canTraverse(
                    tile: tile,
                    from: current,
                    to: next,
                    direction: direction,
                    world: world,
                    level: level,
                    destination: nil
                ) else { continue }
                visited.insert(next)
                frontier.append(next)
            }
        }
        return visited
    }

    private func canTraverse(
        tile: TileState,
        from: GridCoordinate,
        to coordinate: GridCoordinate,
        direction: MoveDirection,
        world: WorldState,
        level: LevelDefinition,
        destination: GridCoordinate?
    ) -> Bool {
        guard level.contains(coordinate) else { return false }
        if let occupyingTile = world.tile(at: coordinate, excluding: tile.id), coordinate != destination {
            if tile.kind == .shadow { return true }
            if !occupyingTile.kind.canBePushed { return false }
            let pushDestination = coordinate.moved(direction)
            guard level.contains(pushDestination), world.tile(at: pushDestination) == nil else { return false }
        }
        for object in world.activeObjects(at: coordinate) {
            switch object.definition.kind {
            case .wall, .movingWall:
                return false
            case .laser:
                if tile.kind != .explosive && tile.kind != .shadow { return false }
            case .oneWayDoor:
                if let allowedDirection = object.definition.direction, allowedDirection != direction { return false }
            case .mirrorGate:
                if tile.kind != .mirror && tile.kind != .shadow { return false }
            default:
                continue
            }
        }
        return true
    }

    private func reconstructPath(
        from start: GridCoordinate,
        to destination: GridCoordinate,
        parent: [GridCoordinate: (GridCoordinate, MoveDirection)]
    ) -> [MoveDirection] {
        var coordinate = destination
        var directions: [MoveDirection] = []
        while coordinate != start, let step = parent[coordinate] {
            directions.append(step.1)
            coordinate = step.0
        }
        return directions.reversed()
    }

    private func isHazard(_ object: ObjectState) -> Bool {
        guard object.isActive else { return false }
        switch object.definition.kind {
        case .laser, .gravityZone, .movingWall, .clock:
            return true
        default:
            return false
        }
    }

    private func isInteraction(_ kind: BoardObjectKind) -> Bool {
        switch kind {
        case .portal, .switchButton, .pressurePlate, .rotatingPlatform, .spring,
             .magneticField, .fog, .iceFloor, .conveyor, .mirrorGate, .oneWayDoor:
            return true
        case .wall, .laser, .movingWall, .gravityZone, .clock:
            return false
        }
    }
}
