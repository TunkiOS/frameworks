/// Which neighbouring cells of a tile are filled, in the bit order the SDK
/// declares for grid tile sets.
public struct TileAdjacency: OptionSet, Hashable, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }

    public static let up = TileAdjacency(rawValue: 1 << 0)
    public static let upperRight = TileAdjacency(rawValue: 1 << 1)
    public static let right = TileAdjacency(rawValue: 1 << 2)
    public static let lowerRight = TileAdjacency(rawValue: 1 << 3)
    public static let down = TileAdjacency(rawValue: 1 << 4)
    public static let lowerLeft = TileAdjacency(rawValue: 1 << 5)
    public static let left = TileAdjacency(rawValue: 1 << 6)
    public static let upperLeft = TileAdjacency(rawValue: 1 << 7)

    /// All eight neighbours.
    public static let all: TileAdjacency = [.up, .upperRight, .right, .lowerRight, .down, .lowerLeft, .left, .upperLeft]

    /// The neighbours of a cell on a grid, as offsets of column and row (rows grow upward).
    public static let gridOffsets: [(TileAdjacency, column: Int, row: Int)] = [
        (.up, 0, 1), (.upperRight, 1, 1), (.right, 1, 0), (.lowerRight, 1, -1),
        (.down, 0, -1), (.lowerLeft, -1, -1), (.left, -1, 0), (.upperLeft, -1, 1),
    ]
}

/// A rule of a tile group: the neighbours that must be filled with the group's
/// tiles, every other neighbour being empty, and the definitions it places.
public struct TileRule<Definition> {
    /// The pattern of filled neighbours the rule requires.
    public var adjacency: TileAdjacency
    /// The definitions the rule can place.
    public var definitions: [Definition]

    /// Creates a rule from a pattern and its definitions.
    public init(adjacency: TileAdjacency, definitions: [Definition]) {
        self.adjacency = adjacency
        self.definitions = definitions
    }
}

/// Picks the rule of a group for a cell from which of its neighbours the group fills.
public enum TileRuleResolver {
    /// The pattern of neighbours of a cell that `isFilled` reports as filled.
    public static func adjacency(column: Int, row: Int, isFilled: (_ column: Int, _ row: Int) -> Bool) -> TileAdjacency {
        var pattern: TileAdjacency = []
        for (flag, dx, dy) in TileAdjacency.gridOffsets where isFilled(column + dx, row + dy) {
            pattern.insert(flag)
        }
        return pattern
    }

    /// The first rule whose required pattern is exactly the filled neighbours, if any.
    public static func rule<Definition>(in rules: [TileRule<Definition>], matching pattern: TileAdjacency) -> TileRule<Definition>? {
        rules.first { $0.adjacency == pattern }
    }
}
