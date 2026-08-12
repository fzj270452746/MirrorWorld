import Foundation

struct BoardSnapshotFormatter {
    func text(world: WorldState, level: LevelDefinition) -> String {
        var rows: [String] = []
        for row in stride(from: level.height - 1, through: 0, by: -1) {
            var cells: [String] = []
            for column in 0..<level.width {
                let coordinate = GridCoordinate(column: column, row: row)
                if let tile = world.tile(at: coordinate) {
                    cells.append(tile.kind.glyph)
                } else if let object = world.activeObjects(at: coordinate).first {
                    cells.append(object.definition.kind.glyph)
                } else if level.targets.contains(where: { (world.side == .left ? $0.left : $0.right) == coordinate }) {
                    cells.append("○")
                } else {
                    cells.append("·")
                }
            }
            rows.append(cells.joined(separator: " "))
        }
        return rows.joined(separator: "\n")
    }

    func pairedText(left: WorldState, right: WorldState, level: LevelDefinition) -> String {
        let leftLines = text(world: left, level: level).split(separator: "\n").map(String.init)
        let rightLines = text(world: right, level: level).split(separator: "\n").map(String.init)
        let count = max(leftLines.count, rightLines.count)
        return (0..<count).map { index in
            let lhs = index < leftLines.count ? leftLines[index] : ""
            let rhs = index < rightLines.count ? rightLines[index] : ""
            return "\(lhs.padding(toLength: level.width * 2 + 1, withPad: " ", startingAt: 0))  │  \(rhs)"
        }.joined(separator: "\n")
    }
}
