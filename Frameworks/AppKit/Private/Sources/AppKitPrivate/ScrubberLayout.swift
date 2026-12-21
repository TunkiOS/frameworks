import Foundation

/// Where a scrubber's layouts put its items, worked out from sizes alone.
public enum ScrubberGeometry {
    /// A rectangle as plain numbers, so that the work needs no graphics
    /// types.
    public struct Frame: Equatable {
        /// The left edge.
        public var x: Double
        /// The bottom edge.
        public var y: Double
        /// The width.
        public var width: Double
        /// The height.
        public var height: Double

        /// A frame with the values given.
        public init(x: Double, y: Double, width: Double, height: Double) {
            self.x = x
            self.y = y
            self.width = width
            self.height = height
        }

        /// The right edge.
        public var maxX: Double { x + width }
    }

    /// The frames of a row of items with these sizes, each after the one
    /// before with the spacing between, centred in a content of the height
    /// given.
    public static func flowFrames(sizes: [(width: Double, height: Double)], spacing: Double,
                                  contentHeight: Double) -> [Frame] {
        var frames: [Frame] = []
        var x = 0.0
        for size in sizes {
            frames.append(Frame(x: x, y: (contentHeight - size.height) / 2, width: size.width, height: size.height))
            x += size.width + spacing
        }
        return frames
    }

    /// The width of a row of frames: from the first's left edge to the
    /// last's right edge.
    public static func contentWidth(of frames: [Frame]) -> Double {
        frames.last?.maxX ?? 0
    }

    /// The frame of an item that is not in the row: one of the standard
    /// size, continuing the row before its start or after its end.
    /// QUIRK: on macOS 27.0.1 the system's flow layout answered attributes
    /// for any index, before the first item or past the last, placed this
    /// way; pinned by ScrubberGeometryTests.
    public static func flowFrame(beyond index: Int, frames: [Frame], standard: (width: Double, height: Double),
                                 spacing: Double, contentHeight: Double) -> Frame {
        let stride = standard.width + spacing
        let y = (contentHeight - standard.height) / 2
        if index < 0 {
            return Frame(x: Double(index) * stride, y: y, width: standard.width, height: standard.height)
        }
        let end = frames.isEmpty ? 0 : contentWidth(of: frames) + spacing
        return Frame(x: end + Double(index - frames.count) * stride, y: y, width: standard.width, height: standard.height)
    }

    /// The indexes of the frames that fall in the span from `minX` to
    /// `maxX`, with the first frame past its end.
    /// QUIRK: on macOS 27.0.1 the system's flow layout also gave the item
    /// that starts at or past the end of the span; pinned by
    /// ScrubberGeometryTests.
    public static func indexes(in frames: [Frame], fromX minX: Double, toX maxX: Double) -> [Int] {
        var found: [Int] = []
        for (index, frame) in frames.enumerated() where frame.maxX > minX {
            found.append(index)
            if frame.x >= maxX { break }
        }
        return found
    }

    /// The frames of items that share a width equally, so many to a width.
    public static func proportionalFrames(count: Int, visibleItems: Int, width: Double, height: Double) -> [Frame] {
        guard count > 0, visibleItems > 0 else { return [] }
        let itemWidth = width / Double(visibleItems)
        return (0..<count).map { Frame(x: Double($0) * itemWidth, y: 0, width: itemWidth, height: height) }
    }
}

/// How an index into a scrubber's items moves when items are inserted,
/// removed or moved, so that it stays on the same item.
public enum ScrubberIndexes {
    /// The index after items are inserted at the indexes, in ascending
    /// order; -1 stays -1.
    public static func afterInserting(_ inserted: [Int], into index: Int) -> Int {
        guard index >= 0 else { return index }
        var result = index
        for position in inserted.sorted() where position <= result { result += 1 }
        return result
    }

    /// The index after the items at the indexes are removed; -1 when the
    /// item itself was removed.
    public static func afterRemoving(_ removed: [Int], from index: Int) -> Int {
        guard index >= 0 else { return index }
        if removed.contains(index) { return -1 }
        return index - removed.filter { $0 < index }.count
    }

    /// The index after one item moves from one place to another.
    public static func afterMoving(from oldIndex: Int, to newIndex: Int, index: Int) -> Int {
        guard index >= 0 else { return index }
        if index == oldIndex { return newIndex }
        var result = index
        if oldIndex < result { result -= 1 }
        if newIndex <= result { result += 1 }
        return result
    }
}
