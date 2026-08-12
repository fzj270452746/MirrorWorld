import UIKit

final class AchievementsViewController: UIViewController {
    private let container: AppContainer
    private let header = ScreenHeaderView(title: "Achievements", subtitle: "Small proofs of clear thinking")
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    init(container: AppContainer) {
        self.container = container
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("AchievementsViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        contentStack.axis = .vertical
        contentStack.spacing = 10
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildContent()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildContent() {
        let earnedCount = container.save.progress.achievements.count
        let intro = ReflectionCardView(accent: .mirrorGold)
        intro.addTitle("COLLECTED")
        intro.addHeadline("\(earnedCount) / \(AchievementID.allCases.count)", color: .mirrorGold, size: 32)
        intro.addCaption(earnedCount == 0 ? "Every achievement begins with one deliberate move." : "Your best reflections leave traces beyond the target rings.")
        contentStack.addArrangedSubview(intro)
        let section = ReflectionSectionHeaderView(title: "The Mirror Ledger")
        contentStack.addArrangedSubview(section)
        for achievement in AchievementID.allCases {
            let unlocked = container.save.progress.achievements.contains(achievement)
            let detail = detail(for: achievement)
            let badge = ReflectionBadgeView(title: achievement.title, detail: detail, tint: tint(for: achievement), unlocked: unlocked)
            badge.accessibilityLabel = "\(achievement.title), \(unlocked ? "unlocked" : "locked")"
            contentStack.addArrangedSubview(badge)
        }
        let footer = ReflectionCardView(accent: .mirrorSecondary)
        footer.addTitle("KEEP EXPLORING")
        footer.addCaption("Try a different rule family, revisit a one-star clear, or solve a daily reflection to discover another angle.")
        contentStack.addArrangedSubview(footer)
    }

    private func detail(for achievement: AchievementID) -> String {
        switch achievement {
        case .firstReflection: return "Complete your first level"
        case .mirrorMaster: return "Collect 180 stars"
        case .twinSolver: return "Complete 20 levels"
        case .noMistake: return "Complete a level without undoing"
        case .speedRunner: return "Complete a level in under 20 seconds"
        case .perfectReflection: return "Earn three stars on a level"
        case .timeTraveler: return "Complete a delayed mirror level"
        case .ghostWalker: return "Complete a ghost mirror level"
        }
    }

    private func tint(for achievement: AchievementID) -> UIColor {
        switch achievement {
        case .mirrorMaster, .perfectReflection: return .mirrorGold
        case .timeTraveler, .ghostWalker: return .mirrorSecondary
        case .noMistake, .speedRunner: return .mirrorPrimary
        case .firstReflection, .twinSolver: return UIColor(hex: 0xFFB45E)
        }
    }
}
