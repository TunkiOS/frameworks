/// The vertices of an `SKWarpGeometryGrid`: a grid of columns and rows of cells whose corners
/// are numbered row by row from the bottom left.
public struct WarpGridLayout: Equatable, Sendable {
    /// The number of cells across, at least 1.
    public let columns: Int
    /// The number of cells down, at least 1.
    public let rows: Int

    /// A layout of the given size; fewer than one column or row counts as one.
    public init(columns: Int, rows: Int) {
        self.columns = max(columns, 1)
        self.rows = max(rows, 1)
    }

    /// The number of vertices: one more than the columns times one more than the rows.
    public var vertexCount: Int { (columns + 1) * (rows + 1) }

    /// The vertices spread evenly over the unit square, as a grid has without positions.
    public var regularPositions: [SIMD2<Float>] {
        (0..<vertexCount).map {
            SIMD2<Float>(Float($0 % (columns + 1)) / Float(columns), Float($0 / (columns + 1)) / Float(rows))
        }
    }

    /// Whether a list of positions can be given to the grid: empty, for the regular positions,
    /// or one for each vertex.
    public func accepts(_ positions: [SIMD2<Float>]) -> Bool {
        positions.isEmpty || positions.count == vertexCount
    }
}
