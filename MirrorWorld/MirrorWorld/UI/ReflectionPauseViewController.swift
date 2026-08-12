import UIKit

final class ReflectionPauseViewController: UIViewController {
    var onResume: (() -> Void)?
    var onRestart: (() -> Void)?
    var onHowToPlay: (() -> Void)?
    var onExit: (() -> Void)?

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let scrollView = UIScrollView()
    private let contentContainer = UIView()
    private let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        view.layer.cornerRadius = 28
        buildContent()
    }

    private func buildContent() {
        let orb = DualWorldDiagramView()
        orb.translatesAutoresizingMaskIntoConstraints = false
        orb.heightAnchor.constraint(equalToConstant: 92).isActive = true
        titleLabel.text = "Reflection paused"
        titleLabel.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = .mirrorText
        titleLabel.textAlignment = .center
        subtitleLabel.text = "The worlds are holding their shape. Take a breath and return when you are ready."
        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = .mirrorMutedText
        subtitleLabel.numberOfLines = 0
        subtitleLabel.textAlignment = .center
        stack.axis = .vertical
        stack.spacing = 13
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = false
        contentContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentContainer)
        contentContainer.addSubview(stack)
        stack.addArrangedSubview(orb)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(subtitleLabel)
        addButton(title: "Continue Solving", symbol: "play.fill", style: .primary, action: #selector(resume))
        addButton(title: "How To Play", symbol: "book", style: .secondary, action: #selector(showHowToPlay))
        addButton(title: "Restart Level", symbol: "arrow.counterclockwise", style: .secondary, action: #selector(restart))
        addButton(title: "Leave Reflection", symbol: "xmark", style: .destructive, action: #selector(exitLevel))
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            contentContainer.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentContainer.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentContainer.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentContainer.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            contentContainer.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.frameLayoutGuide.heightAnchor),
            stack.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor, constant: -28),
            stack.centerYAnchor.constraint(equalTo: contentContainer.centerYAnchor),
            stack.topAnchor.constraint(greaterThanOrEqualTo: contentContainer.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentContainer.bottomAnchor, constant: -24)
        ])
    }

    private func addButton(title: String, symbol: String, style: MirrorButton.Style, action: Selector) {
        let button = MirrorButton(title: title, symbol: symbol, style: style)
        button.addTarget(self, action: action, for: .touchUpInside)
        stack.addArrangedSubview(button)
    }

    @objc private func resume() {
        dismiss(animated: true) { [weak self] in self?.onResume?() }
    }

    @objc private func restart() {
        dismiss(animated: true) { [weak self] in self?.onRestart?() }
    }

    @objc private func showHowToPlay() {
        dismiss(animated: true) { [weak self] in self?.onHowToPlay?() }
    }

    @objc private func exitLevel() {
        dismiss(animated: true) { [weak self] in self?.onExit?() }
    }
}
