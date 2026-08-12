import CoreGraphics

struct GridCoordinate: Codable, Hashable, Sendable {
    let column: Int
    let row: Int

    init(column: Int, row: Int) {
        self.column = column
        self.row = row
    }

    func moved(_ direction: MoveDirection, distance: Int = 1) -> GridCoordinate {
        GridCoordinate(
            column: column + direction.columnDelta * distance,
            row: row + direction.rowDelta * distance
        )
    }

    func manhattanDistance(to other: GridCoordinate) -> Int {
        abs(column - other.column) + abs(row - other.row)
    }

    func mirroredHorizontally(boardWidth: Int) -> GridCoordinate {
        GridCoordinate(column: boardWidth - column - 1, row: row)
    }

    func mirroredVertically(boardHeight: Int) -> GridCoordinate {
        GridCoordinate(column: column, row: boardHeight - row - 1)
    }

    var debugDescription: String {
        "(\(column), \(row))"
    }
}

