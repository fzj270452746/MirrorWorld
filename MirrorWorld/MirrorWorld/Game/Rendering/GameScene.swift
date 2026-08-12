import SpriteKit
import UIKit

protocol GameSceneDelegate: AnyObject {
    func gameScene(_ scene: GameScene, didRequestMove tileID: String, direction: MoveDirection)
    func gameSceneDidTapEmptySpace(_ scene: GameScene)
}

final class GameScene: SKScene {
    weak var gameDelegate: GameSceneDelegate?
    private(set) var session: GameSession?
    private let renderer = BoardRenderer()
    private var touchStart: CGPoint?
    private var activeTileID: String?
    private var lastUpdateTime: TimeInterval = 0
    private var hasRendered = false

    func configure(with session: GameSession) {
        self.session = session
        hasRendered = false
        if let view, view.bounds.size != .zero {
            size = view.bounds.size
            render()
        }
    }

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        if size == .zero {
            size = view.bounds.size
        }
        backgroundColor = ScenePalette.background
        renderer.attach(to: self)
        render()
    }

    func updateViewport(to viewportSize: CGSize) {
        guard viewportSize.width > 1, viewportSize.height > 1 else { return }
        scaleMode = .resizeFill
        if size != viewportSize {
            size = viewportSize
        } else if !hasRendered {
            render()
        }
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        render()
    }

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        session?.update(deltaTime: min(currentTime - lastUpdateTime, 0.2))
        lastUpdateTime = currentTime
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self), let session else { return }
        let id = renderer.tileID(at: point, side: .left)
        guard id != nil else {
            gameDelegate?.gameSceneDidTapEmptySpace(self)
            return
        }
        activeTileID = id
        touchStart = point
        session.beginDragging()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        defer {
            activeTileID = nil
            touchStart = nil
        }
        guard let activeTileID, let touchStart, let end = touches.first?.location(in: self),
              let direction = MoveDirection.from(translationX: end.x - touchStart.x, translationY: end.y - touchStart.y)
        else { return }
        gameDelegate?.gameScene(self, didRequestMove: activeTileID, direction: direction)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        activeTileID = nil
        touchStart = nil
    }

    func refresh(events: [GameEvent] = []) {
        render()
        if !events.isEmpty { renderer.animate(events: events) }
    }

    private func render() {
        guard let session, size.width > 1, size.height > 1 else { return }
        renderer.render(level: session.level, left: session.leftWorld, right: session.rightWorld, in: self)
        hasRendered = true
    }
}
