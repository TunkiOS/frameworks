import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

// The arithmetic of a compositional layout: sections made of groups of items, each sized absolutely,
// as a fraction of its container, or by an estimate that the measured size replaces; groups repeat
// until a section's items run out. The Objective-C description classes are turned into these values,
// laid out here, and read back as frames.
//
// QUIRK: the rules below were observed on Mac Catalyst 27.0 by laying out 320 by 480 point collection
// views and reading every element's frame (pinned by `CompositionalLayoutTests`):
// - a group works out how many children it holds as if items never ran out, and its fractional
//   children are sized against its length less the spacing between them, so three thirds with 10
//   points of spacing in 320 points are 100 points each;
// - space left over in a group is shared equally by its flexible spacings, the flexible edges of its
//   children included;
// - `subitem:count:` divides the group's length (less spacing) equally, rounded down to the pixel;
// - the last group of a section, when items run out, is cut short along the scrolling axis: a group
//   laid out along that axis is as long as its placed children reach plus their offset from its start,
//   and a group laid out across it keeps its length less its own insets;
// - a section with no items takes no space but for its boundary supplementary items; a leading or
//   trailing boundary item of a vertical layout does not move the items but makes the section at
//   least as tall as itself;
// - supplementary and boundary items are above the cells (z 1), and cells of a section that has
//   decoration items are at z 1; a pinned boundary item's z is raised by 1,000,000,000.

/// A length of a compositional layout element.
public enum CompositionalDimension: Equatable, Sendable {
    case fractionalWidth(CGFloat)
    case fractionalHeight(CGFloat)
    case absolute(CGFloat)
    case estimated(CGFloat)
    case uniformAcrossSiblings(CGFloat)

    /// Whether the measured size of the element replaces the value.
    public var isEstimated: Bool {
        switch self {
        case .estimated, .uniformAcrossSiblings: return true
        default: return false
        }
    }

    /// The length in points in a container of a size.
    public func resolved(in container: CGSize) -> CGFloat {
        switch self {
        case .fractionalWidth(let f): return f * container.width
        case .fractionalHeight(let f): return f * container.height
        case .absolute(let v), .estimated(let v), .uniformAcrossSiblings(let v): return v
        }
    }
}

/// A width and a height.
public struct CompositionalSize: Equatable, Sendable {
    public var width: CompositionalDimension
    public var height: CompositionalDimension

    public init(width: CompositionalDimension, height: CompositionalDimension) {
        self.width = width
        self.height = height
    }

    public func resolved(in container: CGSize) -> CGSize {
        CGSize(width: width.resolved(in: container), height: height.resolved(in: container))
    }
}

/// Spacing that is exactly so many points, or at least so many.
public enum CompositionalSpacing: Equatable, Sendable {
    case fixed(CGFloat)
    case flexible(CGFloat)

    public var points: CGFloat {
        switch self {
        case .fixed(let v), .flexible(let v): return v
        }
    }

    public var isFlexible: Bool { if case .flexible = self { return true } else { return false } }
}

/// Spacing around an item, on its four sides.
public struct CompositionalEdgeSpacing: Equatable, Sendable {
    public var leading: CompositionalSpacing?
    public var top: CompositionalSpacing?
    public var trailing: CompositionalSpacing?
    public var bottom: CompositionalSpacing?

    public init(leading: CompositionalSpacing? = nil, top: CompositionalSpacing? = nil, trailing: CompositionalSpacing? = nil,
                bottom: CompositionalSpacing? = nil) {
        self.leading = leading
        self.top = top
        self.trailing = trailing
        self.bottom = bottom
    }
}

/// Insets, as top, leading, bottom and trailing; leading is left.
public struct CompositionalInsets: Equatable, Sendable {
    public var top: CGFloat
    public var leading: CGFloat
    public var bottom: CGFloat
    public var trailing: CGFloat

    public static let zero = CompositionalInsets(top: 0, leading: 0, bottom: 0, trailing: 0)

    public init(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) {
        self.top = top
        self.leading = leading
        self.bottom = bottom
        self.trailing = trailing
    }

    public func inset(_ rect: CGRect) -> CGRect {
        CGRect(x: rect.minX + leading, y: rect.minY + top, width: max(0, rect.width - leading - trailing),
               height: max(0, rect.height - top - bottom))
    }
}

/// The edges of a rectangle, as `NSDirectionalRectEdge` numbers them.
public enum CompositionalEdges {
    public static let top: UInt = 1
    public static let leading: UInt = 2
    public static let bottom: UInt = 4
    public static let trailing: UInt = 8
}

/// A point on or in a rectangle: the middle of each axis whose edges are both or neither named, with
/// an offset in points or as a fraction of the anchored element's size.
public struct CompositionalAnchor: Equatable, Sendable {
    public var edges: UInt
    public var offset: CGPoint
    public var fractional: Bool

    public init(edges: UInt, offset: CGPoint = .zero, fractional: Bool = false) {
        self.edges = edges
        self.offset = offset
        self.fractional = fractional
    }

