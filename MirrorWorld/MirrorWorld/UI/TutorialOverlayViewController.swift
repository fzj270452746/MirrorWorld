import UIKit

final class TutorialOverlayViewController: UIViewController {
    private let tutorial: TutorialDefinition
    var onContinue: (() -> Void)?
    private let card = ReflectionCardView(accent: .mirrorPrimary)
    private let scrollView = UIScrollView()
    private let contentContainer = UIView()

    init(tutorial: TutorialDefinition) {
        self.tutorial = tutorial
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) { fatalError("TutorialOverlayViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.62)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = false
        scrollView.showsVerticalScrollIndicator = false
        contentContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentContainer)
        card.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.addSubview(card)
        card.addTitle(tutorial.focus)
        card.addHeadline("Start with one clear idea", size: 23)
        card.addCaption(tutorial.message)
        let button = MirrorButton(title: "I UNDERSTAND", symbol: "arrow.right", style: .primary)
        button.addTarget(self, action: #selector(continueTutorial), for: .touchUpInside)
        card.contentStack.addArrangedSubview(button)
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
            card.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor, constant: 22),
            card.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor, constant: -22),
            card.centerYAnchor.constraint(equalTo: contentContainer.centerYAnchor),
            card.topAnchor.constraint(greaterThanOrEqualTo: contentContainer.topAnchor, constant: 20),
            card.bottomAnchor.constraint(lessThanOrEqualTo: contentContainer.bottomAnchor, constant: -20)
        ])
    }

    @objc private func continueTutorial() {
        dismiss(animated: true) { [weak self] in self?.onContinue?() }
    }
}
