import SpriteKit

final class BoardRenderer {
    private struct BoardLayout {
        let center: CGPoint
        let cellSize: CGFloat
    }

    private let boardLayer = SKNode()
    private let tileLayer = SKNode()
    private let effectLayer = SKNode()
    private var tileNodes: [String: MirrorTileNode] = [:]
    private var objectNodes: [String: BoardObjectNode] = [:]
    private var targetNodes: [String: SKShapeNode] = [:]
    private var boardSize: CGSize = .zero

    func attach(to scene: SKScene) {
        boardLayer.name = "dual-board"
        tileLayer.name = "tiles"
        effectLayer.name = "effects"
        if boardLayer.parent !== scene {
            boardLayer.removeFromParent()
            scene.addChild(boardLayer)
        }
    }

    func render(level: LevelDefinition, left: WorldState, right: WorldState, in scene: SKScene) {
        boardSize = scene.size
        boardLayer.removeAllChildren()
        tileLayer.removeAllChildren()
        effectLayer.removeAllChildren()
        tileNodes.removeAll()
        objectNodes.removeAll()
        targetNodes.removeAll()
        let layouts = boardLayouts(level: level)
        drawBoard(level: level, side: .left, world: left, layout: layouts.left)
        drawBoard(level: level, side: .right, world: right, layout: layouts.right)
        boardLayer.addChild(tileLayer)
        boardLayer.addChild(effectLayer)
    }

    func animate(events: [GameEvent]) {
        for event in events {
            switch event {
            case .tileMoved(let side, let tileID, _, _), .tilePushed(let side, let tileID):
                tileNode(tileID, side: side)?.pulse()
            case .tileTeleported(let side, let tileID):
                tileNode(tileID, side: side)?.run(SKAction.sequence([SKAction.fadeOut(withDuration: 0.08), SKAction.fadeIn(withDuration: 0.16)]))
            case .tileBroken(let side, let tileID):
                tileNode(tileID, side: side)?.run(SKAction.sequence([SKAction.rotate(byAngle: .pi / 2, duration: 0.12), SKAction.fadeAlpha(to: 0.35, duration: 0.12)]))
            case .tileHidden(let side, let tileID):
                tileNode(tileID, side: side)?.run(SKAction.fadeAlpha(to: 0.22, duration: 0.2))
            case .tileRevealed(let side, let tileID):
                tileNode(tileID, side: side)?.run(SKAction.fadeAlpha(to: 1, duration: 0.2))
            case .tileSlid(let side, let tileID, _):
                tileNode(tileID, side: side)?.pulse()
            case .objectActivated(let side, let objectID), .objectDeactivated(let side, let objectID):
                objectNode(objectID, side: side)?.pulse()
            case .objectMoved(let side, let objectID, _, _):
                objectNode(objectID, side: side)?.pulse()
            case .mechanismRotated(let side, let objectID):
                objectNode(objectID, side: side)?.run(SKAction.rotate(byAngle: .pi / 2, duration: 0.2))
            case .explosion:
                objectNodes.values.forEach { $0.animateExplosion() }
            case .mirrorQueued:
                flash(color: ScenePalette.mirrorTarget)
            case .mirrorRuleChanged:
                flash(color: ScenePalette.gold)
            case .levelCompleted:
                celebrate()
            case .levelFailed:
                shake()
            default:
                break
            }
        }
    }

    func tileID(at point: CGPoint, side: WorldSide) -> String? {
        let candidates = boardLayer.nodes(at: point)
        var tileNode: SKNode?
        for candidate in candidates {
            var current: SKNode? = candidate
            while let node = current {
                if node.name?.hasPrefix("tile-") == true {
                    tileNode = node
                    break
                }
                current = node.parent
            }
            if tileNode != nil { break }
        }
        guard let name = tileNode?.name else { return nil }
        let id = String(name.dropFirst("tile-".count))
        let prefix = side == .left ? "left-" : "right-"
        return tileNodes[prefix + id] == nil ? nil : id
    }

    private func tileNode(_ tileID: String, side: WorldSide) -> MirrorTileNode? {
        tileNodes[(side == .left ? "left-" : "right-") + tileID]
    }

