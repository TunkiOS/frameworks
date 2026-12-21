import Foundation

/// Space kept clear inside the edges of a section or a grid.
public struct LayoutInsets: Equatable {
    /// Above.
    public var top: Double
    /// On the left.
    public var left: Double
    /// Below.
    public var bottom: Double
    /// On the right.
    public var right: Double

    /// Makes insets.
    public init(top: Double = 0, left: Double = 0, bottom: Double = 0, right: Double = 0) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
    }
}

/// The frames a collection layout gives: each section's items, headers and footers, and the size of the whole.
public struct CollectionFrames: Equatable {
    /// Each section's items' frames.
    public var items: [[LayoutRect]] = []
    /// Each section's header, or nil where it has none.
    public var headers: [LayoutRect?] = []
    /// Each section's footer, or nil where it has none.
    public var footers: [LayoutRect?] = []
    /// The size of the content.
    public var contentSize = LayoutSize.zero

    /// Makes an empty set of frames.
    public init() {}
}

/// A flow layout: items of one size in lines across (or, scrolling sideways, in columns down) each section, inside the section's insets, with header and footer bands around each section.
public struct FlowLayoutModel: Equatable {
    /// The size of every item.
    public var itemSize = LayoutSize(width: 50, height: 50)
    /// The least space between lines (columns when scrolling sideways).
    public var lineSpacing = 10.0
    /// The least space between items in a line.
    public var interitemSpacing = 10.0
    /// The space inside each section's edges.
    public var sectionInset = LayoutInsets()
    /// The height (the width when scrolling sideways) of each section's header; 0 for none.
    public var headerSize = LayoutSize.zero
    /// The height (the width when scrolling sideways) of each section's footer; 0 for none.
    public var footerSize = LayoutSize.zero
    /// Whether the sections run left to right instead of top to bottom.
    public var horizontal = false

    /// Makes a flow layout with the defaults of a new one.
    ///
    /// QUIRK: a new flow layout's items are 50 by 50 with 10 points between lines and between items, no insets and no headers or footers; observed on macOS 27.0.1 through NSCollectionViewFlowLayout, pinned by CollectionTests.
    public init() {}

    /// How many items fit in a line `length` long, at least one.
    func capacity(length: Double, item: Double) -> Int {
        max(1, Int(((length + interitemSpacing) / max(item + interitemSpacing, 1)).rounded(.down)))
    }

    /// Lays out sections with `counts` items in a view `bounds` big.
    ///
    /// QUIRK: a line's items are spread out to fill it, the space between them being what the line leaves when it holds as many as fit; a shorter last line keeps that spacing. Observed on macOS 27.0.1 through NSCollectionViewFlowLayout.layoutAttributesForItem(at:) in a 200 by 300 view (items 50 wide in 189 points sit at 4, 73.5 and 143, and a last line of two at 4 and 73.5), pinned by CollectionTests.
    public func layout(counts: [Int], bounds: LayoutSize) -> CollectionFrames {
        var frames = CollectionFrames()
        // Along is the direction lines fill in, across the one they stack in.
        let alongLength = horizontal ? bounds.height : bounds.width
        let itemAlong = horizontal ? itemSize.height : itemSize.width
        let itemAcross = horizontal ? itemSize.width : itemSize.height
        let startInset = horizontal ? sectionInset.top : sectionInset.left
        let endInset = horizontal ? sectionInset.bottom : sectionInset.right
        let beforeInset = horizontal ? sectionInset.left : sectionInset.top
        let afterInset = horizontal ? sectionInset.right : sectionInset.bottom
        let headerAcross = horizontal ? headerSize.width : headerSize.height
        let footerAcross = horizontal ? footerSize.width : footerSize.height
        func rect(along: Double, across: Double, alongSize: Double, acrossSize: Double) -> LayoutRect {
            horizontal ? LayoutRect(x: across, y: along, width: acrossSize, height: alongSize)
                : LayoutRect(x: along, y: across, width: alongSize, height: acrossSize)
        }

        let available = max(0, alongLength - startInset - endInset)
        let perLine = capacity(length: available, item: itemAlong)
        let gap = perLine > 1 ? (available - Double(perLine) * itemAlong) / Double(perLine - 1) : 0
        var position = 0.0
        for count in counts {
            if headerAcross > 0 {
                frames.headers.append(rect(along: 0, across: position, alongSize: alongLength, acrossSize: headerAcross))
                position += headerAcross
            } else {
                frames.headers.append(nil)
            }
            position += beforeInset
            var items: [LayoutRect] = []
            for index in 0..<max(0, count) {
                let line = index / perLine, slot = index % perLine
                items.append(rect(along: startInset + Double(slot) * (itemAlong + gap),
                                  across: position + Double(line) * (itemAcross + lineSpacing),
                                  alongSize: itemAlong, acrossSize: itemAcross))
            }
            frames.items.append(items)
            let lines = (max(0, count) + perLine - 1) / perLine
            if lines > 0 { position += Double(lines) * itemAcross + Double(lines - 1) * lineSpacing }
            position += afterInset
            if footerAcross > 0 {
                frames.footers.append(rect(along: 0, across: position, alongSize: alongLength, acrossSize: footerAcross))
                position += footerAcross
            } else {
                frames.footers.append(nil)
            }
        }
        frames.contentSize = horizontal ? LayoutSize(width: position, height: bounds.height) : LayoutSize(width: bounds.width, height: position)
        return frames
    }
}

