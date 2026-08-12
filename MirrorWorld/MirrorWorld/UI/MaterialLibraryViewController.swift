import UIKit

final class MaterialLibraryViewController: UIViewController {
    private let header = ScreenHeaderView(title: "Material Library", subtitle: "Know what each tile is asking of you")
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .mirrorBackground
        header.backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            header.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])
        buildTiles()
        buildObjects()
    }

    @objc private func goBack() { navigationController?.popViewController(animated: true) }

    private func buildTiles() {
        let header = ReflectionSectionHeaderView(title: "Mahjong Materials")
        stack.addArrangedSubview(header)
        for kind in TileKind.allCases {
            let card = ReflectionCardView(accent: tileColor(for: kind))
            card.addTitle(kind.displayName)
            card.addHeadline(kind.glyph, color: tileColor(for: kind), size: 26)
            card.addCaption(materialDescription(kind))
            let traits = [
                kind.canBePushed ? "Pushable" : "Anchored",
                kind.hasMomentum ? "Momentum" : "Controlled",
                kind.isFragile ? "Fragile" : "Stable"
            ].joined(separator: "  ·  ")
            card.addCaption(traits, color: .mirrorMutedText)
            stack.addArrangedSubview(card)
        }
    }

    private func buildObjects() {
        let header = ReflectionSectionHeaderView(title: "Board Mechanisms")
        stack.addArrangedSubview(header)
        for kind in BoardObjectKind.allCases {
            let card = ReflectionCardView(accent: objectColor(for: kind))
            card.addTitle(kind.rawValue.replacingOccurrences(of: "([a-z])([A-Z])", with: "$1 $2", options: .regularExpression).capitalized)
            card.addHeadline(kind.glyph, color: objectColor(for: kind), size: 24)
            card.addCaption(objectDescription(kind))
            stack.addArrangedSubview(card)
        }
    }

    private func materialDescription(_ kind: TileKind) -> String {
        switch kind {
        case .simple: return "A dependable tile with no special rule. It is the clearest way to read a new mirror law."
        case .heavy: return "Heavy tiles move deliberately and cannot be pushed by another tile."
        case .ice: return "Ice carries its last direction across an ice floor until a rule interrupts the momentum."
        case .sticky: return "Sticky tiles prefer an empty route and will not push into an occupied cell."
        case .metal: return "Metal tiles answer magnetic fields and can be redirected by their linked pole."
        case .glass: return "Glass is elegant but fragile. Active lasers break it and end the attempt."
        case .shadow: return "Shadow tiles are ghosts of matter: they remain visible but pass through most hazards."
        case .mirror: return "Mirror tiles can open mirror gates and gain energy from reflective surfaces."
        case .teleport: return "Teleport tiles carry the board's portal language when they enter a linked gate."
        case .explosive: return "Explosive tiles can sacrifice themselves to disable nearby lasers and moving walls."
        }
    }

    private func objectDescription(_ kind: BoardObjectKind) -> String {
        switch kind {
        case .wall: return "A permanent blocker. Plan around it instead of trying to push through."
        case .mirrorGate: return "Only mirror and shadow tiles can cross this reflective threshold."
        case .portal: return "A linked entrance that relocates a tile when the destination is clear."
        case .switchButton: return "A manual trigger that toggles every mechanism sharing its channel."
        case .pressurePlate: return "A sustained trigger. Leaving the plate releases its linked channel."
        case .laser: return "A live hazard. Glass breaks on contact; shadow and explosive tiles change the outcome."
        case .movingWall: return "A timed blocker that advances along its route and can create a new deadlock."
        case .gravityZone: return "Redirects light materials along its configured direction."
        case .oneWayDoor: return "Allows travel only in its arrow direction unless the tile is a shadow."
        case .rotatingPlatform: return "Turns a tile's momentum clockwise or counterclockwise on each activation."
        case .spring: return "Adds one automatic hop in the configured direction."
        case .magneticField: return "Pulls metal toward its pole and marks the tile as charged."
        case .fog: return "Hides ordinary tiles while they occupy the cell; shadow remains legible."
        case .clock: return "Pulses its channel on a timed rhythm and keeps delayed boards moving."
        case .iceFloor: return "Lets ice tiles continue along their last direction."
        case .conveyor: return "Carries a tile one cell along the belt after a successful move."
        }
    }

    private func tileColor(for kind: TileKind) -> UIColor {
        switch kind {
        case .simple: return UIColor(hex: 0xC94B5B)
        case .heavy: return UIColor(hex: 0x66758D)
        case .ice: return UIColor(hex: 0x438DCE)
        case .sticky: return UIColor(hex: 0x3C9269)
        case .metal: return UIColor(hex: 0xA09AAE)
        case .glass: return UIColor(hex: 0x48B9C7)
        case .shadow: return UIColor(hex: 0x8A78CA)
        case .mirror: return UIColor(hex: 0xD68B47)
        case .teleport: return UIColor(hex: 0x4E8AD9)
        case .explosive: return UIColor(hex: 0xD94F44)
        }
    }

    private func objectColor(for kind: BoardObjectKind) -> UIColor {
        if kind.blocksMovement { return .mirrorDanger }
        if kind == .portal || kind == .mirrorGate { return .mirrorSecondary }
        if kind == .switchButton || kind == .pressurePlate { return .mirrorPrimary }
        return .mirrorGold
    }
}
