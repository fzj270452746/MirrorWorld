import UIKit

final class HowToPlayViewController: UIViewController {
    private let header = ScreenHeaderView(title: "How To Play", subtitle: "Learn to read both sides of a choice")
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        contentStack.axis = .vertical
        contentStack.spacing = 18
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 14),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -34),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildContent()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildContent() {
        let diagram = DualWorldDiagramView()
        diagram.translatesAutoresizingMaskIntoConstraints = false
        diagram.heightAnchor.constraint(equalToConstant: 100).isActive = true
        contentStack.addArrangedSubview(diagram)
        let opening = makeCard(title: "ONE INPUT, TWO OUTCOMES", body: "You control the teal world. The blue world is your reflection. Every legal move in the real world is translated by the active mirror law, then resolved against its own objects and targets.", accent: .mirrorPrimary)
        contentStack.addArrangedSubview(opening)
        addStep(number: "01", title: "Choose a tile", body: "Touch a Mahjong tile in the teal world. The mirror world never accepts direct input.")
        addStep(number: "02", title: "Swipe one cell", body: "Swipe up, down, left or right. Tiles may push, slide, teleport or trigger a mechanism depending on their material.")
        addStep(number: "03", title: "Read the pulse", body: "Watch the blue world resolve the same decision. Delayed, echo and broken rules can continue after your finger lifts.")
        addStep(number: "04", title: "Align both targets", body: "A level is complete only when every tile occupies a matching target in both worlds at the same time.")
        let rules = makeCard(title: "THE MIRROR LAWS", body: "Perfect keeps direction. Horizontal flips left and right. Vertical flips up and down. Rotating turns the direction clockwise. Delayed waits one beat. Echo repeats. Broken may drop a reflection. Ghost fades what it touches.", accent: .mirrorSecondary)
        contentStack.addArrangedSubview(rules)
        let materials = makeCard(title: "MATERIALS", body: "Heavy tiles cannot be pushed. Ice carries momentum. Sticky tiles resist occupied cells. Metal responds to magnetic fields. Glass is fragile. Shadow tiles can cross hazards. Mirror tiles open mirror gates. Explosive tiles disable nearby danger.", accent: .mirrorGold)
        contentStack.addArrangedSubview(materials)
        let controls = makeCard(title: "CONTROL ROOM", body: "Undo restores the last complete decision, including pending reflections. Reset returns the board to its initial state. Hint explains the safest strategic route without moving anything.", accent: UIColor(hex: 0xB9B5FF))
        contentStack.addArrangedSubview(controls)
        let rulesButton = MirrorButton(title: "Read Mirror Laws", symbol: "arrow.triangle.2.circlepath", style: .secondary)
        rulesButton.addTarget(self, action: #selector(showRules), for: .touchUpInside)
        contentStack.addArrangedSubview(rulesButton)
        let materialsButton = MirrorButton(title: "Browse Materials", symbol: "square.grid.3x3", style: .secondary)
        materialsButton.addTarget(self, action: #selector(showMaterials), for: .touchUpInside)
        contentStack.addArrangedSubview(materialsButton)
    }

    private func addStep(number: String, title: String, body: String) {
        let card = ReflectionCardView(accent: .mirrorMutedText)
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .top
        row.spacing = 14
        let numberLabel = UILabel()
        numberLabel.text = number
        numberLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .bold)
        numberLabel.textColor = .mirrorPrimary
        numberLabel.widthAnchor.constraint(equalToConstant: 28).isActive = true
        let labels = UIStackView()
        labels.axis = .vertical
        labels.spacing = 5
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = .mirrorText
        let bodyLabel = UILabel()
        bodyLabel.text = body
        bodyLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        bodyLabel.textColor = .mirrorMutedText
        bodyLabel.numberOfLines = 0
        labels.addArrangedSubview(titleLabel)
        labels.addArrangedSubview(bodyLabel)
        row.addArrangedSubview(numberLabel)
        row.addArrangedSubview(labels)
        card.contentStack.addArrangedSubview(row)
        contentStack.addArrangedSubview(card)
    }

    private func makeCard(title: String, body: String, accent: UIColor) -> ReflectionCardView {
        let card = ReflectionCardView(accent: accent)
        card.addTitle(title)
        card.addCaption(body)
        return card
    }

    @objc private func showRules() {
        navigationController?.pushViewController(RuleLibraryViewController(), animated: true)
    }

    @objc private func showMaterials() {
        navigationController?.pushViewController(MaterialLibraryViewController(), animated: true)
    }
}