/// A grid: items in rows filling the width, as many columns as items of the least size fit, each item as wide as the columns share and as tall as `itemHeight`.
public struct GridLayoutModel: Equatable {
    /// The space inside the edges.
    public var margins = LayoutInsets()
    /// The space between items in a row.
    public var interitemSpacing = 0.0
    /// The space between rows.
    public var lineSpacing = 0.0
    /// The most rows, or 0 for no limit.
    public var maximumRows = 0
    /// The most columns, or 0 for no limit.
    public var maximumColumns = 0
    /// The least size of an item.
    public var minimumItemSize = LayoutSize.zero
    /// The greatest size of an item; 0 on an axis for no limit.
    public var maximumItemSize = LayoutSize.zero

    /// Makes a grid with no margins, spacing or limits.
    public init() {}

    /// The number of columns `count` items take in a view `width` wide: as many of the least width as fit, at most the most columns, and at least enough that the rows stay inside the most rows.
    public func columns(count: Int, width: Double, itemWidth: Double) -> Int {
        let available = max(0, width - margins.left - margins.right)
        var columns = max(1, Int(((available + interitemSpacing) / max(itemWidth + interitemSpacing, 1)).rounded(.down)))
        if maximumColumns > 0 { columns = min(columns, maximumColumns) }
        if maximumRows > 0 { columns = max(columns, (count + maximumRows - 1) / maximumRows) }
        return columns
    }

    /// Lays out `count` items in a view `width` wide, with items `itemSize` at least (the least size where it is set) and `itemHeight` tall.
    ///
    /// QUIRK: the columns share the width left after the margins and spacing, up to the greatest item width, and items are as tall as the greatest item height when one is set; observed on macOS 27.0.1 through NSCollectionViewGridLayout in a 200 point view (four items 43.5 wide at 3, 52.5, 102 and 151.5, 50 high), pinned by CollectionTests.
    public func layout(count: Int, width: Double, itemSize: LayoutSize, itemHeight: Double) -> CollectionFrames {
        var frames = CollectionFrames()
        var least = itemSize
        if minimumItemSize.width > 0 { least.width = minimumItemSize.width }
        if minimumItemSize.height > 0 { least.height = minimumItemSize.height }
        least.width = max(least.width, 1)
        let height = max(itemHeight, 1)
        let columns = columns(count: count, width: width, itemWidth: least.width)
        let available = max(0, width - margins.left - margins.right)
        var itemWidth = max(least.width, (available - Double(columns - 1) * interitemSpacing) / Double(columns))
        if maximumItemSize.width > 0 { itemWidth = min(itemWidth, max(maximumItemSize.width, least.width)) }
        frames.items = [(0..<max(0, count)).map { index in
            LayoutRect(x: margins.left + Double(index % columns) * (itemWidth + interitemSpacing),
                       y: margins.top + Double(index / columns) * (height + lineSpacing), width: itemWidth, height: height)
        }]
        frames.headers = [nil]
        frames.footers = [nil]
        let rows = (max(0, count) + columns - 1) / columns
        let used = min(columns, max(count, 1))
        let contentWidth = margins.left + Double(used) * itemWidth + Double(used - 1) * interitemSpacing + margins.right
        let contentHeight = rows > 0 ? margins.top + Double(rows) * height + Double(rows - 1) * lineSpacing + margins.bottom : margins.top + margins.bottom
        frames.contentSize = LayoutSize(width: contentWidth, height: contentHeight)
        return frames
    }

    /// The height of a grid layout's items: the greatest height when one is set, else the least.
    public var itemHeight: Double {
        maximumItemSize.height > 0 ? max(maximumItemSize.height, minimumItemSize.height) : minimumItemSize.height
    }
}

/// The selection of a collection view: items by section and index.
public struct CollectionSelection: Equatable {
    /// The selected items, as (section, item), in order.
    public private(set) var paths: [[Int]] = []
    /// Whether several items may be selected.
    public var allowsMultiple = false
    /// Whether the selection may be emptied.
    public var allowsEmpty = true

    /// Makes an empty selection.
    public init() {}

    /// Whether an item is selected.
    public func contains(_ path: [Int]) -> Bool { paths.contains(path) }

    /// Adds items to the selection.
    public mutating func select(_ added: [[Int]]) {
        for path in added where !paths.contains(path) { paths.append(path) }
        paths.sort { $0.lexicographicallyPrecedes($1) }
    }

    /// Replaces the selection.
    public mutating func set(_ new: [[Int]]) {
        paths = []
        select(new)
    }

    /// Takes items out of the selection.
    public mutating func deselect(_ removed: [[Int]]) { paths.removeAll { removed.contains($0) } }

    /// Drops items that are no longer there, given each section's count.
    public mutating func clip(to counts: [Int]) {
        paths.removeAll { $0.count != 2 || !counts.indices.contains($0[0]) || $0[1] >= counts[$0[0]] }
    }

    /// What a click on an item does: it alone is selected, or with `extend` and several allowed, it is added; a click on nothing clears the selection when that is allowed.
    public mutating func click(_ path: [Int]?, extend: Bool) {
        if let path {
            if extend && allowsMultiple { select([path]) } else { set([path]) }
        } else if allowsEmpty {
            paths = []
        }
    }
}
