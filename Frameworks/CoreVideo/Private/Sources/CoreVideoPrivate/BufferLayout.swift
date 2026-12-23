/// Why there is no memory for a picture.
public enum LayoutError: Error, Equatable {
    /// The width or the height isn't one.
    case badSize
    /// It can't be laid out as asked, or it would be too large.
    case impossible
}

/// Rows and columns around a picture that its memory has room for.
public struct Edges: Hashable, Sendable {
    public var left: Int, right: Int, top: Int, bottom: Int
    public init(left: Int = 0, right: Int = 0, top: Int = 0, bottom: Int = 0) {
        (self.left, self.right, self.top, self.bottom) = (left, right, top, bottom)
    }
}

/// Where the pixels of a picture are in its memory.
///
/// The memory of a picture with planes starts with their offsets and the lengths of their rows, and the planes follow it.
public struct BufferLayout: Equatable, Sendable {
    public struct Plane: Equatable, Sendable {
        public var width: Int, height: Int
        public var bytesPerRow: Int
        /// Where the first pixel is, after the edges.
        public var offset: Int
        public var bytesPerBlock: Int, blockWidth: Int
        /// The blocks of a row, and the rows of blocks, without the edges.
        public var blocks: Int, rows: Int
        /// The edges in blocks and rows of blocks.
        public var edges: Edges
    }

    public private(set) var planes: [Plane] = []
    public var isPlanar: Bool
    /// Those of the picture. A picture with planes has no rows of its own: the number is one whose product with the height is the size.
    public private(set) var bytesPerRow = 0
    /// The size that is told of.
    public private(set) var dataSize = 0
    /// The size that is needed.
    public private(set) var allocationSize = 0
    /// Where the memory starts that is told of: the first pixel, or the start of it all if there are planes.
    public var baseOffset: Int { isPlanar ? 0 : planes[0].offset }

    // QUIRK: the lengths and offsets are the ones the system chooses, as programs keep them in files and compare them. Observed on
    // macOS 27.0 with CVPixelBufferCreate for many sizes, formats and attributes; testLayouts pins them.
    //
    // - Rows have room for a multiple of 16 pixels, and are multiples of 64 bytes, of a pixel and of the alignment that is asked for.
    // - Planes start at multiples of 512 bytes, and have room for a multiple of 8 rows of the picture.
    // - The first pixel after an edge is at a multiple of 64 bytes.
    // - There are 64 bytes more than are told of, and pictures without planes have room for a multiple of 8 rows too.
    static let rowUnit = 64, pixelUnit = 16, planeUnit = 512, planeRowUnit = 8
    /// The largest size, alignment or edge, so that no sum of them overflows.
    static let limit = 1 << 34

    public init(_ format: PixelFormat, width: Int, height: Int, edges: Edges = Edges(), rowAlignment: Int = 1, planeAlignment: Int = 1)
        throws(LayoutError) {
        guard width > 0, height > 0 else { throw .badSize }
        for number in [width, height, edges.left, edges.right, edges.top, edges.bottom] where !(0...Self.limit).contains(number) {
            throw .impossible
        }
        for number in [rowAlignment, planeAlignment] where !(0...1 << 24).contains(number) { throw .impossible }
        guard !format.planes.isEmpty, format.planes.allSatisfy(\.isSound) else { throw .impossible }
        // The elements of a sensor are in pairs of rows.
        guard !format.contents.contains(.sensels) || height % 2 == 0 else { throw .impossible }

        let (rowAlignment, planeAlignment) = (max(rowAlignment, 1), max(planeAlignment, 1))
        isPlanar = format.isPlanar
        var rowUnit = leastCommonMultiple(Self.rowUnit, rowAlignment)
        for plane in format.planes { rowUnit = leastCommonMultiple(rowUnit, plane.stepLength) }
        guard rowUnit <= Self.limit else { throw .impossible }

        let fullWidth = edges.left + width + edges.right, fullHeight = edges.top + height + edges.bottom
        let roomyWidth = fullWidth.rounded(up: Self.pixelUnit)
        if !isPlanar {
            let plane = format.planes[0]
            var grid = try Self.grid(plane, width: width, height: height, edges: edges, fullWidth: roomyWidth, rowUnit: rowUnit)
            let left = grid.edges.left * plane.bytes, lead = grid.edges.top * grid.bytesPerRow + left
            grid.offset = lead.rounded(up: Self.rowUnit)
            planes = [grid]
            bytesPerRow = grid.bytesPerRow
            let size = try Self.product(bytesPerRow, grid.rows)
            // QUIRK: the bytes of the left edge are taken off. Observed on macOS 27.0; testLayouts pins it.
            dataSize = size - left
            let rows = fullHeight.divided(by: plane.blockHeight).rounded(up: Self.planeRowUnit)
            allocationSize = (try Self.product(bytesPerRow, rows) + grid.offset - lead).rounded(up: Self.rowUnit) + Self.rowUnit
            return
        }

        let planeUnit = leastCommonMultiple(leastCommonMultiple(Self.planeUnit, rowAlignment), planeAlignment)
        guard planeUnit <= Self.limit else { throw .impossible }
        let roomyHeight = fullHeight.rounded(up: Self.planeRowUnit)
        var end = format.planes.count * 8
        for plane in format.planes {
            let inside = Edges(left: edges.left / plane.across, right: edges.right / plane.across,
                               top: edges.top / plane.down, bottom: edges.bottom / plane.down)
            var grid = try Self.grid(plane, width: width.divided(by: plane.across), height: height.divided(by: plane.down), edges: inside,
                                     fullWidth: roomyWidth.divided(by: plane.across), rowUnit: rowUnit)
            let lead = grid.edges.top * grid.bytesPerRow + grid.edges.left * plane.bytes
            grid.offset = (end.rounded(up: planeUnit) + lead).rounded(up: Self.rowUnit)
            let rows = roomyHeight.divided(by: plane.down).divided(by: plane.blockHeight)
            end = grid.offset - lead + (try Self.product(grid.bytesPerRow, rows))
            guard end <= Int.max / 4 else { throw .impossible }
            planes.append(grid)
        }
        bytesPerRow = end.rounded(up: Self.rowUnit).divided(by: height).rounded(up: 4)
        dataSize = try Self.product(bytesPerRow, height)
        allocationSize = dataSize + Self.rowUnit
    }

