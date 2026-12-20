/// Lays out rectangles in rows on a sheet of fixed width.
public struct ShelfPacker: Sendable {
    public let width: Int
    private var x = 0
    private var y = 0
    private var rowHeight = 0

    public init(width: Int) {
        self.width = width
    }

    /// The sheet height needed for everything placed so far.
    public var height: Int { y + rowHeight }

    /// Places a rectangle, starting a new row when it does not fit, and returns its corner.
    public mutating func place(width itemWidth: Int, height itemHeight: Int) -> (x: Int, y: Int) {
        if x > 0, x + itemWidth > width {
            y += rowHeight
            x = 0
            rowHeight = 0
        }
        let corner = (x, y)
        x += itemWidth
        rowHeight = max(rowHeight, itemHeight)
        return corner
    }
}
