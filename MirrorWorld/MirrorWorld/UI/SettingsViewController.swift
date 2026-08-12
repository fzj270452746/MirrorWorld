import UIKit

final class SettingsViewController: UIViewController {
    private let container: AppContainer
    private let header = ScreenHeaderView(title: "Settings", subtitle: "Tune the atmosphere")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    init(container: AppContainer) {
        self.container = container
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("SettingsViewController does not support storyboard decoding") }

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
        buildSettings()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildSettings() {
        setting(title: "Sound Effects", subtitle: "Wood, glass and mirror feedback", keyPath: \GameSettings.soundEnabled)
        setting(title: "Ambient Music", subtitle: "A quiet current under each puzzle", keyPath: \GameSettings.musicEnabled)
        setting(title: "Haptic Feedback", subtitle: "Tactile confirmation for every move", keyPath: \GameSettings.hapticsEnabled)
        setting(title: "Reduce Motion", subtitle: "Use softer transitions and particles", keyPath: \GameSettings.reduceMotion)
        setting(title: "Show Move Hints", subtitle: "Allow a small nudge when you pause", keyPath: \GameSettings.showMoveHints)
        let themes = MirrorButton(title: "Board Themes", symbol: "paintpalette", style: .secondary)
        themes.addTarget(self, action: #selector(showThemes), for: .touchUpInside)
        stack.addArrangedSubview(themes)
        let help = MirrorButton(title: "How To Play", symbol: "book", style: .secondary)
        help.addTarget(self, action: #selector(showHowToPlay), for: .touchUpInside)
        stack.addArrangedSubview(help)
        let reset = MirrorButton(title: "Reset Progress", symbol: "arrow.counterclockwise", style: .destructive)
        reset.addTarget(self, action: #selector(resetProgress), for: .touchUpInside)
        stack.addArrangedSubview(reset)
    }

    private func setting(title: String, subtitle: String, keyPath: WritableKeyPath<GameSettings, Bool>) {
        let row = UIView()
        row.backgroundColor = .mirrorSurface
        row.layer.cornerRadius = 16
        row.heightAnchor.constraint(equalToConstant: 72).isActive = true
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .mirrorText
        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        subtitleLabel.textColor = .mirrorMutedText
        let labels = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        labels.axis = .vertical
        labels.spacing = 3
        labels.translatesAutoresizingMaskIntoConstraints = false
        let toggle = UISwitch()
        toggle.onTintColor = .mirrorPrimary
        toggle.isOn = container.save.progress.settings[keyPath: keyPath]
        toggle.tag = settingTag(for: keyPath)
        toggle.addTarget(self, action: #selector(settingChanged(_:)), for: .valueChanged)
        toggle.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(labels)
        row.addSubview(toggle)
        NSLayoutConstraint.activate([
            labels.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16), labels.centerYAnchor.constraint(equalTo: row.centerYAnchor), labels.trailingAnchor.constraint(lessThanOrEqualTo: toggle.leadingAnchor, constant: -10),
            toggle.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16), toggle.centerYAnchor.constraint(equalTo: row.centerYAnchor)
        ])
        stack.addArrangedSubview(row)
    }

    @objc private func settingChanged(_ sender: UISwitch) {
        container.save.update {
            switch sender.tag {
            case 1: $0.settings.soundEnabled = sender.isOn
            case 2: $0.settings.musicEnabled = sender.isOn
            case 3: $0.settings.hapticsEnabled = sender.isOn
            case 4: $0.settings.reduceMotion = sender.isOn
            case 5: $0.settings.showMoveHints = sender.isOn
            default: break
            }
        }
        if sender.tag == 1 { container.audio.setSoundEnabled(sender.isOn) }
        if sender.tag == 2 { container.audio.setMusicEnabled(sender.isOn) }
    }

    @objc private func resetProgress() {
        let alert = UIAlertController(title: "Reset Everything?", message: "All stars, clears and achievements will be removed from this device.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in self?.container.save.reset() })
        present(alert, animated: true)
    }

    @objc private func showThemes() {
        navigationController?.pushViewController(ThemePickerViewController(container: container), animated: true)
    }

    @objc private func showHowToPlay() {
        navigationController?.pushViewController(HowToPlayViewController(), animated: true)
    }

    private func settingTag(for keyPath: WritableKeyPath<GameSettings, Bool>) -> Int {
        switch keyPath {
        case \GameSettings.soundEnabled: return 1
        case \GameSettings.musicEnabled: return 2
        case \GameSettings.hapticsEnabled: return 3
        case \GameSettings.reduceMotion: return 4
        case \GameSettings.showMoveHints: return 5
        default: return 0
        }
    }
}
