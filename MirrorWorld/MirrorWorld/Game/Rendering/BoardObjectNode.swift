import SpriteKit

final class BoardObjectNode: SKNode {
    let objectID: String
    let kind: BoardObjectKind
    private let iconLabel: SKLabelNode
    private let halo: SKShapeNode
    private let beam: SKShapeNode
    private var lastActiveState = true

    init(object: ObjectState, cellSize: CGFloat, side: WorldSide) {
        objectID = object.definition.id
        kind = object.definition.kind
        iconLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        halo = SKShapeNode(circleOfRadius: max(8, cellSize * 0.28))
        beam = SKShapeNode()
        super.init()
        name = "object-\(object.definition.id)"
        configure(object: object, cellSize: cellSize, side: side)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("BoardObjectNode does not support storyboard decoding") }

    func update(object: ObjectState, cellSize: CGFloat, side: WorldSide) {
        position = .zero
        alpha = object.isActive ? 1 : 0.25
        if object.isActive != lastActiveState {
            run(SKAction.sequence([
                SKAction.scale(to: 1.18, duration: 0.08),
                SKAction.scale(to: 1, duration: 0.14)
            ]))
        }
        lastActiveState = object.isActive
        configure(object: object, cellSize: cellSize, side: side)
    }

    func pulse() {
        halo.run(SKAction.sequence([
            SKAction.scale(to: 1.45, duration: 0.18),
            SKAction.fadeOut(withDuration: 0.18),
            SKAction.scale(to: 1, duration: 0),
            SKAction.fadeIn(withDuration: 0.14)
        ]))
    }

    func animateExplosion() {
        let pieces = (0..<8).map { index -> SKShapeNode in
            let piece = SKShapeNode(circleOfRadius: 2)
            piece.fillColor = ScenePalette.gold
            piece.strokeColor = .clear
            piece.position = .zero
            let angle = CGFloat(index) / 8 * .pi * 2
            let offset = CGVector(dx: cos(angle) * 30, dy: sin(angle) * 30)
            piece.run(SKAction.sequence([
                SKAction.move(by: offset, duration: 0.3),
                SKAction.fadeOut(withDuration: 0.16),
                SKAction.removeFromParent()
            ]))
            addChild(piece)
            return piece
        }
        pieces.forEach { $0.zPosition = 5 }
    }

    private func configure(object: ObjectState, cellSize: CGFloat, side: WorldSide) {
        iconLabel.text = object.definition.kind.glyph
        iconLabel.fontSize = max(11, cellSize * 0.25)
        iconLabel.fontColor = color(for: object.definition.kind, side: side)
        iconLabel.verticalAlignmentMode = .center
        iconLabel.horizontalAlignmentMode = .center
        iconLabel.zPosition = 3
        halo.strokeColor = color(for: object.definition.kind, side: side).withAlphaComponent(0.28)
        halo.fillColor = color(for: object.definition.kind, side: side).withAlphaComponent(0.06)
        halo.lineWidth = 1
        halo.zPosition = 1
        beam.removeFromParent()
        if object.definition.kind == .laser {
            beam.path = laserPath(length: cellSize * 0.7, direction: object.definition.direction ?? .right)
            beam.strokeColor = ScenePalette.danger.withAlphaComponent(object.isActive ? 0.6 : 0.12)
            beam.lineWidth = max(1, cellSize * 0.08)
            beam.zPosition = 2
            addChild(beam)
        }
        if iconLabel.parent == nil { addChild(iconLabel) }
        if halo.parent == nil { addChild(halo) }
    }

    private func laserPath(length: CGFloat, direction: MoveDirection) -> CGPath {
        let path = CGMutablePath()
        let destination: CGPoint
        switch direction {
        case .up: destination = CGPoint(x: 0, y: length)
        case .down: destination = CGPoint(x: 0, y: -length)
        case .left: destination = CGPoint(x: -length, y: 0)
        case .right: destination = CGPoint(x: length, y: 0)
        }
        path.move(to: .zero)
        path.addLine(to: destination)
        return path
    }

    private func color(for kind: BoardObjectKind, side: WorldSide) -> SKColor {
        switch kind {
        case .laser: return ScenePalette.danger
        case .portal, .mirrorGate: return side == .left ? ScenePalette.target : ScenePalette.mirrorTarget
        case .switchButton, .pressurePlate: return ScenePalette.target
        case .wall, .movingWall, .oneWayDoor: return ScenePalette.muted
        case .clock: return ScenePalette.gold
        default: return ScenePalette.gold.withAlphaComponent(0.9)
        }
    }
}
