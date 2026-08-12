import UIKit

final class LevelSelectViewController: UIViewController {
    private let container: AppContainer
    private weak var coordinator: AppCoordinator?
    private let collectionView: UICollectionView
    private let header: ScreenHeaderView
    private lazy var catalog = ContentCatalog(repository: container.levels)

    init(container: AppContainer, coordinator: AppCoordinator) {
        self.container = container
        self.coordinator = coordinator
        header = ScreenHeaderView(title: "Levels", subtitle: "Choose a reflection to enter")
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 10, left: 24, bottom: 26, right: 24)
        layout.headerReferenceSize = CGSize(width: 0, height: 68)
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("LevelSelectViewController does not support storyboard decoding")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.register(LevelCell.self, forCellWithReuseIdentifier: LevelCell.reuseIdentifier)
        collectionView.register(LevelSectionHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: LevelSectionHeader.reuseIdentifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        header.translatesAutoresizingMaskIntoConstraints = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: header.bottomAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }
}

extension LevelSelectViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int { container.levels.chapters.count }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        container.levels.chapters[safe: section]?.levels.count ?? 0
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: LevelCell.reuseIdentifier, for: indexPath) as! LevelCell
        guard let chapter = container.levels.chapters[safe: indexPath.section], let level = chapter.levels[safe: indexPath.item] else { return cell }
        let hex = UInt32(chapter.blueprint.colorHex, radix: 16) ?? 0x55D8C7
        cell.configure(level: level, result: container.save.progress.results[level.id], unlocked: level.id <= container.save.progress.unlockedLevel, accentColor: UIColor(hex: hex))
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: LevelSectionHeader.reuseIdentifier, for: indexPath) as! LevelSectionHeader
        if let chapter = container.levels.chapters[safe: indexPath.section] {
            header.configure(title: "CHAPTER \(chapter.id)  ·  \(chapter.title)", subtitle: chapter.subtitle)
        }
        return header
    }
}

extension LevelSelectViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = collectionView.bounds.width
        return CGSize(width: (width - 48 - 20) / 3, height: 92)
    }
}

extension LevelSelectViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = catalog.chapterItems(progress: container.save.progress, chapterID: indexPath.section + 1).first(where: { $0.level.id == container.levels.chapters[safe: indexPath.section]?.levels[safe: indexPath.item]?.id }) else { return }
        guard item.isUnlocked else {
            showMessage(title: "Reflection Locked", message: "Complete the previous reflection to open this chamber.")
            return
        }
        guard let coordinator else { return }
        navigationController?.pushViewController(LevelDetailViewController(item: item, container: container, coordinator: coordinator), animated: true)
    }

    private func showMessage(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Understood", style: .default))
        present(alert, animated: true)
    }
}

final class LevelSectionHeader: UICollectionReusableView {
    static let reuseIdentifier = "LevelSectionHeader"
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        titleLabel.textColor = .mirrorText
        subtitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        subtitleLabel.textColor = .mirrorMutedText
        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 5
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor), stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])
    }

    required init?(coder: NSCoder) { fatalError("LevelSectionHeader does not support storyboard decoding") }

    func configure(title: String, subtitle: String) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
    }
}
