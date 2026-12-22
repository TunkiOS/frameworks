// Where a drop lands among the items of one section laid out in rows: on an
// item, or in the gap before one. A gap inside a row spans the space between
// two items; the gap before a row's first item, and the gap after the
// section's last item, are as wide as the spacing between items.

/// What a point over a section's items drops onto.
public enum DropPlacement: Equatable {
    /// The item at this index.
    case item(Int)
    /// The gap before the item at this index, or after the last for the count of items, with its frame.
    case gap(Int, LayoutRect)
}

/// The items of one section, read as rows, to find gaps between them.
public struct InterItemGaps {
    /// The items' frames, in order.
    public var frames: [LayoutRect]
    /// The space between two items of a row.
    public var interitemSpacing: Double
    /// The space between two rows.
    public var lineSpacing: Double

    /// Makes gaps for items' frames and their spacing.
    public init(frames: [LayoutRect], interitemSpacing: Double, lineSpacing: Double) {
        self.frames = frames
        self.interitemSpacing = interitemSpacing
        self.lineSpacing = lineSpacing
    }

    /// Whether the item at an index starts a row: it is the first, or it does not sit to the right of the one before.
    func startsRow(_ index: Int) -> Bool {
        index == 0 || frames[index].minX <= frames[index - 1].minX
    }

    /// The frame of the gap before the item at an index, or after the last item for the count; nil past that.
    public func gap(before index: Int) -> LayoutRect? {
        guard index >= 0, index <= frames.count else { return nil }
        guard !frames.isEmpty else { return LayoutRect(x: 0, y: 0, width: 0, height: 0) }
        if index == frames.count {
            let last = frames[index - 1]
            return LayoutRect(x: last.maxX, y: last.minY, width: interitemSpacing, height: last.height)
        }
        let item = frames[index]
        if startsRow(index) {
            return LayoutRect(x: item.minX - interitemSpacing, y: item.minY, width: interitemSpacing, height: item.height)
        }
        let previous = frames[index - 1]
        return LayoutRect(x: previous.maxX, y: item.minY, width: item.minX - previous.maxX, height: item.height)
    }

    /// What a point drops onto: the item under it; else the gap of its row it falls in; past the end, the place below the last item.
    public func placement(x: Double, y: Double) -> DropPlacement {
        guard !frames.isEmpty else { return .gap(0, LayoutRect(x: 0, y: 0, width: 0, height: 0)) }
        if let hit = frames.firstIndex(where: { $0.contains(x: x, y: y) }) { return .item(hit) }
        let row = frames.indices.filter { y >= frames[$0].minY && y < frames[$0].maxY }
        if !row.isEmpty {
            let target = row.first { frames[$0].minX >= x } ?? (row.last! + 1)
            return .gap(target, gap(before: target)!)
        }
        let last = frames[frames.count - 1]
        if y >= last.maxY {
            return .gap(frames.count, LayoutRect(x: last.minX, y: last.maxY, width: last.width, height: lineSpacing))
        }
        let below = frames.indices.first { frames[$0].minY > y } ?? frames.count
        return .gap(below, gap(before: below)!)
    }
}