    private func objectNode(_ objectID: String, side: WorldSide) -> BoardObjectNode? {
        objectNodes[(side == .left ? "left-" : "right-") + objectID]
    }

    private func drawBoard(level: LevelDefinition, side: WorldSide, world: WorldState, layout: BoardLayout) {
        let cell = layout.cellSize
        let boardWidth = cell * CGFloat(level.width)
        let boardHeight = cell * CGFloat(level.height)
        let origin = CGPoint(x: layout.center.x - boardWidth / 2 + cell / 2, y: layout.center.y - boardHeight / 2 + cell / 2)
        let panel = SKShapeNode(rectOf: CGSize(width: boardWidth + 26, height: boardHeight + 42), cornerRadius: 22)
        panel.position = layout.center
        panel.fillColor = side == .left ? ScenePalette.panel : ScenePalette.panelHighlight
        panel.strokeColor = side == .left ? ScenePalette.target.withAlphaComponent(0.28) : ScenePalette.mirrorTarget.withAlphaComponent(0.28)
        panel.lineWidth = 1
        panel.zPosition = 0
        boardLayer.addChild(panel)
        let title = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        title.text = side.title
        title.fontSize = min(12, max(10, cell * 0.2))
        title.fontColor = side == .left ? ScenePalette.target : ScenePalette.mirrorTarget
        title.position = CGPoint(x: layout.center.x, y: layout.center.y + boardHeight / 2 + 12)
        title.zPosition = 2
        boardLayer.addChild(title)
        drawGrid(level: level, origin: origin, cell: cell)
        drawTargets(level: level, side: side, origin: origin, cell: cell)
        drawObjects(world: world, origin: origin, cell: cell, side: side)
        for tile in world.tiles.values {
            let node = MirrorTileNode(tileID: tile.id, kind: tile.kind, tileSize: CGSize(width: cell * 0.72, height: cell * 0.78), isMirrorWorld: side == .right)
            node.position = point(for: tile.coordinate, origin: origin, cell: cell)
            node.update(isVisible: tile.isVisible, isBroken: tile.isBroken, direction: tile.lastDirection)
            node.zPosition = 5
            tileLayer.addChild(node)
            tileNodes[(side == .left ? "left-" : "right-") + tile.id] = node
        }
    }

    private func drawGrid(level: LevelDefinition, origin: CGPoint, cell: CGFloat) {
        for row in 0..<level.height {
            for column in 0..<level.width {
                let square = SKShapeNode(rectOf: CGSize(width: cell - 4, height: cell - 4), cornerRadius: 10)
                square.position = point(for: GridCoordinate(column: column, row: row), origin: origin, cell: cell)
                square.fillColor = ScenePalette.grid.withAlphaComponent((row + column).isMultiple(of: 2) ? 0.19 : 0.12)
                square.strokeColor = ScenePalette.grid.withAlphaComponent(0.28)
                square.lineWidth = 0.7
                square.zPosition = 1
                boardLayer.addChild(square)
            }
        }
    }

    private func drawTargets(level: LevelDefinition, side: WorldSide, origin: CGPoint, cell: CGFloat) {
        for target in level.targets {
            let coordinate = side == .left ? target.left : target.right
            let ring = SKShapeNode(circleOfRadius: cell * 0.31)
            ring.position = point(for: coordinate, origin: origin, cell: cell)
            ring.fillColor = .clear
            ring.strokeColor = side == .left ? ScenePalette.target.withAlphaComponent(0.82) : ScenePalette.mirrorTarget.withAlphaComponent(0.82)
            ring.lineWidth = 2
            ring.zPosition = 2
            ring.name = "target-\(side.rawValue)-\(target.id)"
            boardLayer.addChild(ring)
            targetNodes["\(side.rawValue)-\(target.id)"] = ring
        }
    }

    private func drawObjects(world: WorldState, origin: CGPoint, cell: CGFloat, side: WorldSide) {
        for object in world.objects.values {
            let node = BoardObjectNode(object: object, cellSize: cell, side: side)
            node.position = point(for: object.coordinate, origin: origin, cell: cell)
            node.zPosition = 3
            node.alpha = object.isActive ? 0.9 : 0.25
            boardLayer.addChild(node)
            objectNodes[(side == .left ? "left-" : "right-") + object.definition.id] = node
        }
    }

