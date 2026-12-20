/// The cell arrangement of a tile map, in the order the SDK numbers tile set types.
public enum TileLayoutKind: Int, Sendable {
    /// Square cells in rows and columns.
    case grid = 0
    /// Diamond cells; neighbours are found as on a grid.
    case isometric = 1
    /// Flat-topped hexagons in columns, odd columns half a cell higher.
    case hexagonalFlat = 2
    /// Pointy-topped hexagons in rows, odd rows half a cell to the right.
    case hexagonalPointy = 3
}

/// Finds which cells touch a cell, and the adjacency flags they set, for each layout.
public enum TileNeighborhood {
    /// The neighbouring cells of a cell with the flag each one sets in an adjacency pattern.
    /// Flag bits follow the SDK's numbering for the layout; rows grow upward.
    public static func neighbours(layout: TileLayoutKind, column: Int, row: Int) -> [(flag: TileAdjacency, column: Int, row: Int)] {
        switch layout {
        case .grid, .isometric:
            return TileAdjacency.gridOffsets.map { ($0.0, column + $0.column, row + $0.row) }
        case .hexagonalFlat:
            let odd = column & 1 == 1
            // Odd columns sit half a cell higher, so the side neighbours shift by one row.
            let right = odd ? (upper: row + 1, lower: row) : (upper: row, lower: row - 1)
            return [
                (TileAdjacency(rawValue: 1 << 0), column, row + 1),
                (TileAdjacency(rawValue: 1 << 1), column + 1, right.upper),
                (TileAdjacency(rawValue: 1 << 2), column + 1, right.lower),
                (TileAdjacency(rawValue: 1 << 3), column, row - 1),
                (TileAdjacency(rawValue: 1 << 4), column - 1, right.lower),
                (TileAdjacency(rawValue: 1 << 5), column - 1, right.upper),
            ]
        case .hexagonalPointy:
            let odd = row & 1 == 1
            // Odd rows sit half a cell to the right, so the neighbours above and below shift by one column.
            let up = odd ? (left: column, right: column + 1) : (left: column - 1, right: column)
            return [
                (TileAdjacency(rawValue: 1 << 0), up.left, row + 1),
                (TileAdjacency(rawValue: 1 << 1), up.right, row + 1),
                (TileAdjacency(rawValue: 1 << 2), column + 1, row),
                (TileAdjacency(rawValue: 1 << 3), up.right, row - 1),
                (TileAdjacency(rawValue: 1 << 4), up.left, row - 1),
                (TileAdjacency(rawValue: 1 << 5), column - 1, row),
            ]
        }
    }

    /// The pattern of neighbours of a cell that `isFilled` reports as filled.
    public static func adjacency(layout: TileLayoutKind, column: Int, row: Int, isFilled: (_ column: Int, _ row: Int) -> Bool) -> TileAdjacency {
        var pattern: TileAdjacency = []
        for (flag, c, r) in neighbours(layout: layout, column: column, row: row) where isFilled(c, r) {
            pattern.insert(flag)
        }
        return pattern
    }
}

/// Chooses among the definitions of a rule by their placement weights.
public enum TilePlacement {
    /// The index picked when `roll` is drawn uniformly from `0..<sum(weights)`.
    /// With no weight at all the first index is picked.
    public static func index(weights: [UInt], roll: UInt) -> Int {
        var remaining = roll
        for (index, weight) in weights.enumerated() {
            if remaining < weight { return index }
            remaining -= weight
        }
        return 0
    }

    /// Picks an index at random, each in proportion to its weight.
    public static func pick<G: RandomNumberGenerator>(weights: [UInt], using generator: inout G) -> Int {
        let total = weights.reduce(0, &+)
        guard weights.count > 1, total > 0 else { return 0 }
        return index(weights: weights, roll: UInt.random(in: 0..<total, using: &generator))
    }
}