    private static func grid(_ plane: PlaneFormat, width: Int, height: Int, edges: Edges, fullWidth: Int, rowUnit: Int)
        throws(LayoutError) -> Plane {
        // The edges and the picture each start with a block of their own.
        let parts = [edges.left, width, edges.right].reduce(0) { $0 + $1.divided(by: plane.blockWidth) }
        let blocks = max(fullWidth.divided(by: plane.blockWidth), parts).rounded(up: plane.blocksInStep)
        let length = try product(blocks, plane.bits).divided(by: 8)
        guard length <= Int.max / 8 else { throw .impossible }
        let around = Edges(left: edges.left.divided(by: plane.blockWidth), right: edges.right / plane.blockWidth,
                           top: edges.top.divided(by: plane.blockHeight), bottom: edges.bottom / plane.blockHeight)
        return Plane(width: width, height: height, bytesPerRow: length.rounded(up: rowUnit), offset: 0, bytesPerBlock: plane.bytes,
                     blockWidth: plane.blockWidth, blocks: width.divided(by: plane.blockWidth),
                     rows: height.divided(by: plane.blockHeight), edges: around)
    }

    private static func product(_ a: Int, _ b: Int) throws(LayoutError) -> Int {
        let (result, overflow) = a.multipliedReportingOverflow(by: b)
        guard !overflow, result <= Int.max / 4 else { throw .impossible }
        return result
    }

    /// What the memory of a picture with planes starts with: the offset and the length of a row of each, in big-endian numbers.
    public var header: [UInt8] {
        guard isPlanar else { return [] }
        return planes.flatMap { plane in
            [plane.offset, plane.bytesPerRow].flatMap { number in
                [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: number >> $0) }
            }
        }
    }
}

extension PlaneFormat {
    /// Whether the numbers can be those of a plane.
    var isSound: Bool {
        [bits, blockWidth, blockHeight, blocksInStep, across, down].allSatisfy { (1...1 << 16).contains($0) }
    }

    /// The bytes of the shortest row that ends with a whole step.
    var stepLength: Int { leastCommonMultiple(blocksInStep * bits, 8) / 8 }
}

extension Int {
    /// The next multiple of a number.
    func rounded(up unit: Int) -> Int { divided(by: unit) * unit }
    /// The quotient, rounded up.
    func divided(by divisor: Int) -> Int { self / divisor + (self % divisor == 0 ? 0 : 1) }
}

/// The least common multiple. Zero is the same as no wish at all.
func leastCommonMultiple(_ a: Int, _ b: Int) -> Int {
    if a == 0 || b == 0 { return max(a, b) }
    var (x, y) = (a, b)
    while y != 0 { (x, y) = (y, x % y) }
    return a / x * b
}