    /// The anchored point of a rectangle, without the offset.
    func point(in rect: CGRect) -> CGPoint {
        let leading = edges & CompositionalEdges.leading != 0, trailing = edges & CompositionalEdges.trailing != 0
        let top = edges & CompositionalEdges.top != 0, bottom = edges & CompositionalEdges.bottom != 0
        let x = leading == trailing ? rect.midX : (leading ? rect.minX : rect.maxX)
        let y = top == bottom ? rect.midY : (top ? rect.minY : rect.maxY)
        return CGPoint(x: x, y: y)
    }

    /// The offset in points for an element of a size.
    func offset(for size: CGSize) -> CGPoint {
        fractional ? CGPoint(x: offset.x * size.width, y: offset.y * size.height) : offset
    }

    /// The frame of an element of a size whose `itemAnchor` point (these edges, when nil) sits on this
    /// anchor's point of a container.
    public func frame(of size: CGSize, in container: CGRect, itemAnchor: CompositionalAnchor?) -> CGRect {
        let target = point(in: container)
        let shift = offset(for: size)
        let own = itemAnchor ?? CompositionalAnchor(edges: edges)
        let ownPoint = own.point(in: CGRect(origin: .zero, size: size))
        let ownShift = itemAnchor?.offset(for: size) ?? .zero
        return CGRect(x: target.x + shift.x - ownPoint.x - ownShift.x, y: target.y + shift.y - ownPoint.y - ownShift.y,
                      width: size.width, height: size.height)
    }
}

/// A supplementary view fastened to an item or a group.
public struct CompositionalSupplementary: Equatable, Sendable {
    public var size: CompositionalSize
    public var kind: String
    public var containerAnchor: CompositionalAnchor
    public var itemAnchor: CompositionalAnchor?
    public var zIndex: Int

    public init(size: CompositionalSize, kind: String, containerAnchor: CompositionalAnchor, itemAnchor: CompositionalAnchor? = nil,
                zIndex: Int = 1) {
        self.size = size
        self.kind = kind
        self.containerAnchor = containerAnchor
        self.itemAnchor = itemAnchor
        self.zIndex = zIndex
    }
}

/// Where a boundary supplementary item sits, as `NSRectAlignment` numbers it.
public enum CompositionalAlignment {
    public static let none = 0, top = 1, topLeading = 2, leading = 3, bottomLeading = 4, bottom = 5, bottomTrailing = 6,
                      trailing = 7, topTrailing = 8

    static func isTop(_ a: Int) -> Bool { a == top || a == topLeading || a == topTrailing }
    static func isBottom(_ a: Int) -> Bool { a == bottom || a == bottomLeading || a == bottomTrailing }
    static func isLeading(_ a: Int) -> Bool { a == leading || a == topLeading || a == bottomLeading }
    static func isTrailing(_ a: Int) -> Bool { a == trailing || a == topTrailing || a == bottomTrailing }
}

/// A header, footer or other view along an edge of a section or of the whole layout.
public struct CompositionalBoundary: Equatable, Sendable {
    public var size: CompositionalSize
    public var kind: String
    public var alignment: Int
    public var offset: CGPoint
    public var extendsBoundary: Bool
    public var pinToVisibleBounds: Bool
    public var zIndex: Int

    public init(size: CompositionalSize, kind: String, alignment: Int, offset: CGPoint = .zero, extendsBoundary: Bool = true,
                pinToVisibleBounds: Bool = false, zIndex: Int = 1) {
        self.size = size
        self.kind = kind
        self.alignment = alignment
        self.offset = offset
        self.extendsBoundary = extendsBoundary
        self.pinToVisibleBounds = pinToVisibleBounds
        self.zIndex = zIndex
    }
}

/// A view behind a section, such as its background.
public struct CompositionalDecoration: Equatable, Sendable {
    public var kind: String
    public var insets: CompositionalInsets
    public var zIndex: Int

    public init(kind: String, insets: CompositionalInsets = .zero, zIndex: Int = 0) {
        self.kind = kind
        self.insets = insets
        self.zIndex = zIndex
    }
}

/// A frame a custom group gives one of its items.
public struct CompositionalCustomFrame: Equatable, Sendable {
    public var frame: CGRect
    public var zIndex: Int

    public init(frame: CGRect, zIndex: Int = 0) {
        self.frame = frame
        self.zIndex = zIndex
    }
}

/// An item or a group of a section's description.
public final class CompositionalNode {
    public enum Arrangement {
        /// An item: one cell.
        case item
        /// A group that lays its children in a row.
        case horizontal
        /// A group that lays its children in a column.
        case vertical
        /// A group whose frames a block gives for its size.
        case custom((CGSize) -> [CompositionalCustomFrame])
    }

    public var arrangement: Arrangement
    public var size: CompositionalSize
    public var contentInsets: CompositionalInsets
    public var edgeSpacing: CompositionalEdgeSpacing?
    public var supplementaries: [CompositionalSupplementary]
    public var subitems: [CompositionalNode]
    /// A group made with `subitem:count:`: how many equal children it divides its length into.
    public var equalCount: Int?
    /// A group made with `repeatingSubitem:count:`: how many times it repeats its subitem.
    public var repeatCount: Int?
    public var interItemSpacing: CompositionalSpacing?

