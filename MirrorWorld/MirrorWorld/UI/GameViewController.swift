import SpriteKit
import UIKit

final class GameViewController: UIViewController {
    private let container: AppContainer
    private weak var coordinator: AppCoordinator?
    private let session: GameSession
    private let scene = GameScene(size: .zero)
    private let gameView = SKView()
    private let header = UIView()
    private let titleLabel = UILabel()
    private let ruleLabel = UILabel()
    private let moveLabel = UILabel()
    private let timeLabel = UILabel()
    private let energyLabel = UILabel()
    private let targetLabel = UILabel()
    private let statusLabel = UILabel()
    private let bottomBar = UIStackView()
    private var hasShownCompletion = false
    private var hintButton: MirrorButton!
    private var pauseButton: UIButton!
    private var didShowTutorial = false

    init(container: AppContainer, coordinator: AppCoordinator, session: GameSession) {
        self.container = container
        self.coordinator = coordinator
        self.session = session
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("GameViewController does not support storyboard decoding") }

    override var prefersStatusBarHidden: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        session.delegate = self
        scene.gameDelegate = self
        scene.configure(with: session)
        setupHeader()
        setupBottomBar()
        setupScene()
        updateHUD(with: session.progress)
        container.audio.startAmbient()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didShowTutorial, let tutorial = session.level.tutorial else { return }
        didShowTutorial = true
        session.pause()
        let overlay = TutorialOverlayViewController(tutorial: tutorial)
        overlay.onContinue = { [weak self] in self?.session.resume() }
        present(overlay, animated: true)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let size = gameView.bounds.size
        guard size.width > 1, size.height > 1 else { return }
        scene.updateViewport(to: size)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        container.audio.stopAmbient()
    }

    private func setupHeader() {
        header.translatesAutoresizingMaskIntoConstraints = false
        header.backgroundColor = .clear
        view.addSubview(header)
        let back = UIButton(type: .system)
        back.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        back.tintColor = .mirrorText
        back.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        back.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "REFLECTION \(String(format: "%03d", session.level.id))"
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        titleLabel.textColor = .mirrorText
        ruleLabel.text = session.level.mirrorRule.displayName.uppercased()
        ruleLabel.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        ruleLabel.textColor = UIColor(hex: session.level.mirrorRule.accentHex)
        let titleStack = UIStackView(arrangedSubviews: [titleLabel, ruleLabel])
        titleStack.axis = .vertical
        titleStack.spacing = 2
        titleStack.translatesAutoresizingMaskIntoConstraints = false
        [moveLabel, timeLabel, energyLabel, targetLabel].forEach {
            $0.font = UIFont.monospacedDigitSystemFont(ofSize: 11, weight: .semibold)
            $0.textColor = .mirrorMutedText
            $0.textAlignment = .center
            $0.backgroundColor = UIColor.mirrorSurface.withAlphaComponent(0.82)
            $0.layer.cornerRadius = 8
            $0.clipsToBounds = true
            $0.adjustsFontSizeToFitWidth = true
            $0.minimumScaleFactor = 0.78
        }
        let stats = UIStackView(arrangedSubviews: [moveLabel, timeLabel, energyLabel, targetLabel])
        stats.axis = .horizontal
        stats.spacing = 4
        stats.distribution = .fillEqually
        stats.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(back)
        header.addSubview(titleStack)
        header.addSubview(stats)
        pauseButton = UIButton(type: .system)
        pauseButton.setImage(UIImage(systemName: "pause.circle"), for: .normal)
        pauseButton.tintColor = .mirrorText
        pauseButton.addTarget(self, action: #selector(pauseGame), for: .touchUpInside)
        pauseButton.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(pauseButton)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            header.heightAnchor.constraint(equalToConstant: 88),
            back.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            back.topAnchor.constraint(equalTo: header.topAnchor, constant: 4),
            back.widthAnchor.constraint(equalToConstant: 40),
            back.heightAnchor.constraint(equalToConstant: 40),
            titleStack.leadingAnchor.constraint(equalTo: back.trailingAnchor, constant: 8),
            titleStack.trailingAnchor.constraint(lessThanOrEqualTo: pauseButton.leadingAnchor, constant: -10),
            titleStack.centerYAnchor.constraint(equalTo: back.centerYAnchor),
            pauseButton.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            pauseButton.centerYAnchor.constraint(equalTo: back.centerYAnchor),
            pauseButton.widthAnchor.constraint(equalToConstant: 40),
            pauseButton.heightAnchor.constraint(equalToConstant: 40),
            stats.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 4),
            stats.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -4),
            stats.topAnchor.constraint(equalTo: back.bottomAnchor, constant: 8),
            stats.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    private func setupScene() {
        gameView.translatesAutoresizingMaskIntoConstraints = false
        gameView.backgroundColor = .clear
        gameView.ignoresSiblingOrder = true
        gameView.preferredFramesPerSecond = 60
        gameView.presentScene(scene)
        view.insertSubview(gameView, belowSubview: header)
        NSLayoutConstraint.activate([
            gameView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gameView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gameView.topAnchor.constraint(equalTo: header.bottomAnchor),
            gameView.bottomAnchor.constraint(equalTo: statusLabel.topAnchor, constant: -8)
        ])
    }

    private func setupBottomBar() {
        statusLabel.text = "Swipe a real-world tile to move"
        statusLabel.font = UIFont.systemFont(ofSize: 11, weight: .medium)
        statusLabel.textColor = .mirrorMutedText
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 2
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.axis = .horizontal
        bottomBar.spacing = 8
        bottomBar.distribution = .fillEqually
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        let undo = MirrorButton(title: "Undo", symbol: "arrow.uturn.backward", style: .secondary)
        undo.addTarget(self, action: #selector(undoMove), for: .touchUpInside)
        hintButton = MirrorButton(title: "Hint", symbol: "lightbulb", style: .secondary)
        hintButton.addTarget(self, action: #selector(showHint), for: .touchUpInside)
        let reset = MirrorButton(title: "Reset", symbol: "arrow.counterclockwise", style: .secondary)
        reset.addTarget(self, action: #selector(resetLevel), for: .touchUpInside)
        [undo, hintButton, reset].forEach(bottomBar.addArrangedSubview)
        view.addSubview(statusLabel)
        view.addSubview(bottomBar)
        NSLayoutConstraint.activate([
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24), statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24), statusLabel.bottomAnchor.constraint(equalTo: bottomBar.topAnchor, constant: -5),
            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18), bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18), bottomBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8), bottomBar.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    @objc private func goBack() {
        let alert = UIAlertController(title: "Leave Reflection?", message: "Your current attempt will not be recorded.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Keep Solving", style: .cancel))
        alert.addAction(UIAlertAction(title: "Leave", style: .destructive) { [weak self] _ in
            self?.coordinator?.showHome()
        })
        present(alert, animated: true)
    }

    @objc private func pauseGame() {
        guard session.stateMachine.phase != .paused else { return }
        session.pause()
        let pause = ReflectionPauseViewController()
        pause.onResume = { [weak self] in self?.session.resume() }
        pause.onRestart = { [weak self] in
            self?.session.reset()
            self?.refreshScene()
        }
        pause.onHowToPlay = { [weak self] in
            guard let self else { return }
            let help = HowToPlayViewController()
            self.present(UINavigationController(rootViewController: help), animated: true)
        }
        pause.onExit = { [weak self] in
            self?.coordinator?.showHome()
        }
        if let sheet = pause.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(pause, animated: true)
    }

    @objc private func undoMove() {
        guard session.undo() else { statusLabel.text = "Nothing to undo yet"; return }
        statusLabel.text = "The last decision has been reflected backward"
        refreshScene()
    }

    @objc private func showHint() {
        let detail = session.hintDetail()
        let alert = UIAlertController(title: detail.title, message: detail.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Continue", style: .default))
        present(alert, animated: true)
    }

    @objc private func resetLevel() {
        session.reset()
        statusLabel.text = "The worlds have returned to their first shape"
        refreshScene()
    }

    private func refreshScene() {
        scene.refresh(events: session.lastEvents)
        updateHUD(with: session.progress)
    }

    private func updateHUD(with progress: SessionProgress) {
        moveLabel.text = "MOVES  \(progress.moveCount)/\(progress.level.moveLimit)"
        timeLabel.text = "TIME  \(formatTime(progress.elapsedTime))"
        energyLabel.text = "ENERGY  \(progress.energy)"
        targetLabel.text = "TARGETS  \(progress.remainingTargets)"
        pauseButton?.accessibilityValue = progress.phase == .paused ? "Paused" : "Running"
    }

    private func showCompletion(_ result: LevelResult) {
        guard !hasShownCompletion else { return }
        hasShownCompletion = true
        let newAchievements = container.achievements.evaluate(result: result, level: session.level, progress: container.save.progress)
        container.save.update {
            $0.record(result)
            $0.achievements.formUnion(newAchievements)
        }
        let stars = String(repeating: "★", count: result.stars) + String(repeating: "☆", count: 3 - result.stars)
        let alert = UIAlertController(title: "Reflection Complete", message: "\(stars)\n\n\(result.moves) moves  ·  \(formatTime(result.elapsedTime))\n\(newAchievements.map(\.title).joined(separator: "\n"))", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Replay", style: .default) { [weak self] _ in
            self?.session.reset()
            self?.hasShownCompletion = false
            self?.refreshScene()
        })
        alert.addAction(UIAlertAction(title: "View Route", style: .default) { [weak self] _ in
            guard let self else { return }
            self.navigationController?.pushViewController(SessionReplayViewController(replay: self.session.replay(), level: self.session.level), animated: true)
        })
        if let next = container.levels.nextLevel(after: session.level.id), next.id <= container.save.progress.unlockedLevel {
            alert.addAction(UIAlertAction(title: "Next Reflection", style: .default) { [weak self] _ in
                guard let self else { return }
                self.coordinator?.startLevel(next)
            })
        }
        present(alert, animated: true)
    }

    private func formatTime(_ value: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(value) / 60, Int(value) % 60)
    }
}

