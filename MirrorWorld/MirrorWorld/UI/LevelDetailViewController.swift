import UIKit

final class LevelDetailViewController: UIViewController {
    private let item: LevelListItem
    private let container: AppContainer
    private weak var coordinator: AppCoordinator?
    private let header = ScreenHeaderView(title: "Level Details", subtitle: "Study the shape before you enter")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    init(item: LevelListItem, container: AppContainer, coordinator: AppCoordinator) {
        self.item = item
        self.container = container
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("LevelDetailViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        configureScrollView()
        buildContent()
    }

    private func configureScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        stack.axis = .vertical
        stack.spacing = 15
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -30),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
    }

    private func buildContent() {
        let hero = ReflectionCardView(accent: UIColor(hex: item.level.mirrorRule.accentHex))
        hero.addTitle("REFLECTION \(String(format: "%03d", item.level.id))")
        hero.addHeadline(item.level.name, size: 30)
        hero.addCaption(item.level.subtitle)
        let tagRow = UIStackView()
        tagRow.axis = .horizontal
        tagRow.spacing = 8
        tagRow.addArrangedSubview(ReflectionTagView(text: item.level.mirrorRule.shortName, tint: UIColor(hex: item.level.mirrorRule.accentHex)))
        tagRow.addArrangedSubview(ReflectionTagView(text: "CHAPTER \(item.level.chapter)", tint: .mirrorMutedText))
        hero.contentStack.addArrangedSubview(tagRow)
        stack.addArrangedSubview(hero)
        let board = DualWorldDiagramView()
        board.translatesAutoresizingMaskIntoConstraints = false
        board.heightAnchor.constraint(equalToConstant: 90).isActive = true
        stack.addArrangedSubview(board)
        let metrics = UIStackView()
        metrics.axis = .horizontal
        metrics.spacing = 10
        metrics.distribution = .fillEqually
        let moves = ReflectionMetricView(title: "PAR", value: "\(item.level.parMoves)", detail: "ideal moves", tint: .mirrorPrimary)
        let limit = ReflectionMetricView(title: "LIMIT", value: "\(item.level.moveLimit)", detail: "moves allowed", tint: .mirrorSecondary)
        let tiles = ReflectionMetricView(title: "TILES", value: "\(item.level.tiles.count)", detail: "to align", tint: .mirrorGold)
        [moves, limit, tiles].forEach(metrics.addArrangedSubview)
        stack.addArrangedSubview(metrics)
        let rule = ReflectionCardView(accent: .mirrorSecondary)
        rule.addTitle(item.level.mirrorRule.displayName)
        rule.addCaption(item.level.mirrorRule.explanation)
        stack.addArrangedSubview(rule)
        let status = ReflectionCardView(accent: statusColor)
        status.addTitle("PERSONAL BEST")
        if let result = item.result {
            status.addHeadline(String(repeating: "★", count: result.stars) + String(repeating: "☆", count: 3 - result.stars), color: .mirrorGold, size: 25)
            status.addCaption("\(result.moves) moves · \(formatTime(result.elapsedTime)) · \(Int(result.efficiency * 100))% route efficiency")
        } else {
            status.addHeadline("Not yet reflected", color: .mirrorMutedText, size: 21)
            status.addCaption("Complete the chamber to start a personal best.")
        }
        stack.addArrangedSubview(status)
        if let validation = item.validation, validation.hasErrors {
            let warning = ReflectionCardView(accent: .mirrorDanger)
            warning.addTitle("CONTENT NOTE")
            warning.addCaption(validation.summary)
            stack.addArrangedSubview(warning)
        }
        let action = MirrorButton(title: item.isUnlocked ? "ENTER REFLECTION" : "REFLECTION LOCKED", symbol: item.isUnlocked ? "arrow.right" : "lock", style: item.isUnlocked ? .primary : .secondary)
        action.isEnabled = item.isUnlocked
        action.addTarget(self, action: #selector(startLevel), for: .touchUpInside)
        stack.addArrangedSubview(action)
    }

    private var statusColor: UIColor {
        guard item.isUnlocked else { return .mirrorMutedText }
        return item.result == nil ? .mirrorSecondary : .mirrorPrimary
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    @objc private func startLevel() {
        coordinator?.startLevel(item.level)
    }

    private func formatTime(_ value: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(value) / 60, Int(value) % 60)
    }
}