    public init(arrangement: Arrangement, size: CompositionalSize, contentInsets: CompositionalInsets = .zero,
                edgeSpacing: CompositionalEdgeSpacing? = nil, supplementaries: [CompositionalSupplementary] = [],
                subitems: [CompositionalNode] = [], equalCount: Int? = nil, repeatCount: Int? = nil,
                interItemSpacing: CompositionalSpacing? = nil) {
        self.arrangement = arrangement
        self.size = size
        self.contentInsets = contentInsets
        self.edgeSpacing = edgeSpacing
        self.supplementaries = supplementaries
        self.subitems = subitems
        self.equalCount = equalCount
        self.repeatCount = repeatCount
        self.interItemSpacing = interItemSpacing
    }

    var isItem: Bool { if case .item = arrangement { return true } else { return false } }
}

/// How a section scrolls across the layout's direction.
public enum CompositionalOrthogonalScrolling: Int, Sendable {
    case none, continuous, continuousGroupLeadingBoundary, paging, groupPaging, groupPagingCentered
}

/// A section's description.
public struct CompositionalSection {
    public var group: CompositionalNode
    public var contentInsets: CompositionalInsets
    public var interGroupSpacing: CGFloat
    public var orthogonalScrolling: CompositionalOrthogonalScrolling
    public var boundaries: [CompositionalBoundary]
    public var decorations: [CompositionalDecoration]
    public var supplementariesFollowContentInsets: Bool
    /// The space before the section's headers.
    public var spaceBefore: CGFloat = 0

    public init(group: CompositionalNode, contentInsets: CompositionalInsets = .zero, interGroupSpacing: CGFloat = 0,
                orthogonalScrolling: CompositionalOrthogonalScrolling = .none, boundaries: [CompositionalBoundary] = [],
                decorations: [CompositionalDecoration] = [], supplementariesFollowContentInsets: Bool = true) {
        self.group = group
        self.contentInsets = contentInsets
        self.interGroupSpacing = interGroupSpacing
        self.orthogonalScrolling = orthogonalScrolling
        self.boundaries = boundaries
        self.decorations = decorations
        self.supplementariesFollowContentInsets = supplementariesFollowContentInsets
    }
}

/// One element a compositional layout places other than a cell.
public struct CompositionalElement: Equatable, Sendable {
    /// The element's kind.
    public var kind: String
    /// The item it belongs to; nil for a section's own elements.
    public var item: Int?
    /// Which of the section's elements of the kind it is.
    public var index: Int
    public var frame: CGRect
    public var zIndex: Int
    /// A boundary item that stays in view while its section is.
    public var pinned: Bool
    /// The pinned item's alignment.
    public var alignment: Int

    public init(kind: String, item: Int?, index: Int, frame: CGRect, zIndex: Int, pinned: Bool = false, alignment: Int = 0) {
        self.kind = kind
        self.item = item
        self.index = index
        self.frame = frame
        self.zIndex = zIndex
        self.pinned = pinned
        self.alignment = alignment
    }
}

/// A section as placed.
public struct CompositionalPlacedSection: Equatable, Sendable {
    public var frame: CGRect = .zero
    public var items: [CGRect] = []
    public var itemZIndex: [Int] = []
    public var supplementaries: [CompositionalElement] = []
    public var boundaries: [CompositionalElement] = []
    public var decorations: [CompositionalElement] = []
    /// Items whose size the cell is asked for.
    public var estimatedItems: Set<Int> = []
    /// Those of them whose width, and whose height, is the cell's to say.
    public var estimatedWidths: Set<Int> = []
    public var estimatedHeights: Set<Int> = []
    /// Boundary kinds whose size the view is asked for.
    public var estimatedBoundaries: Set<String> = []

    public init() {}
}

/// The values of a compositional layout's configuration.
public struct CompositionalConfiguration {
    public var vertical: Bool
    public var interSectionSpacing: CGFloat
    public var boundaries: [CompositionalBoundary]

    public init(vertical: Bool = true, interSectionSpacing: CGFloat = 0, boundaries: [CompositionalBoundary] = []) {
        self.vertical = vertical
        self.interSectionSpacing = interSectionSpacing
        self.boundaries = boundaries
    }
}

/// The measured sizes of self-sizing elements.
public struct CompositionalMeasurements: Equatable, Sendable {
    public var items: [RowPath: CGSize] = [:]
    /// Boundary items by section (-1 for the layout's own) and kind.
    public var boundaries: [String: CGSize] = [:]

    public init() {}

    public static func boundaryKey(section: Int, kind: String) -> String { "\(section)/\(kind)" }
}

/// A compositional layout worked out for a container.
public struct CompositionalLayoutSolution: Equatable, Sendable {
    public var sections: [CompositionalPlacedSection] = []
    public var globals: [CompositionalElement] = []
    public var contentSize: CGSize = .zero

