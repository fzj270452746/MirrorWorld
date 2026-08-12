import UIKit

final class ReflectionCardView: UIView {
    let contentStack = UIStackView()
    private let accentView = UIView()

    init(accent: UIColor = .mirrorPrimary, radius: CGFloat = 18) {
        super.init(frame: .zero)
        backgroundColor = .mirrorSurface
        layer.cornerRadius = radius
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.withAlphaComponent(0.2).cgColor
        layer.shadowOpacity = 1
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 7)
        accentView.backgroundColor = accent
        accentView.layer.cornerRadius = 2
        accentView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(accentView)
        contentStack.axis = .vertical
        contentStack.spacing = 7
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentStack)
        NSLayoutConstraint.activate([
            accentView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            accentView.topAnchor.constraint(equalTo: topAnchor, constant: 18),
            accentView.widthAnchor.constraint(equalToConstant: 4),
            accentView.heightAnchor.constraint(equalToConstant: 22),
            contentStack.leadingAnchor.constraint(equalTo: accentView.trailingAnchor, constant: 12),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            contentStack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)
        ])
    }

    required init?(coder: NSCoder) { fatalError("ReflectionCardView does not support storyboard decoding") }

    func setAccent(_ color: UIColor) {
        accentView.backgroundColor = color
    }

    func addTitle(_ text: String, color: UIColor = .mirrorMutedText) {
        let label = UILabel()
        label.text = text.uppercased()
        label.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        label.textColor = color
        label.letterSpacing(1.2)
        contentStack.addArrangedSubview(label)
    }

    func addHeadline(_ text: String, color: UIColor = .mirrorText, size: CGFloat = 25) {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: size, weight: .bold)
        label.textColor = color
        label.adjustsFontSizeToFitWidth = true
        contentStack.addArrangedSubview(label)
    }

    func addCaption(_ text: String, color: UIColor = .mirrorMutedText) {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        label.textColor = color
        label.numberOfLines = 0
        contentStack.addArrangedSubview(label)
    }

    func addDivider() {
        let divider = UIView()
        divider.backgroundColor = .mirrorMutedText.withAlphaComponent(0.14)
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
        contentStack.addArrangedSubview(divider)
    }
}

final class ReflectionMetricView: UIView {
    private let valueLabel = UILabel()
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .default)

    init(title: String, value: String, detail: String, tint: UIColor = .mirrorPrimary) {
        super.init(frame: .zero)
        backgroundColor = .mirrorSurface
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        titleLabel.text = title.uppercased()
        titleLabel.font = UIFont.systemFont(ofSize: 9, weight: .bold)
        titleLabel.textColor = .mirrorMutedText
        titleLabel.letterSpacing(0.9)
        valueLabel.text = value
        valueLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 24, weight: .bold)
        valueLabel.textColor = .mirrorText
        detailLabel.text = detail
        detailLabel.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        detailLabel.textColor = .mirrorMutedText
        progressView.progressTintColor = tint
        progressView.trackTintColor = tint.withAlphaComponent(0.13)
        progressView.layer.cornerRadius = 2
        progressView.clipsToBounds = true
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel, detailLabel, progressView])
        stack.axis = .vertical
        stack.spacing = 5
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 13),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -13),
            heightAnchor.constraint(greaterThanOrEqualToConstant: 108)
        ])
    }

    required init?(coder: NSCoder) { fatalError("ReflectionMetricView does not support storyboard decoding") }

    func setProgress(_ value: Double, animated: Bool = false) {
        let clamped = Float(max(0, min(1, value)))
        progressView.setProgress(clamped, animated: animated)
    }
}

final class ReflectionBadgeView: UIView {
    private let dot = UIView()
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()

    init(title: String, detail: String, tint: UIColor, unlocked: Bool) {
        super.init(frame: .zero)
        backgroundColor = unlocked ? tint.withAlphaComponent(0.12) : .mirrorSurface
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        dot.backgroundColor = unlocked ? tint : .mirrorMutedText.withAlphaComponent(0.3)
        dot.layer.cornerRadius = 8
        dot.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = unlocked ? title : "Locked Reflection"
        titleLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = unlocked ? .mirrorText : .mirrorMutedText
        detailLabel.text = unlocked ? detail : "Complete more levels to reveal this badge"
        detailLabel.font = UIFont.systemFont(ofSize: 10, weight: .regular)
        detailLabel.textColor = .mirrorMutedText
        detailLabel.numberOfLines = 2
        let labels = UIStackView(arrangedSubviews: [titleLabel, detailLabel])
        labels.axis = .vertical
        labels.spacing = 3
        labels.translatesAutoresizingMaskIntoConstraints = false
        addSubview(dot)
        addSubview(labels)
        NSLayoutConstraint.activate([
            dot.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            dot.centerYAnchor.constraint(equalTo: centerYAnchor),
            dot.widthAnchor.constraint(equalToConstant: 16),
            dot.heightAnchor.constraint(equalToConstant: 16),
            labels.leadingAnchor.constraint(equalTo: dot.trailingAnchor, constant: 12),
            labels.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            labels.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            labels.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            heightAnchor.constraint(greaterThanOrEqualToConstant: 62)
        ])
    }

