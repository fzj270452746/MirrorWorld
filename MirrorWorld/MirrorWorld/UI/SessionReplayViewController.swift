import UIKit

final class SessionReplayViewController: UIViewController {
    private let replay: SessionReplay
    private let level: LevelDefinition
    private let header: ScreenHeaderView
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    init(replay: SessionReplay, level: LevelDefinition) {
        self.replay = replay
        self.level = level
        header = ScreenHeaderView(title: "Replay", subtitle: "A readable trace of the last reflection")
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("SessionReplayViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -30),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildContent()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildContent() {
        let summary = ReplayFormatter().summary(for: replay, level: level)
        let hero = ReflectionCardView(accent: .mirrorPrimary)
        hero.addTitle("ROUTE QUALITY")
        hero.addHeadline("\(Int(summary.routeQuality * 100))%", color: .mirrorPrimary, size: 32)
        hero.addCaption(summary.headline)
        hero.addCaption(summary.detail, color: .mirrorMutedText)
        stack.addArrangedSubview(hero)
        let metrics = UIStackView()
        metrics.axis = .horizontal
        metrics.spacing = 10
        metrics.distribution = .fillEqually
        let moves = ReflectionMetricView(title: "MOVES", value: "\(replay.moveCount)", detail: "decisions", tint: .mirrorSecondary)
        let tiles = ReflectionMetricView(title: "FOCUS", value: "\(replay.uniqueTiles)", detail: "tiles used", tint: .mirrorGold)
        let changes = ReflectionMetricView(title: "PULSES", value: "\(replay.ruleChanges)", detail: "rule shifts", tint: .mirrorPrimary)
        [moves, tiles, changes].forEach(metrics.addArrangedSubview)
        stack.addArrangedSubview(metrics)
        let highlights = ReflectionCardView(accent: .mirrorSecondary)
        highlights.addTitle("READING THE ROUTE")
        highlights.addCaption(summary.eventHighlights.map { "• \($0)" }.joined(separator: "\n"))
        stack.addArrangedSubview(highlights)
        let transcript = ReflectionCardView(accent: .mirrorMutedText)
        transcript.addTitle("MOVE TRANSCRIPT")
        transcript.addCaption(formattedMoves())
        stack.addArrangedSubview(transcript)
        let share = MirrorButton(title: "Copy Replay Transcript", symbol: "doc.on.doc", style: .secondary)
        share.addTarget(self, action: #selector(copyTranscript), for: .touchUpInside)
        stack.addArrangedSubview(share)
    }

    @objc private func copyTranscript() {
        UIPasteboard.general.string = ReplayFormatter().transcript(for: replay)
        let alert = UIAlertController(title: "Replay Copied", message: "The move transcript is ready to paste.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Done", style: .default))
        present(alert, animated: true)
    }

    private func formattedMoves() -> String {
        guard !replay.moves.isEmpty else { return "No moves were recorded in this attempt." }
        return replay.moves.map { move in
            let coordinate = move.leftCoordinate.debugDescription
            return "\(String(format: "%02d", move.index + 1))  \(move.tileID)  \(move.direction.rawValue)  \(coordinate)"
        }.joined(separator: "\n")
    }
}
