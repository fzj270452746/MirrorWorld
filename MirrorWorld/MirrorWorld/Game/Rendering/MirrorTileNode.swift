import SpriteKit

final class MirrorTileNode: SKNode {
    let tileID: String
    private let body: SKShapeNode
    private let side: SKShapeNode
    private let glyph: SKLabelNode
    private let accent: SKShapeNode
    private var tileSize: CGSize = .zero

    init(tileID: String, kind: TileKind, tileSize: CGSize, isMirrorWorld: Bool) {
        self.tileID = tileID
        self.tileSize = tileSize
        body = SKShapeNode(rectOf: tileSize, cornerRadius: 9)
        side = SKShapeNode(rectOf: CGSize(width: tileSize.width, height: 7), cornerRadius: 3)
        glyph = SKLabelNode(fontNamed: "AvenirNext-Bold")
        accent = SKShapeNode(rectOf: CGSize(width: tileSize.width - 12, height: 3), cornerRadius: 1.5)
        super.init()
        name = "tile-\(tileID)"
        configure(kind: kind, isMirrorWorld: isMirrorWorld)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("MirrorTileNode does not support storyboard decoding")
    }

    func update(isVisible: Bool, isBroken: Bool, direction: MoveDirection?) {
        alpha = isVisible ? 1 : 0.22
        body.fillColor = isBroken ? ScenePalette.danger.withAlphaComponent(0.35) : body.fillColor
        if let direction {
            let angle: CGFloat
            switch direction {
            case .up: angle = 0
            case .right: angle = -.pi / 2
            case .down: angle = .pi
            case .left: angle = .pi / 2
            }
            glyph.run(SKAction.rotate(toAngle: angle, duration: 0.12, shortestUnitArc: true))
        }
    }

    func pulse() {
        run(SKAction.sequence([
            SKAction.scale(to: 1.08, duration: 0.08),
            SKAction.scale(to: 1, duration: 0.16)
        ]))
    }

    private func configure(kind: TileKind, isMirrorWorld: Bool) {
        body.fillColor = ScenePalette.tileFront
        body.strokeColor = isMirrorWorld ? ScenePalette.mirrorTarget : ScenePalette.target
        body.lineWidth = 1.2
        body.zPosition = 4
        side.fillColor = ScenePalette.tileSide
        side.strokeColor = .clear
        side.position = CGPoint(x: 0, y: -tileSize.height / 2 - 3)
        side.zPosition = 3
        glyph.text = kind.glyph
        glyph.fontSize = max(18, tileSize.width * 0.42)
        glyph.fontColor = glyphColor(for: kind)
        glyph.verticalAlignmentMode = .center
        glyph.horizontalAlignmentMode = .center
        glyph.zPosition = 5
        accent.fillColor = isMirrorWorld ? ScenePalette.mirrorTarget : ScenePalette.target
        accent.strokeColor = .clear
        accent.position = CGPoint(x: 0, y: -tileSize.height * 0.29)
        accent.zPosition = 5
        addChild(side)
        addChild(body)
        addChild(glyph)
        addChild(accent)
    }

    private func glyphColor(for kind: TileKind) -> SKColor {
        switch kind {
        case .simple: return SKColor(hex: 0xC94B5B)
        case .heavy: return SKColor(hex: 0x3E516B)
        case .ice: return SKColor(hex: 0x438DCE)
        case .sticky: return SKColor(hex: 0x3C9269)
        case .metal: return SKColor(hex: 0x776B90)
        case .glass: return SKColor(hex: 0x48B9C7)
        case .shadow: return SKColor(hex: 0x6A5FA7)
        case .mirror: return SKColor(hex: 0xD68B47)
        case .teleport: return SKColor(hex: 0x4E8AD9)
        case .explosive: return SKColor(hex: 0xD94F44)
        }
    }
}