    required init?(coder: NSCoder) { fatalError("ReflectionBadgeView does not support storyboard decoding") }
}

final class ReflectionProgressRingView: UIView {
    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    private let valueLabel = UILabel()
    private let captionLabel = UILabel()
    private var progress: CGFloat = 0

    init(value: Double, caption: String, tint: UIColor = .mirrorPrimary) {
        super.init(frame: .zero)
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.white.withAlphaComponent(0.08).cgColor
        trackLayer.lineWidth = 8
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = tint.cgColor
        progressLayer.lineWidth = 8
        progressLayer.lineCap = .round
        layer.addSublayer(trackLayer)
        layer.addSublayer(progressLayer)
        valueLabel.textAlignment = .center
        valueLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 22, weight: .bold)
        valueLabel.textColor = .mirrorText
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        captionLabel.text = caption.uppercased()
        captionLabel.font = UIFont.systemFont(ofSize: 8, weight: .bold)
        captionLabel.textColor = .mirrorMutedText
        captionLabel.textAlignment = .center
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(valueLabel)
        addSubview(captionLabel)
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 112),
            heightAnchor.constraint(equalToConstant: 112),
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            valueLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -6),
            captionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            captionLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            captionLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 2)
        ])
        setProgress(value, animated: false)
    }

    required init?(coder: NSCoder) { fatalError("ReflectionProgressRingView does not support storyboard decoding") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - 8
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -.pi / 2, endAngle: .pi * 1.5, clockwise: true)
        trackLayer.path = path.cgPath
        progressLayer.path = path.cgPath
        progressLayer.strokeEnd = progress
    }

    func setProgress(_ value: Double, animated: Bool) {
        progress = CGFloat(max(0, min(1, value)))
        valueLabel.text = "\(Int(progress * 100))%"
        if animated {
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = progressLayer.presentation()?.strokeEnd ?? 0
            animation.toValue = progress
            animation.duration = 0.45
            animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
            progressLayer.add(animation, forKey: "progress")
        }
        setNeedsLayout()
    }
}

final class ReflectionTagView: UIView {
    private let label = UILabel()

    init(text: String, tint: UIColor = .mirrorPrimary) {
        super.init(frame: .zero)
        backgroundColor = tint.withAlphaComponent(0.13)
        layer.cornerRadius = 9
        label.text = text.uppercased()
        label.font = UIFont.systemFont(ofSize: 9, weight: .bold)
        label.textColor = tint
        label.letterSpacing(0.8)
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 9),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -9),
            label.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6)
        ])
    }

    required init?(coder: NSCoder) { fatalError("ReflectionTagView does not support storyboard decoding") }
}

final class DualWorldDiagramView: UIView {
    private let leftWorld = UIView()
    private let rightWorld = UIView()
    private let mirrorLine = UIView()
    private let arrow = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        leftWorld.backgroundColor = .mirrorPrimary.withAlphaComponent(0.13)
        rightWorld.backgroundColor = .mirrorSecondary.withAlphaComponent(0.13)
        leftWorld.layer.cornerRadius = 14
        rightWorld.layer.cornerRadius = 14
        mirrorLine.backgroundColor = .mirrorGold.withAlphaComponent(0.7)
        arrow.text = "↔"
        arrow.font = UIFont.systemFont(ofSize: 24, weight: .light)
        arrow.textColor = .mirrorGold
        arrow.textAlignment = .center
        [leftWorld, rightWorld, mirrorLine, arrow].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
        NSLayoutConstraint.activate([
            leftWorld.leadingAnchor.constraint(equalTo: leadingAnchor),
            leftWorld.topAnchor.constraint(equalTo: topAnchor),
            leftWorld.bottomAnchor.constraint(equalTo: bottomAnchor),
            leftWorld.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.43),
            rightWorld.trailingAnchor.constraint(equalTo: trailingAnchor),
            rightWorld.topAnchor.constraint(equalTo: topAnchor),
            rightWorld.bottomAnchor.constraint(equalTo: bottomAnchor),
            rightWorld.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.43),
            mirrorLine.centerXAnchor.constraint(equalTo: centerXAnchor),
            mirrorLine.centerYAnchor.constraint(equalTo: centerYAnchor),
            mirrorLine.widthAnchor.constraint(equalToConstant: 2),
            mirrorLine.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.72),
            arrow.centerXAnchor.constraint(equalTo: centerXAnchor),
            arrow.centerYAnchor.constraint(equalTo: centerYAnchor),
            arrow.widthAnchor.constraint(equalToConstant: 46),
            arrow.heightAnchor.constraint(equalToConstant: 38)
        ])
        addTiles(to: leftWorld, color: .mirrorPrimary)
        addTiles(to: rightWorld, color: .mirrorSecondary)
    }

    required init?(coder: NSCoder) { fatalError("DualWorldDiagramView does not support storyboard decoding") }

    private func addTiles(to container: UIView, color: UIColor) {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .equalSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        for index in 0..<3 {
            let tile = UIView()
            tile.backgroundColor = color
            tile.alpha = 0.7 + CGFloat(index) * 0.1
            tile.layer.cornerRadius = 4
            tile.transform = CGAffineTransform(rotationAngle: index.isMultiple(of: 2) ? -0.08 : 0.08)
            tile.widthAnchor.constraint(equalToConstant: 18).isActive = true
            tile.heightAnchor.constraint(equalToConstant: 25).isActive = true
            stack.addArrangedSubview(tile)
        }
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -18),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
    }
}

