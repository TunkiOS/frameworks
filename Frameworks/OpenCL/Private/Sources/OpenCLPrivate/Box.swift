/// Where a box starts in memory, and how far apart its rows and slices are. All in bytes, but the origin's last two,
/// which count rows and slices.
public struct Layout: Sendable {
    let origin: (Int, Int, Int)
    let rowPitch: Int, slicePitch: Int

    public init(origin: (Int, Int, Int), rowPitch: Int, slicePitch: Int) {
        (self.origin, self.rowPitch, self.slicePitch) = (origin, rowPitch, slicePitch)
    }
}

/// The size of a box of memory: bytes in a row, rows in a slice, slices.
public struct Box: Equatable, Sendable {
    public let width: Int, height: Int, depth: Int

    public init(width: Int, height: Int, depth: Int) { (self.width, self.height, self.depth) = (width, height, depth) }

    /// Gives the places of each row in two layouts. A pitch of zero means that rows, or slices, follow at once.
    public func forEachRow(from: Layout, to: Layout, _ body: (_ from: Int, _ to: Int) -> Void) {
        guard width > 0, height > 0, depth > 0 else { return }
        func place(_ layout: Layout, _ row: Int, _ slice: Int) -> Int {
            let rowPitch = layout.rowPitch == 0 ? width : layout.rowPitch
            let slicePitch = layout.slicePitch == 0 ? height * rowPitch : layout.slicePitch
            return (layout.origin.2 + slice) * slicePitch + (layout.origin.1 + row) * rowPitch + layout.origin.0
        }
        for slice in 0..<depth {
            for row in 0..<height { body(place(from, row, slice), place(to, row, slice)) }
        }
    }
}
