import UIKit

final class MirrorButton: UIButton {
    enum Style {
        case primary
        case secondary
        case quiet
        case destructive
    }

    enum ContentLayout {
        case horizontal
        case vertical
    }

    init(
        title: String,
        symbol: String? = nil,
        style: Style = .secondary,
        contentLayout: ContentLayout = .horizontal
    ) {
        super.init(frame: .zero)
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.image = symbol.flatMap { UIImage(systemName: $0) }
        configuration.imagePlacement = contentLayout == .vertical ? .top : .leading
        configuration.imagePadding = contentLayout == .vertical ? 7 : 8
        configuration.contentInsets = contentLayout == .vertical
            ? NSDirectionalEdgeInsets(top: 11, leading: 8, bottom: 10, trailing: 8)
            : NSDirectionalEdgeInsets(top: 14, leading: 18, bottom: 14, trailing: 18)
        configuration.cornerStyle = .medium
        configuration.baseForegroundColor = style.foregroundColor
        configuration.baseBackgroundColor = style.backgroundColor
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updated = attributes
            updated.font = UIFont(name: "AvenirNext-DemiBold", size: 15)
            return updated
        }
        self.configuration = configuration
        titleLabel?.numberOfLines = 1
        titleLabel?.textAlignment = .center
        titleLabel?.adjustsFontSizeToFitWidth = contentLayout == .vertical
        titleLabel?.minimumScaleFactor = 0.75
        addTarget(self, action: #selector(handleTouchDown), for: .touchDown)
        addTarget(self, action: #selector(handleTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        heightAnchor.constraint(greaterThanOrEqualToConstant: contentLayout == .vertical ? 68 : 48).isActive = true
    }

    required init?(coder: NSCoder) {
        fatalError("MirrorButton does not support storyboard decoding")
    }

    @objc private func handleTouchDown() {
        UIView.animate(withDuration: 0.1) { self.transform = CGAffineTransform(scaleX: 0.97, y: 0.97) }
    }

    @objc private func handleTouchUp() {
        UIView.animate(withDuration: 0.16) { self.transform = .identity }
    }
}

private extension MirrorButton.Style {
    var backgroundColor: UIColor {
        switch self {
        case .primary: return .mirrorPrimary
        case .secondary: return .mirrorSurfaceBright
        case .quiet: return .clear
        case .destructive: return .mirrorDanger.withAlphaComponent(0.18)
        }
    }

    var foregroundColor: UIColor {
        switch self {
        case .primary: return .mirrorBackground
        case .secondary, .quiet: return .mirrorText
        case .destructive: return .mirrorDanger
        }
    }
}