    public init() {}

    /// Lays out sections (nil where a section has no description and no items) with item counts in a
    /// container of a size, at a scale.
    public init(sections descriptions: [CompositionalSection?], counts: [Int], container: CGSize,
                configuration: CompositionalConfiguration = CompositionalConfiguration(), measured: CompositionalMeasurements = .init(),
                scale: CGFloat = 2) {
        let vertical = configuration.vertical
        let solver = SectionSolver(container: container, vertical: vertical, measured: measured, scale: max(scale, 1))
        var along: CGFloat = 0
        let globalStart = configuration.boundaries.filter { vertical ? CompositionalAlignment.isTop($0.alignment) : CompositionalAlignment.isLeading($0.alignment) }
        let globalEnd = configuration.boundaries.filter { vertical ? CompositionalAlignment.isBottom($0.alignment) : CompositionalAlignment.isTrailing($0.alignment) }
        var kindCounts: [String: Int] = [:]
        func placeGlobal(_ boundary: CompositionalBoundary) {
            let size = solver.boundarySize(boundary, across: vertical ? container.width : container.height, section: -1)
            let frame = vertical ? CGRect(x: boundary.offset.x, y: along + boundary.offset.y, width: size.width, height: size.height)
                                 : CGRect(x: along + boundary.offset.x, y: boundary.offset.y, width: size.width, height: size.height)
            let index = kindCounts[boundary.kind, default: 0]
            kindCounts[boundary.kind] = index + 1
            globals.append(CompositionalElement(kind: boundary.kind, item: nil, index: index, frame: solver.snap(frame),
                                                zIndex: boundary.zIndex + (boundary.pinToVisibleBounds ? 1_000_000_000 : 0),
                                                pinned: boundary.pinToVisibleBounds, alignment: boundary.alignment))
            if boundary.extendsBoundary { along += vertical ? size.height : size.width }
        }
        globalStart.forEach(placeGlobal)
        for (index, description) in descriptions.enumerated() {
            if index > 0 { along += configuration.interSectionSpacing }
            let count = index < counts.count ? counts[index] : 0
            guard let description else {
                var empty = CompositionalPlacedSection()
                empty.frame = vertical ? CGRect(x: 0, y: along, width: container.width, height: 0)
                                       : CGRect(x: along, y: 0, width: 0, height: container.height)
                sections.append(empty)
                continue
            }
            let placed = solver.place(description, section: index, count: count, at: along)
            sections.append(placed)
            along = vertical ? placed.frame.maxY : placed.frame.maxX
        }
        globalEnd.forEach(placeGlobal)
        let length = (along * solver.scale).rounded(.up) / solver.scale
        contentSize = vertical ? CGSize(width: container.width, height: max(0, length))
                               : CGSize(width: max(0, length), height: container.height)
    }

    /// Where a pinned boundary element is with the visible part of the layout at a rectangle.
    public func pinnedFrame(of element: CompositionalElement, in sectionFrame: CGRect?, visible: CGRect, vertical: Bool) -> CGRect {
        guard element.pinned else { return element.frame }
        var frame = element.frame
        let limit = sectionFrame ?? CGRect(origin: .zero, size: contentSize)
        let atEnd = vertical ? CompositionalAlignment.isBottom(element.alignment) : CompositionalAlignment.isTrailing(element.alignment)
        if vertical {
            if atEnd {
                frame.origin.y = max(min(frame.minY, visible.maxY - frame.height), limit.minY)
            } else {
                frame.origin.y = min(max(frame.minY, visible.minY), limit.maxY - frame.height)
            }
        } else {
            if atEnd {
                frame.origin.x = max(min(frame.minX, visible.maxX - frame.width), limit.minX)
            } else {
                frame.origin.x = min(max(frame.minX, visible.minX), limit.maxX - frame.width)
            }
        }
        return frame
    }
}

/// Places one section at a time.
struct SectionSolver {
    let container: CGSize
    let vertical: Bool
    let measured: CompositionalMeasurements
    let scale: CGFloat

