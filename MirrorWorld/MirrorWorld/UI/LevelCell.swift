import UIKit

final class LevelCell: UICollectionViewCell {
    static let reuseIdentifier = "LevelCell"
    private let numberLabel = UILabel()
    private let nameLabel = UILabel()
    private let starsLabel = UILabel()
    private let lockImage = UIImageView(image: UIImage(systemName: "lock.fill"))
    private let accent = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .mirrorSurface
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 1
        accent.translatesAutoresizingMaskIntoConstraints = false
        accent.layer.cornerRadius = 2
        numberLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        numberLabel.textColor = .mirrorText
        nameLabel.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        nameLabel.textColor = .mirrorMutedText
        starsLabel.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        starsLabel.textColor = .mirrorGold
        lockImage.tintColor = .mirrorMutedText
        lockImage.translatesAutoresizingMaskIntoConstraints = false
        [numberLabel, nameLabel, starsLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        contentView.addSubview(accent)
        contentView.addSubview(lockImage)
        NSLayoutConstraint.activate([
            accent.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            accent.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            accent.widthAnchor.constraint(equalToConstant: 4),
            accent.heightAnchor.constraint(equalToConstant: 22),
            numberLabel.leadingAnchor.constraint(equalTo: accent.trailingAnchor, constant: 8),
            numberLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            nameLabel.bottomAnchor.constraint(equalTo: starsLabel.topAnchor, constant: -5),
            starsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            starsLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            lockImage.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            lockImage.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            lockImage.widthAnchor.constraint(equalToConstant: 16),
            lockImage.heightAnchor.constraint(equalToConstant: 16)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("LevelCell does not support storyboard decoding")
    }

    func configure(level: LevelDefinition, result: LevelResult?, unlocked: Bool, accentColor: UIColor) {
        numberLabel.text = String(format: "%02d", level.id)
        nameLabel.text = level.mirrorRule.shortName
        starsLabel.text = unlocked ? stars(result?.stars ?? 0) : ""
        lockImage.isHidden = unlocked
        accent.backgroundColor = accentColor
        contentView.alpha = unlocked ? 1 : 0.48
        contentView.layer.borderColor = accentColor.withAlphaComponent(unlocked ? 0.45 : 0.12).cgColor
    }

    private func stars(_ count: Int) -> String {
        String(repeating: "★", count: count) + String(repeating: "☆", count: max(0, 3 - count))
    }
}

