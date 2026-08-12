import UIKit

final class GradientBackgroundView: UIView {
    private let gradientLayer = CAGradientLayer()
    private let glowLayer = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        glowLayer.frame = CGRect(x: -bounds.width * 0.25, y: -bounds.height * 0.12, width: bounds.width * 1.5, height: bounds.height * 0.7)
    }

    private func configure() {
        gradientLayer.colors = [UIColor(hex: 0x07111F).cgColor, UIColor(hex: 0x0C1C30).cgColor, UIColor(hex: 0x07111F).cgColor]
        gradientLayer.locations = [0, 0.52, 1]
        layer.addSublayer(gradientLayer)
        glowLayer.colors = [UIColor.mirrorPrimary.withAlphaComponent(0.13).cgColor, UIColor.clear.cgColor]
        glowLayer.startPoint = CGPoint(x: 0.35, y: 0.2)
        glowLayer.endPoint = CGPoint(x: 0.75, y: 0.8)
        layer.addSublayer(glowLayer)
    }
}