final class ReflectionEmptyStateView: UIView {
    private let symbolView = UIImageView()
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()

    init(symbol: String, title: String, detail: String) {
        super.init(frame: .zero)
        symbolView.image = UIImage(systemName: symbol)
        symbolView.tintColor = .mirrorPrimary
        symbolView.contentMode = .scaleAspectFit
        symbolView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .mirrorText
        titleLabel.textAlignment = .center
        detailLabel.text = detail
        detailLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        detailLabel.textColor = .mirrorMutedText
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 0
        let stack = UIStackView(arrangedSubviews: [symbolView, titleLabel, detailLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
            symbolView.widthAnchor.constraint(equalToConstant: 42),
            symbolView.heightAnchor.constraint(equalToConstant: 42)
        ])
    }

    required init?(coder: NSCoder) { fatalError("ReflectionEmptyStateView does not support storyboard decoding") }
}

final class ReflectionSectionHeaderView: UIView {
    let titleLabel = UILabel()
    let actionButton = UIButton(type: .system)

    init(title: String, actionTitle: String? = nil) {
        super.init(frame: .zero)
        titleLabel.text = title.uppercased()
        titleLabel.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        titleLabel.textColor = .mirrorPrimary
        titleLabel.letterSpacing(1.1)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        if let actionTitle {
            actionButton.setTitle(actionTitle, for: .normal)
            actionButton.titleLabel?.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
            actionButton.setTitleColor(.mirrorMutedText, for: .normal)
            actionButton.translatesAutoresizingMaskIntoConstraints = false
            addSubview(actionButton)
            NSLayoutConstraint.activate([
                actionButton.trailingAnchor.constraint(equalTo: trailingAnchor),
                actionButton.centerYAnchor.constraint(equalTo: centerYAnchor)
            ])
        }
        heightAnchor.constraint(equalToConstant: 26).isActive = true
    }

    required init?(coder: NSCoder) { fatalError("ReflectionSectionHeaderView does not support storyboard decoding") }
}

final class ReflectionToggleRow: UIView {
    let toggle = UISwitch()
    let titleLabel = UILabel()
    let subtitleLabel = UILabel()

    init(title: String, subtitle: String, isOn: Bool, tint: UIColor = .mirrorPrimary) {
        super.init(frame: .zero)
        backgroundColor = .mirrorSurface
        layer.cornerRadius = 16
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .mirrorText
        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        subtitleLabel.textColor = .mirrorMutedText
        let labels = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        labels.axis = .vertical
        labels.spacing = 3
        labels.translatesAutoresizingMaskIntoConstraints = false
        toggle.isOn = isOn
        toggle.onTintColor = tint
        toggle.translatesAutoresizingMaskIntoConstraints = false
        addSubview(labels)
        addSubview(toggle)
        NSLayoutConstraint.activate([
            labels.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            labels.centerYAnchor.constraint(equalTo: centerYAnchor),
            labels.trailingAnchor.constraint(lessThanOrEqualTo: toggle.leadingAnchor, constant: -10),
            toggle.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            toggle.centerYAnchor.constraint(equalTo: centerYAnchor),
            heightAnchor.constraint(equalToConstant: 72)
        ])
    }

    required init?(coder: NSCoder) { fatalError("ReflectionToggleRow does not support storyboard decoding") }
}

private extension UILabel {
    func letterSpacing(_ value: CGFloat) {
        guard let text else { return }
        let attributed = NSMutableAttributedString(string: text)
        attributed.addAttribute(.kern, value: value, range: NSRange(location: 0, length: attributed.length))
        attributed.addAttribute(.foregroundColor, value: textColor as Any, range: NSRange(location: 0, length: attributed.length))
        attributed.addAttribute(.font, value: font as Any, range: NSRange(location: 0, length: attributed.length))
        attributedText = attributed
    }
}