extension GameViewController: GameSceneDelegate {
    func gameScene(_ scene: GameScene, didRequestMove tileID: String, direction: MoveDirection) {
        let outcome = session.makeMove(tileID: tileID, direction: direction)
        if !outcome.didMove { statusLabel.text = outcome.failure?.message ?? "That path is blocked in one of the worlds" }
        if outcome.didMove && container.save.progress.settings.hapticsEnabled {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
        refreshScene()
    }

    func gameSceneDidTapEmptySpace(_ scene: GameScene) {
        statusLabel.text = "Only the real world accepts touch"
    }
}

extension GameViewController: GameSessionDelegate {
    func gameSession(_ session: GameSession, didProduce events: [GameEvent]) {
        events.forEach(container.audio.play(event:))
        scene.refresh(events: events)
        if let completed = events.compactMap({ event -> LevelResult? in
            if case .levelCompleted(let result) = event { return result }
            return nil
        }).first {
            showCompletion(completed)
        }
        if let failed = events.compactMap({ event -> FailureReason? in
            if case .levelFailed(let reason) = event { return reason }
            return nil
        }).first {
            let alert = UIAlertController(title: "Reflection Fractured", message: failed.message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Try Again", style: .default) { [weak self] _ in self?.resetLevel() })
            present(alert, animated: true)
        }
    }

    func gameSession(_ session: GameSession, didUpdate progress: SessionProgress) {
        updateHUD(with: progress)
    }
}