    func snap(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
    func floorToPixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.down) / scale }

    /// A frame with both edges on the pixel grid.
    func snap(_ rect: CGRect) -> CGRect {
        let minX = snap(rect.minX), minY = snap(rect.minY)
        return CGRect(x: minX, y: minY, width: snap(rect.maxX) - minX, height: snap(rect.maxY) - minY)
    }

    func boundarySize(_ boundary: CompositionalBoundary, across: CGFloat, section: Int) -> CGSize {
        let room = vertical ? CGSize(width: across, height: container.height) : CGSize(width: container.width, height: across)
        var size = boundary.size.resolved(in: room)
        if let found = measured.boundaries[CompositionalMeasurements.boundaryKey(section: section, kind: boundary.kind)] {
            if boundary.size.width.isEstimated { size.width = found.width }
            if boundary.size.height.isEstimated { size.height = found.height }
        }
        return size
    }

    func place(_ description: CompositionalSection, section: Int, count: Int, at start: CGFloat) -> CompositionalPlacedSection {
        var placed = CompositionalPlacedSection()
        placed.items = Array(repeating: .zero, count: count)
        placed.itemZIndex = Array(repeating: description.decorations.isEmpty ? 0 : 1, count: count)
        let insets = description.contentInsets
        let follow = description.supplementariesFollowContentInsets
        // The extent across the scrolling direction, and where it starts, of the section's content.
        let fullAcross = vertical ? container.width : container.height
        let contentAcrossStart = vertical ? insets.leading : insets.top
        let contentAcross = max(0, fullAcross - (vertical ? insets.leading + insets.trailing : insets.top + insets.bottom))
        let boundaryAcrossStart = follow ? contentAcrossStart : 0
        let boundaryAcross = follow ? contentAcross : fullAcross

        func isStart(_ b: CompositionalBoundary) -> Bool {
            vertical ? CompositionalAlignment.isTop(b.alignment) : CompositionalAlignment.isLeading(b.alignment)
        }
        func isEnd(_ b: CompositionalBoundary) -> Bool {
            vertical ? CompositionalAlignment.isBottom(b.alignment) : CompositionalAlignment.isTrailing(b.alignment)
        }
        /// The offset across of a boundary item of a length, for its alignment.
        func acrossOffset(_ b: CompositionalBoundary, length: CGFloat) -> CGFloat {
            let before = vertical ? CompositionalAlignment.isLeading(b.alignment) : CompositionalAlignment.isTop(b.alignment)
            let after = vertical ? CompositionalAlignment.isTrailing(b.alignment) : CompositionalAlignment.isBottom(b.alignment)
            if before { return boundaryAcrossStart }
            if after { return boundaryAcrossStart + boundaryAcross - length }
            return boundaryAcrossStart + (boundaryAcross - length) / 2
        }
        func rect(along: CGFloat, across: CGFloat, size: CGSize) -> CGRect {
            vertical ? CGRect(x: across, y: along, width: size.width, height: size.height)
                     : CGRect(x: along, y: across, width: size.width, height: size.height)
        }
        func alongLength(_ size: CGSize) -> CGFloat { vertical ? size.height : size.width }
        func acrossLength(_ size: CGSize) -> CGFloat { vertical ? size.width : size.height }

        var kindCounts: [String: Int] = [:]
        var pending: [(CompositionalBoundary, CGSize)] = []
        func addBoundary(_ b: CompositionalBoundary, frame: CGRect) {
            let index = kindCounts[b.kind, default: 0]
            kindCounts[b.kind] = index + 1
            placed.boundaries.append(CompositionalElement(kind: b.kind, item: nil, index: index, frame: snap(frame),
                                                          zIndex: b.zIndex + (b.pinToVisibleBounds ? 1_000_000_000 : 0),
                                                          pinned: b.pinToVisibleBounds, alignment: b.alignment))
            if b.size.width.isEstimated || b.size.height.isEstimated { placed.estimatedBoundaries.insert(b.kind) }
        }

        var along = start + description.spaceBefore
        func alongOffset(_ b: CompositionalBoundary) -> CGFloat { vertical ? b.offset.y : b.offset.x }
        // Boundary items at the start that move the content.
        // QUIRK: each ends where the content begins, moved by its offset, and the section begins with the one that reaches
        // furthest; those at the end are the same the other way round. Observed on Mac Catalyst 27.0 with one and two items and
        // offsets either way, pinned by boundariesWithOffsets.
        let starts = description.boundaries.filter { isStart($0) && $0.extendsBoundary }.map { ($0, boundarySize($0, across: boundaryAcross, section: section)) }
        let startDepth = starts.map { alongLength($0.1) - alongOffset($0.0) }.reduce(0, max)
        for (b, size) in starts {
            addBoundary(b, frame: rect(along: along + startDepth - alongLength(size) + alongOffset(b),
                                       across: acrossOffset(b, length: acrossLength(size)) + (vertical ? b.offset.x : b.offset.y), size: size))
        }
        along += startDepth

        if count > 0 {
            along += vertical ? insets.top : insets.leading
            let orthogonal = description.orthogonalScrolling != .none
            // QUIRK: the groups of a section that scrolls across are measured by the whole container, and not by what the
            // section's insets leave of it; observed on Mac Catalyst 27.0 with groups of 0.4, 0.45 and 0.9 of the width and every
            // kind of scrolling, pinned by orthogonalGroupsTakeTheContainersWidth.
            let room = orthogonal ? fullAcross : contentAcross
            let contentRoom = vertical ? CGSize(width: room, height: container.height) : CGSize(width: container.width, height: room)
            var cursor = 0
            var groupAlong = along
            var groupAcross = contentAcrossStart
            var deepest: CGFloat = 0
            var first = true
            while cursor < count {
                let before = cursor
                let groupSize = description.group.size.resolved(in: contentRoom)
                if !first {
                    if orthogonal { groupAcross += description.interGroupSpacing } else { groupAlong += description.interGroupSpacing }
                }
                first = false
                let origin = orthogonal ? rect(along: groupAlong, across: groupAcross, size: .zero).origin
                                        : rect(along: groupAlong, across: contentAcrossStart, size: .zero).origin
                var frame = CGRect(origin: origin, size: groupSize)
                var sink = Sink(section: section, count: count)
                let outcome = layOut(description.group, in: &frame, cursor: &cursor, sink: &sink)
                for (item, itemFrame) in sink.frames { placed.items[item] = snap(itemFrame) }
                for (item, z) in sink.zIndexes { placed.itemZIndex[item] = z }
                placed.estimatedItems.formUnion(sink.estimated)
                placed.estimatedWidths.formUnion(sink.estimatedWidths)
                placed.estimatedHeights.formUnion(sink.estimatedHeights)
                for element in sink.supplementaries {
                    var element = element
                    element.frame = snap(element.frame)
                    placed.supplementaries.append(element)
                }
                if cursor == before { break }
                let length = cursor >= count && outcome.partial
                    ? partialLength(of: description.group, size: groupSize, frame: frame, from: before, section: section, reached: sink)
                    : alongLength(frame.size)
                if orthogonal {
                    groupAcross += acrossLength(frame.size)
                    deepest = max(deepest, length)
                } else {
                    groupAlong += length
                }
            }
            along = orthogonal ? along + deepest : groupAlong
            along += vertical ? insets.bottom : insets.trailing
        }

        // Boundary items at the end that move the content.
        var endDepth: CGFloat = 0
        for b in description.boundaries where isEnd(b) && b.extendsBoundary {
            let size = boundarySize(b, across: boundaryAcross, section: section)
            addBoundary(b, frame: rect(along: along + (vertical ? b.offset.y : b.offset.x),
                                       across: acrossOffset(b, length: acrossLength(size)) + (vertical ? b.offset.x : b.offset.y), size: size))
            endDepth = max(endDepth, alongLength(size) + alongOffset(b))
        }
        along += endDepth

        // Side items, and those that do not move the content, are placed on the section's frame.
        var sectionEnd = along
        for b in description.boundaries where !(b.extendsBoundary && (isStart(b) || isEnd(b))) {
            let size = boundarySize(b, across: boundaryAcross, section: section)
            let alongPosition: CGFloat
            if isEnd(b) { alongPosition = along - alongLength(size) } else if isStart(b) { alongPosition = start }
            else { alongPosition = start + startDepth }
            addBoundary(b, frame: rect(along: alongPosition + (vertical ? b.offset.y : b.offset.x),
                                       across: acrossOffset(b, length: acrossLength(size)) + (vertical ? b.offset.x : b.offset.y), size: size))
            if b.extendsBoundary { sectionEnd = max(sectionEnd, alongPosition + alongLength(size)) }
        }
        placed.boundaries.sort { ($0.frame.minY, $0.frame.minX) < ($1.frame.minY, $1.frame.minX) }
        placed.frame = vertical ? CGRect(x: 0, y: start, width: container.width, height: sectionEnd - start)
                                : CGRect(x: start, y: 0, width: sectionEnd - start, height: container.height)
        for decoration in description.decorations {
            let count = kindCounts[decoration.kind, default: 0]
            kindCounts[decoration.kind] = count + 1
            placed.decorations.append(CompositionalElement(kind: decoration.kind, item: nil, index: count,
                                                           frame: snap(decoration.insets.inset(placed.frame)), zIndex: decoration.zIndex))
        }
        return placed
    }

    /// The length of a group whose items ran out.
    ///
    /// QUIRK: it is as much shorter than the inside of a full group as the items reach less far than a full group's would, so
    /// what a full group leaves after its items is left here too, and its own insets are not counted. Observed on Mac Catalyst
    /// 27.0 with 24 kinds of groups of 1 to 9 items, pinned by groupsThatRunOut.
    func partialLength(of group: CompositionalNode, size: CGSize, frame: CGRect, from cursor: Int, section: Int, reached: Sink) -> CGFloat {
        func length(_ size: CGSize) -> CGFloat { vertical ? size.height : size.width }
        func reach(_ sink: Sink) -> CGFloat { sink.frames.map { vertical ? $0.1.maxY : $0.1.maxX }.max() ?? 0 }
        if (vertical ? group.size.height : group.size.width).isEstimated { return length(frame.size) }
        var whole = CGRect(origin: frame.origin, size: size), next = cursor, full = Sink(section: section, count: .max)
        _ = layOut(group, in: &whole, cursor: &next, sink: &full)
        return max(0, length(group.contentInsets.inset(whole).size) + reach(reached) - reach(full))
    }

    /// What a layout pass writes.
    struct Sink {
        let section: Int
        let count: Int
        var frames: [(Int, CGRect)] = []
        var zIndexes: [(Int, Int)] = []
        var estimated: Set<Int> = []
        var estimatedWidths: Set<Int> = []
        var estimatedHeights: Set<Int> = []
        var supplementaries: [CompositionalElement] = []
        var supplementaryCounts: [String: Int] = [:]
    }

    struct Outcome {
        /// Whether items ran out before the node was full.
        var partial: Bool
        var placedAny: Bool
    }

    /// The measured size of an item, for its estimated dimensions.
    func measuredSize(_ node: CompositionalNode, item: Int, section: Int, resolved: CGSize) -> CGSize {
        guard let found = measured.items[RowPath(section: section, row: item)] else { return resolved }
        var size = resolved
        if node.size.width.isEstimated { size.width = found.width }
        if node.size.height.isEstimated { size.height = found.height }
        return size
    }

    /// Lays out a node in a frame whose size is the node's resolved size, taking items from `cursor`.
    /// A group with an estimated dimension takes the length its children need.
    func layOut(_ node: CompositionalNode, in frame: inout CGRect, cursor: inout Int, sink: inout Sink) -> Outcome {
        switch node.arrangement {
        case .item:
            guard cursor < sink.count else { return Outcome(partial: true, placedAny: false) }
            let item = cursor
            cursor += 1
            frame.size = measuredSize(node, item: item, section: sink.section, resolved: frame.size)
            if node.size.width.isEstimated || node.size.height.isEstimated { sink.estimated.insert(item) }
            if node.size.width.isEstimated { sink.estimatedWidths.insert(item) }
            if node.size.height.isEstimated { sink.estimatedHeights.insert(item) }
            let itemFrame = node.contentInsets.inset(frame)
            sink.frames.append((item, itemFrame))
            attachSupplementaries(node, to: itemFrame, item: item, sink: &sink)
            return Outcome(partial: false, placedAny: true)
        case .custom(let provider):
            let content = node.contentInsets.inset(frame)
            let frames = provider(content.size)
            var placed = 0
            for custom in frames {
                guard cursor < sink.count else { break }
                placed += 1
                let item = cursor
                cursor += 1
                let itemFrame = custom.frame.offsetBy(dx: content.minX, dy: content.minY)
                sink.frames.append((item, itemFrame))
                sink.zIndexes.append((item, custom.zIndex))
            }
            return Outcome(partial: placed < frames.count, placedAny: placed > 0)
        case .horizontal, .vertical:
            return layOutGroup(node, in: &frame, cursor: &cursor, sink: &sink)
        }
    }

    func layOutGroup(_ node: CompositionalNode, in frame: inout CGRect, cursor: inout Int, sink: inout Sink) -> Outcome {
        let rowGroup: Bool
        if case .horizontal = node.arrangement { rowGroup = true } else { rowGroup = false }
        let content = node.contentInsets.inset(frame)
        let length = rowGroup ? content.width : content.height
        let spacing = node.interItemSpacing?.points ?? 0
        func lengthOf(_ size: CGSize) -> CGFloat { rowGroup ? size.width : size.height }
        func depthOf(_ size: CGSize) -> CGFloat { rowGroup ? size.height : size.width }
        func leadingSpace(_ child: CompositionalNode) -> CompositionalSpacing? { rowGroup ? child.edgeSpacing?.leading : child.edgeSpacing?.top }
        func trailingSpace(_ child: CompositionalNode) -> CompositionalSpacing? { rowGroup ? child.edgeSpacing?.trailing : child.edgeSpacing?.bottom }
        func room(for n: Int) -> CGSize {
            let reduced = max(0, length - spacing * CGFloat(max(n - 1, 0)))
            return rowGroup ? CGSize(width: reduced, height: content.height) : CGSize(width: content.width, height: reduced)
        }

        // The children the group holds when full, with their sizes.
        var children: [CompositionalNode] = []
        var sizes: [CGSize] = []
        if let n = node.equalCount, let child = node.subitems.first, n > 0 {
            let each = floorToPixel(max(0, length - spacing * CGFloat(n - 1)) / CGFloat(n))
            children = Array(repeating: child, count: n)
            let resolved = child.size.resolved(in: room(for: n))
            sizes = Array(repeating: rowGroup ? CGSize(width: each, height: resolved.height) : CGSize(width: resolved.width, height: each), count: n)
        } else if !node.subitems.isEmpty {
            func candidates(_ n: Int) -> [CompositionalNode] { (0..<n).map { node.subitems[$0 % node.subitems.count] } }
            func fits(_ n: Int) -> Bool {
                let space = room(for: n)
                var total = spacing * CGFloat(n - 1)
                // QUIRK: items of an estimated length are counted at the lengths found so far, so a row takes as many as fit it;
                // observed on Mac Catalyst 27.0 with cells of growing widths, pinned by compositionalRowsOfMeasuredWidths.
                for (index, child) in candidates(n).enumerated() {
                    let guess = child.size.resolved(in: space)
                    total += lengthOf(child.isItem ? measuredSize(child, item: cursor + index, section: sink.section, resolved: guess) : guess) + (leadingSpace(child)?.points ?? 0) + (trailingSpace(child)?.points ?? 0)
                }
                return total <= length + 0.001
            }
            var n: Int
            if let repeats = node.repeatCount {
                n = max(repeats, 1) * node.subitems.count
            } else {
                n = 1
                let limit = 10_000
                while n < limit, fits(n + 1) {
                    let next = node.subitems[n % node.subitems.count]
                    if lengthOf(next.size.resolved(in: room(for: n + 1))) <= 0 && next.isItem { break }
                    n += 1
                }
            }
            children = candidates(n)
            let space = room(for: n)
            sizes = children.map { $0.size.resolved(in: space) }
        }

        // Estimated item children take their measured sizes, for the items they will hold.
        var nextItem = cursor
        for (index, child) in children.enumerated() where child.isItem {
            if nextItem < sink.count {
                sizes[index] = measuredSize(child, item: nextItem, section: sink.section, resolved: sizes[index])
            }
            nextItem += 1
        }

        // Share what is left over among the flexible spacings.
        let used = sizes.map(lengthOf).reduce(0, +) + spacing * CGFloat(max(children.count - 1, 0))
            + children.map { (leadingSpace($0)?.points ?? 0) + (trailingSpace($0)?.points ?? 0) }.reduce(0, +)
        var flexible = node.interItemSpacing?.isFlexible == true ? max(children.count - 1, 0) : 0
        for child in children {
            if leadingSpace(child)?.isFlexible == true { flexible += 1 }
            if trailingSpace(child)?.isFlexible == true { flexible += 1 }
        }
        let share = flexible > 0 ? max(0, length - used) / CGFloat(flexible) : 0

        var position = rowGroup ? content.minX : content.minY
        var placedAny = false
        var partial = false
        var deepest: CGFloat = 0
        for (index, child) in children.enumerated() {
            if index > 0 { position += spacing + (node.interItemSpacing?.isFlexible == true ? share : 0) }
            if let lead = leadingSpace(child) { position += lead.points + (lead.isFlexible ? share : 0) }
            guard cursor < sink.count else {
                partial = true
                break
            }
            // Spacing across the group's direction offsets the child from the group's edge.
            let acrossLead = rowGroup ? child.edgeSpacing?.top : child.edgeSpacing?.leading
            var across = (rowGroup ? content.minY : content.minX) + (acrossLead?.points ?? 0)
            let acrossTrail = rowGroup ? child.edgeSpacing?.bottom : child.edgeSpacing?.trailing
            if acrossLead?.isFlexible == true {
                let spare = max(0, depthOf(content.size) - depthOf(sizes[index]) - (acrossLead?.points ?? 0) - (acrossTrail?.points ?? 0))
                across += acrossTrail?.isFlexible == true ? spare / 2 : spare
            }
            var childFrame = rowGroup ? CGRect(x: position, y: across, width: sizes[index].width, height: sizes[index].height)
                                      : CGRect(x: across, y: position, width: sizes[index].width, height: sizes[index].height)
            let outcome = layOut(child, in: &childFrame, cursor: &cursor, sink: &sink)
            if outcome.placedAny { placedAny = true }
            if outcome.partial { partial = true }
            deepest = max(deepest, depthOf(childFrame.size))
            position += lengthOf(childFrame.size)
            if let trail = trailingSpace(child) { position += trail.points + (trail.isFlexible ? share : 0) }
        }

        // An estimated group takes the length its children need.
        let estimatedAlong = rowGroup ? node.size.height.isEstimated : node.size.width.isEstimated
        if estimatedAlong {
            let need = deepest + (rowGroup ? node.contentInsets.top + node.contentInsets.bottom : node.contentInsets.leading + node.contentInsets.trailing)
            if rowGroup { frame.size.height = need } else { frame.size.width = need }
        }
        let estimatedLength = rowGroup ? node.size.width.isEstimated : node.size.height.isEstimated
        if estimatedLength {
            let need = position - (rowGroup ? content.minX : content.minY)
                + (rowGroup ? node.contentInsets.leading + node.contentInsets.trailing : node.contentInsets.top + node.contentInsets.bottom)
            if rowGroup { frame.size.width = need } else { frame.size.height = need }
        }
        if placedAny { attachSupplementaries(node, to: frame, item: nil, sink: &sink) }
        return Outcome(partial: partial, placedAny: placedAny)
    }

    func attachSupplementaries(_ node: CompositionalNode, to frame: CGRect, item: Int?, sink: inout Sink) {
        for supplementary in node.supplementaries {
            let size = supplementary.size.resolved(in: frame.size)
            let placed = supplementary.containerAnchor.frame(of: size, in: frame, itemAnchor: supplementary.itemAnchor)
            let index = sink.supplementaryCounts[supplementary.kind, default: 0]
            if item == nil { sink.supplementaryCounts[supplementary.kind] = index + 1 }
            sink.supplementaries.append(CompositionalElement(kind: supplementary.kind, item: item, index: item ?? index,
                                                             frame: placed, zIndex: supplementary.zIndex))
        }
    }
}

extension CompositionalLayoutSolution {
    /// The section and item of the cell under a point.
    public func item(at point: CGPoint) -> RowPath? {
        for (section, placed) in sections.enumerated() {
            if let item = placed.items.firstIndex(where: { $0.contains(point) }) { return RowPath(section: section, row: item) }
        }
        return nil
    }
}
