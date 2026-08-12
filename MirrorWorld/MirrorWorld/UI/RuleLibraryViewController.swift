import UIKit

final class RuleLibraryViewController: UIViewController {
    private let header = ScreenHeaderView(title: "Mirror Laws", subtitle: "The grammar behind every reflection")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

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
            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildRules()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildRules() {
        let intro = ReflectionCardView(accent: .mirrorGold)
        intro.addTitle("READ THE TRANSLATION")
        intro.addCaption("The rule is not decoration. It is the second half of every move. Learn the translation first, then decide whether the destination is worth the risk.")
        stack.addArrangedSubview(intro)
        for chapter in RuleExplanationCatalog.shared.chaptersSorted() {
            let card = ReflectionCardView(accent: UIColor(hex: chapter.rule.accentHex))
            card.addTitle("\(RuleExplanationCatalog.shared.difficultyLabel(chapter.difficulty)) · \(chapter.rule.shortName)")
            card.addHeadline(chapter.title, size: 22)
            card.addCaption(chapter.summary)
            card.addDivider()
            card.addCaption("TRANSLATION  \(chapter.translation)", color: .mirrorText)
            card.addCaption("PLAN  \(chapter.planningAdvice)")
            card.addCaption("WATCH  \(chapter.warning)", color: .mirrorMutedText)
            let examples = chapter.examples.map { "• \($0)" }.joined(separator: "\n")
            card.addCaption(examples)
            stack.addArrangedSubview(card)
        }
    }
}
