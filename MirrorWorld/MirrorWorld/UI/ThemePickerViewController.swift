import UIKit

final class ThemePickerViewController: UIViewController {
    private let container: AppContainer
    private let header = ScreenHeaderView(title: "Themes", subtitle: "Change the light around the board")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    init(container: AppContainer) {
        self.container = container
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("ThemePickerViewController does not support storyboard decoding") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        stack.axis = .vertical
        stack.spacing = 12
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
        let current = container.save.progress.selectedTheme
        for style in ThemeCatalog.shared.allStyles() {
            let row = ThemeOptionView(style: style, selected: style.id == current)
            row.addTarget(self, action: #selector(selectTheme(_:)), for: .touchUpInside)
            row.tag = style.id.rawValue.hashValue
            stack.addArrangedSubview(row)
        }
        let note = ReflectionCardView(accent: .mirrorMutedText)
        note.addTitle("BOARD LIGHTING")
        note.addCaption("Themes change menus and system appearance. The puzzle board keeps its two-world color language so targets remain readable.")
        stack.addArrangedSubview(note)
    }

    @objc private func selectTheme(_ sender: ThemeOptionView) {
        container.save.update { $0.selectedTheme = sender.style.id }
        navigationController?.popViewController(animated: true)
    }
}

private final class ThemeOptionView: UIControl {
    let style: ThemeStyle
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let check = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
    private let swatches = UIStackView()

    init(style: ThemeStyle, selected: Bool) {
        self.style = style
        super.init(frame: .zero)
        backgroundColor = style.surface
        layer.cornerRadius = 18
        layer.borderWidth = selected ? 2 : 1
        layer.borderColor = (selected ? style.primary : UIColor.white.withAlphaComponent(0.06)).cgColor
        titleLabel.text = style.title
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = style.text
        subtitleLabel.text = style.subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        subtitleLabel.textColor = style.muted
        check.tintColor = style.primary
        check.alpha = selected ? 1 : 0
        swatches.axis = .horizontal
        swatches.spacing = 5
        for color in style.previewColors {
            let swatch = UIView()
            swatch.backgroundColor = color
            swatch.layer.cornerRadius = 5
            swatch.widthAnchor.constraint(equalToConstant: 24).isActive = true
            swatch.heightAnchor.constraint(equalToConstant: 24).isActive = true
            swatches.addArrangedSubview(swatch)
        }
        [titleLabel, subtitleLabel, check, swatches].forEach { $0.translatesAutoresizingMaskIntoConstraints = false; addSubview($0) }
        NSLayoutConstraint.activate([
            swatches.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            swatches.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: swatches.trailingAnchor, constant: 14),
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: check.leadingAnchor, constant: -8),
            check.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            check.centerYAnchor.constraint(equalTo: centerYAnchor),
            check.widthAnchor.constraint(equalToConstant: 24),
            check.heightAnchor.constraint(equalToConstant: 24),
            heightAnchor.constraint(equalToConstant: 72)
        ])
    }

    required init?(coder: NSCoder) { fatalError("ThemeOptionView does not support storyboard decoding") }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.72 : 1 }
    }
}