    private func point(for coordinate: GridCoordinate, origin: CGPoint, cell: CGFloat) -> CGPoint {
        CGPoint(x: origin.x + CGFloat(coordinate.column) * cell, y: origin.y + CGFloat(coordinate.row) * cell)
    }

    private func boardLayouts(level: LevelDefinition) -> (left: BoardLayout, right: BoardLayout) {
        let horizontalPadding = min(24, max(14, boardSize.width * 0.04))
        let verticalPadding = min(20, max(10, boardSize.height * 0.025))
        let gap = min(24, max(14, min(boardSize.width, boardSize.height) * 0.035))
        let usesHorizontalLayout = boardSize.width > boardSize.height * 1.15

        if usesHorizontalLayout {
            let slotWidth = (boardSize.width - horizontalPadding * 2 - gap) / 2
            let slotHeight = boardSize.height - verticalPadding * 2
            let cell = fittedCellSize(level: level, slotSize: CGSize(width: slotWidth, height: slotHeight))
            let centerY = boardSize.height / 2
            return (
                BoardLayout(center: CGPoint(x: horizontalPadding + slotWidth / 2, y: centerY), cellSize: cell),
                BoardLayout(center: CGPoint(x: horizontalPadding + slotWidth + gap + slotWidth / 2, y: centerY), cellSize: cell)
            )
        }

        let slotWidth = boardSize.width - horizontalPadding * 2
        let slotHeight = (boardSize.height - verticalPadding * 2 - gap) / 2
        let cell = fittedCellSize(level: level, slotSize: CGSize(width: slotWidth, height: slotHeight))
        let lowerCenterY = verticalPadding + slotHeight / 2
        let upperCenterY = verticalPadding + slotHeight + gap + slotHeight / 2
        return (
            BoardLayout(center: CGPoint(x: boardSize.width / 2, y: upperCenterY), cellSize: cell),
            BoardLayout(center: CGPoint(x: boardSize.width / 2, y: lowerCenterY), cellSize: cell)
        )
    }

    private func fittedCellSize(level: LevelDefinition, slotSize: CGSize) -> CGFloat {
        let panelHorizontalInset: CGFloat = 26
        let panelVerticalInset: CGFloat = 42
        let width = max(1, slotSize.width - panelHorizontalInset) / CGFloat(level.width)
        let height = max(1, slotSize.height - panelVerticalInset) / CGFloat(level.height)
        return max(8, min(width, height))
    }

    private func flash(color: SKColor) {
        let ring = SKShapeNode(circleOfRadius: max(boardSize.width, boardSize.height) * 0.14)
        ring.position = CGPoint(x: boardSize.width / 2, y: boardSize.height / 2)
        ring.fillColor = color.withAlphaComponent(0.1)
        ring.strokeColor = color.withAlphaComponent(0.65)
        ring.lineWidth = 3
        ring.zPosition = 20
        effectLayer.addChild(ring)
        ring.run(SKAction.sequence([SKAction.scale(to: 2.8, duration: 0.28), SKAction.fadeOut(withDuration: 0.25), SKAction.removeFromParent()]))
    }

    private func celebrate() {
        for index in 0..<12 {
            let spark = SKShapeNode(circleOfRadius: 2.5)
            spark.fillColor = index.isMultiple(of: 2) ? ScenePalette.target : ScenePalette.gold
            spark.strokeColor = .clear
            spark.position = CGPoint(x: boardSize.width / 2, y: boardSize.height / 2)
            spark.zPosition = 20
            effectLayer.addChild(spark)
            let angle = CGFloat(index) / 12 * .pi * 2
            let destination = CGPoint(x: cos(angle) * boardSize.width * 0.34, y: sin(angle) * boardSize.width * 0.34)
            spark.run(SKAction.sequence([SKAction.moveBy(x: destination.x, y: destination.y, duration: 0.5), SKAction.fadeOut(withDuration: 0.2), SKAction.removeFromParent()]))
        }
    }

    private func shake() {
        boardLayer.run(SKAction.sequence([SKAction.moveBy(x: -5, y: 0, duration: 0.04), SKAction.moveBy(x: 10, y: 0, duration: 0.08), SKAction.moveBy(x: -5, y: 0, duration: 0.04)]))
    }
}
