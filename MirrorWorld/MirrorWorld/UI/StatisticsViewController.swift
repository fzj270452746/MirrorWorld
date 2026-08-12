import UIKit

final class StatisticsViewController: UIViewController {
    private let container: AppContainer
    private let header = ScreenHeaderView(title: "Statistics", subtitle: "The shape of your thinking")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    init(container: AppContainer) {
        self.container = container
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("StatisticsViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        header.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20), header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20), header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor), scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor), scrollView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10), scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24), stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24), stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12), stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28), stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildCards()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildCards() {
        let statistics = container.save.progress.statistics
        let cards: [(String, String, String, UIColor)] = [
            ("REFLECTIONS", "\(statistics.completedLevels)", "levels completed", .mirrorPrimary),
            ("CONSTELLATION", "\(container.save.progress.totalStars)", "stars collected", .mirrorGold),
            ("PRECISION", "\(statistics.perfectLevels)", "perfect clears", .mirrorSecondary),
            ("MOTION", formatTime(statistics.totalPlayTime), "time spent solving", UIColor(hex: 0xFFB45E)),
            ("EFFICIENCY", "\(Int(statistics.bestEfficiency * 100))%", "best route efficiency", UIColor(hex: 0xB9B5FF))
        ]
        cards.forEach { title, value, caption, color in
            let card = UIView()
            card.backgroundColor = .mirrorSurface
            card.layer.cornerRadius = 18
            card.heightAnchor.constraint(equalToConstant: 92).isActive = true
            let accent = UIView()
            accent.backgroundColor = color
            accent.layer.cornerRadius = 2
            accent.translatesAutoresizingMaskIntoConstraints = false
            let titleLabel = makeLabel(title, size: 10, color: .mirrorMutedText, weight: .bold)
            let valueLabel = makeLabel(value, size: 27, color: .mirrorText, weight: .bold)
            let captionLabel = makeLabel(caption, size: 12, color: .mirrorMutedText, weight: .regular)
            let valueStack = UIStackView(arrangedSubviews: [valueLabel, captionLabel])
            valueStack.axis = .horizontal
            valueStack.alignment = .lastBaseline
            valueStack.spacing = 10
            [titleLabel, valueStack].forEach { $0.translatesAutoresizingMaskIntoConstraints = false; card.addSubview($0) }
            card.addSubview(accent)
            NSLayoutConstraint.activate([
                accent.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16), accent.topAnchor.constraint(equalTo: card.topAnchor, constant: 16), accent.widthAnchor.constraint(equalToConstant: 4), accent.heightAnchor.constraint(equalToConstant: 18),
                titleLabel.leadingAnchor.constraint(equalTo: accent.trailingAnchor, constant: 10), titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 15),
                valueStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20), valueStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -15)
            ])
            stack.addArrangedSubview(card)
        }
        let achievementsTitle = makeLabel("ACHIEVEMENTS", size: 12, color: .mirrorPrimary, weight: .bold)
        stack.addArrangedSubview(achievementsTitle)
        let achievementNames = AchievementID.allCases.map { container.save.progress.achievements.contains($0) ? "●  \($0.title)" : "○  \($0.title)" }.joined(separator: "    ")
        let achievements = makeLabel(achievementNames, size: 12, color: .mirrorMutedText, weight: .medium)
        achievements.numberOfLines = 0
        stack.addArrangedSubview(achievements)
    }

    private func makeLabel(_ text: String, size: CGFloat, color: UIColor, weight: UIFont.Weight) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: size, weight: weight)
        label.textColor = color
        return label
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
