import UIKit

final class HomeViewController: UIViewController {
    private let container: AppContainer
    private weak var coordinator: AppCoordinator?
    private let background = GradientBackgroundView()
    private let scrollView = UIScrollView()
    private let contentContainer = UIView()
    private let content = UIStackView()
    private let progressLabel = UILabel()
    private let orb = MirrorOrbView()
    private var hasLoad = false

    init(container: AppContainer, coordinator: AppCoordinator) {
        self.container = container
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("HomeViewController does not support storyboard decoding")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        view.addSubview(background)
        background.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            background.topAnchor.constraint(equalTo: view.topAnchor),
            background.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        buildContent()
        NotificationCenter.default.addObserver(self, selector: #selector(refreshProgress), name: .playerProgressDidChange, object: nil)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        refreshProgress()
        orb.startAnimating()
    }

    @objc private func refreshProgress() {
        progressLabel.text = "\(container.save.progress.totalStars) / 360 STARS  ·  \(container.save.progress.unlockedLevel - 1) LEVELS CLEARED"
    }

    private func buildContent() {
        scrollView.alwaysBounceVertical = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentContainer)
        content.axis = .vertical
        content.alignment = .fill
        content.spacing = 22
        content.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.addSubview(content)
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            contentContainer.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentContainer.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentContainer.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentContainer.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            contentContainer.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.frameLayoutGuide.heightAnchor),
            content.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor, constant: 28),
            content.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor, constant: -28),
            content.centerYAnchor.constraint(equalTo: contentContainer.centerYAnchor, constant: 12),
            content.topAnchor.constraint(greaterThanOrEqualTo: contentContainer.topAnchor, constant: 20),
            content.bottomAnchor.constraint(lessThanOrEqualTo: contentContainer.bottomAnchor, constant: -20)
        ])
        let eyebrow = label("A PUZZLE IN TWO REALITIES", size: 12, color: .mirrorPrimary, weight: .bold)
        eyebrow.textAlignment = .center
        let title = label("MIRROR\nWORLD", size: 46, color: .mirrorText, weight: .heavy)
        title.textAlignment = .center
        title.numberOfLines = 2
        let subtitle = label("Every move is a question.\nEvery reflection is an answer.", size: 16, color: .mirrorMutedText, weight: .regular)
        subtitle.textAlignment = .center
        subtitle.numberOfLines = 2
        content.addArrangedSubview(eyebrow)
        content.addArrangedSubview(title)
        content.addArrangedSubview(orb)
        content.addArrangedSubview(subtitle)
        progressLabel.font = UIFont(name: "AvenirNext-Medium", size: 11)
        progressLabel.textColor = .mirrorMutedText
        progressLabel.textAlignment = .center
        content.addArrangedSubview(progressLabel)
        let playButton = MirrorButton(
            title: "BEGIN REFLECTION",
            symbol: "arrow.right",
            style: .primary,
            contentLayout: .vertical
        )
        playButton.addTarget(self, action: #selector(startGame), for: .touchUpInside)
        content.addArrangedSubview(playButton)
        let utilityRow = UIStackView()
        utilityRow.axis = .horizontal
        utilityRow.distribution = .fillEqually
        utilityRow.spacing = 10
        let levelsButton = MirrorButton(title: "Levels", symbol: "square.grid.2x2", style: .secondary, contentLayout: .vertical)
        levelsButton.addTarget(self, action: #selector(showLevels), for: .touchUpInside)
        let statsButton = MirrorButton(title: "Stats", symbol: "chart.bar.xaxis", style: .secondary, contentLayout: .vertical)
        statsButton.addTarget(self, action: #selector(showStats), for: .touchUpInside)
        let settingsButton = MirrorButton(title: "Settings", symbol: "slider.horizontal.3", style: .secondary, contentLayout: .vertical)
        settingsButton.addTarget(self, action: #selector(showSettings), for: .touchUpInside)
        [levelsButton, statsButton, settingsButton].forEach(utilityRow.addArrangedSubview)
        content.addArrangedSubview(utilityRow)
        let discoveryRow = UIStackView()
        discoveryRow.axis = .horizontal
        discoveryRow.distribution = .fillEqually
        discoveryRow.spacing = 10
        let dailyButton = MirrorButton(title: "Daily", symbol: "sun.max", style: .secondary, contentLayout: .vertical)
        dailyButton.addTarget(self, action: #selector(showDaily), for: .touchUpInside)
        let learnButton = MirrorButton(title: "Learn", symbol: "book", style: .secondary, contentLayout: .vertical)
        learnButton.addTarget(self, action: #selector(showHowToPlay), for: .touchUpInside)
        let badgesButton = MirrorButton(title: "Badges", symbol: "seal", style: .secondary, contentLayout: .vertical)
        badgesButton.addTarget(self, action: #selector(showAchievements), for: .touchUpInside)
        [dailyButton, learnButton, badgesButton].forEach(discoveryRow.addArrangedSubview)
        content.addArrangedSubview(discoveryRow)
        
        
    }

    @objc private func startGame() {
        let levelID = min(120, max(1, container.save.progress.unlockedLevel))
        guard let level = try? container.levels.level(id: levelID) else { return }
        coordinator?.startLevel(level)
    }

    @objc private func showLevels() { coordinator?.showLevels() }
    @objc private func showStats() { coordinator?.showStatistics() }
    @objc private func showSettings() { coordinator?.showSettings() }
    @objc private func showDaily() { coordinator?.showDailyChallenge() }
    @objc private func showHowToPlay() { coordinator?.showHowToPlay() }
    @objc private func showAchievements() { coordinator?.showAchievements() }

    private func label(_ text: String, size: CGFloat, color: UIColor, weight: UIFont.Weight) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = UIFont.systemFont(ofSize: size, weight: weight)
        return label
    }
}

private final class MirrorOrbView: UIView {
    private let left = UIView()
    private let right = UIView()
    private let line = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: 110).isActive = true
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    func startAnimating() {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.fromValue = 0.94
        pulse.toValue = 1.08
        pulse.duration = 1.5
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        left.layer.add(pulse, forKey: "pulse")
        right.layer.add(pulse, forKey: "pulse")
    }

    private func configure() {
        [left, right].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.layer.cornerRadius = 42
            $0.layer.shadowColor = UIColor.black.cgColor
            $0.layer.shadowOpacity = 0.28
            $0.layer.shadowRadius = 18
            addSubview($0)
        }
        line.translatesAutoresizingMaskIntoConstraints = false
        line.backgroundColor = .mirrorText.withAlphaComponent(0.5)
        addSubview(line)
        NSLayoutConstraint.activate([
            left.widthAnchor.constraint(equalToConstant: 84), left.heightAnchor.constraint(equalToConstant: 84),
            left.centerYAnchor.constraint(equalTo: centerYAnchor), left.trailingAnchor.constraint(equalTo: centerXAnchor, constant: -3),
            right.widthAnchor.constraint(equalToConstant: 84), right.heightAnchor.constraint(equalToConstant: 84),
            right.centerYAnchor.constraint(equalTo: centerYAnchor), right.leadingAnchor.constraint(equalTo: centerXAnchor, constant: 3),
            line.widthAnchor.constraint(equalToConstant: 2), line.heightAnchor.constraint(equalToConstant: 96),
            line.centerXAnchor.constraint(equalTo: centerXAnchor), line.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        left.backgroundColor = .mirrorPrimary.withAlphaComponent(0.92)
        right.backgroundColor = .mirrorSecondary.withAlphaComponent(0.75)
        left.transform = CGAffineTransform(rotationAngle: -.pi / 10)
        right.transform = CGAffineTransform(rotationAngle: .pi / 10)
    }
}
