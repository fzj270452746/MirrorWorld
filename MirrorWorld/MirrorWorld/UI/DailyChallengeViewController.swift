import UIKit

final class DailyChallengeViewController: UIViewController {
    private let container: AppContainer
    private weak var coordinator: AppCoordinator?
    private let header = ScreenHeaderView(title: "Daily Reflection", subtitle: "One board, one chance to see differently")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private var challenge: DailyChallenge?

    init(container: AppContainer, coordinator: AppCoordinator) {
        self.container = container
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("DailyChallengeViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)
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
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildContent()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildContent() {
        guard let daily = container.dailyChallenges.challenge(repository: container.levels), let level = try? container.levels.level(id: daily.sourceLevelID) else {
            let empty = ReflectionEmptyStateView(symbol: "calendar.badge.exclamationmark", title: "No Daily Board", detail: "The campaign data is still loading. Return to the home screen and try again.")
            stack.addArrangedSubview(empty)
            return
        }
        challenge = daily
        let completed = container.dailyChallenges.result(for: daily)
        let card = ReflectionCardView(accent: .mirrorGold)
        card.addTitle("TODAY · \(daily.dateKey)")
        card.addHeadline(daily.title, color: .mirrorGold, size: 25)
        card.addCaption("Based on \(level.name). The modifier for today is \(daily.modifier.title): \(daily.modifier.explanation)")
        stack.addArrangedSubview(card)
        let streak = ReflectionMetricView(title: "STREAK", value: "\(container.dailyChallenges.streak())", detail: "days aligned", tint: .mirrorGold)
        streak.setProgress(Double(min(7, container.dailyChallenges.streak())) / 7)
        stack.addArrangedSubview(streak)
        let start = MirrorButton(title: completed == nil ? "BEGIN TODAY'S BOARD" : "REPLAY TODAY'S BOARD", symbol: "sun.max", style: .primary)
        start.addTarget(self, action: #selector(startChallenge), for: .touchUpInside)
        stack.addArrangedSubview(start)
        if let completed {
            let result = ReflectionCardView(accent: .mirrorPrimary)
            result.addTitle("RECORDED RESULT")
            result.addHeadline(String(repeating: "★", count: completed.stars) + String(repeating: "☆", count: 3 - completed.stars), color: .mirrorGold, size: 23)
            result.addCaption("\(completed.moves) moves · \(formatTime(completed.elapsedTime)) · completed \(completed.completedAt.formatted(date: .abbreviated, time: .shortened))")
            stack.addArrangedSubview(result)
        }
        let rules = ReflectionCardView(accent: .mirrorSecondary)
        rules.addTitle("DAILY PLEDGE")
        rules.addCaption("Daily boards are optional, local and never remove campaign progress. Your best result is kept on this device and can be replayed whenever you want.")
        stack.addArrangedSubview(rules)
    }

    @objc private func startChallenge() {
        guard let challenge, let level = try? container.levels.level(id: challenge.sourceLevelID) else { return }
        coordinator?.startLevel(level)
    }

    private func formatTime(_ value: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(value) / 60, Int(value) % 60)
    }
}
