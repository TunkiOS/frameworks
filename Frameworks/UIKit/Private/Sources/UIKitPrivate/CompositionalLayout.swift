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

    public static func isTop(_ a: Int) -> Bool { a == top || a == topLeading || a == topTrailing }
    public static func isBottom(_ a: Int) -> Bool { a == bottom || a == bottomLeading || a == bottomTrailing }
    static func isLeading(_ a: Int) -> Bool { a == leading || a == topLeading || a == bottomLeading }
    static func isTrailing(_ a: Int) -> Bool { a == trailing || a == topTrailing || a == bottomTrailing }
}

/// A header, footer or other view along an edge of a section or of the whole layout.
public struct CompositionalBoundary: Equatable, Sendable {
    public var size: CompositionalSize
    public var kind: String
    public var alignment: Int
    public var offset: CGPoint
    /// What the view leaves free inside its size.
    public var insets: CompositionalInsets
    public var extendsBoundary: Bool
    public var pinToVisibleBounds: Bool
    public var zIndex: Int

    public init(size: CompositionalSize, kind: String, alignment: Int, offset: CGPoint = .zero, insets: CompositionalInsets = .zero,
                extendsBoundary: Bool = true, pinToVisibleBounds: Bool = false, zIndex: Int = 1) {
        self.insets = insets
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

/// What the safe area or the margins of a view leave free at the two sides across the scrolling direction.
public struct CompositionalMargins: Equatable, Sendable {
    public var start, end: CGFloat

    public init(start: CGFloat = 0, end: CGFloat = 0) { (self.start, self.end) = (start, end) }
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
    /// What is kept free across the scrolling direction, before the section's own insets, for its groups.
    public var margins = CompositionalMargins()
    /// The same for its boundary items where they do not follow the section's insets, and for what is behind it.
    public var boundaryMargins = CompositionalMargins()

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
    /// The length across, from the container's side, that pinned items keep to; nil for the whole container.
    public var pinnedRoom: CGFloat?
    /// Where the items of a section that scrolls by itself are on show, and where it scrolls to.
    public var scrollFrame: CGRect = .zero
    public var scrollRoom: SectionScrollRoom?

    public init() {}
}

/// The values of a compositional layout's configuration.
public struct CompositionalConfiguration {
    public var vertical: Bool
    public var interSectionSpacing: CGFloat
    public var boundaries: [CompositionalBoundary]
    /// Whether the boundary items are placed from right to left; the sections never are.
    public var mirrorsBoundaries = false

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
        let across = vertical ? container.width : container.height
        var edges = BoundaryPlacer(solver: solver, boundaries: configuration.boundaries, section: -1, across: 0, room: across)
        var along = edges.placeStarts(at: 0)
        let first = along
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
        along = edges.placeOthers(from: 0, body: first..<max(first, along))
        globals = edges.placed
        // QUIRK: the layout's own boundary items change sides with the direction, though nothing in a section does; observed on
        // Mac Catalyst 27.0 with every alignment of a layout that scrolls down, pinned by layoutsOwnBoundaries.
        if configuration.mirrorsBoundaries, vertical {
            for index in globals.indices { globals[index].frame.origin.x = container.width - globals[index].frame.maxX }
        }
        let length = (along * solver.scale).rounded(.up) / solver.scale
        contentSize = vertical ? CGSize(width: container.width, height: max(0, length))
                               : CGSize(width: max(0, length), height: container.height)
    }

    /// Where a pinned boundary element is with the visible part of the layout at a rectangle.
    ///
    /// QUIRK: one whose section is in view also stays within the section and, across, within the container, whatever its offset
    /// is; in a section that no boundary item makes longer, within a length as long as its groups are, counted from the
    /// container's side. Observed on Mac Catalyst 27.0 with groups of four widths, two insets and offsets to both sides, pinned
    /// by pinnedItemsStayInside.
    public func pinnedFrame(of element: CompositionalElement, in section: Int?, visible: CGRect, vertical: Bool) -> CGRect {
        guard element.pinned else { return element.frame }
        var frame = element.frame
        let placed = section.map { sections[$0] }
        let limit = placed?.frame ?? CGRect(origin: .zero, size: contentSize)
        func kept() -> CGRect {
            if limit.intersects(visible) {
                let across = placed?.pinnedRoom ?? (vertical ? contentSize.width : contentSize.height)
                func within(_ value: CGFloat, _ length: CGFloat, _ low: CGFloat, _ high: CGFloat) -> CGFloat { max(low, min(value, high - length)) }
                frame.origin.x = vertical ? within(frame.minX, frame.width, 0, across) : within(frame.minX, frame.width, limit.minX, limit.maxX)
                frame.origin.y = vertical ? within(frame.minY, frame.height, limit.minY, limit.maxY) : within(frame.minY, frame.height, 0, across)
            }
            return frame
        }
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
        return kept()
    }
}

/// Places the boundary items of a section, or of a whole layout.
struct BoundaryPlacer {
    let solver: SectionSolver
    let boundaries: [CompositionalBoundary]
    /// The section, or -1 for the layout.
    let section: Int
    /// Where the items' room across the scrolling direction starts, and how much there is.
    let across, room: CGFloat
    var placed: [CompositionalElement] = []
    var estimated: Set<String> = []
    var counts: [String: Int] = [:]

    init(solver: SectionSolver, boundaries: [CompositionalBoundary], section: Int, across: CGFloat, room: CGFloat) {
        (self.solver, self.boundaries, self.section, self.across, self.room) = (solver, boundaries, section, across, room)
    }

    private var vertical: Bool { solver.vertical }

    func isStart(_ item: CompositionalBoundary) -> Bool {
        vertical ? CompositionalAlignment.isTop(item.alignment) : CompositionalAlignment.isLeading(item.alignment)
    }
    func isEnd(_ item: CompositionalBoundary) -> Bool {
        vertical ? CompositionalAlignment.isBottom(item.alignment) : CompositionalAlignment.isTrailing(item.alignment)
    }
    private func length(_ size: CGSize) -> CGFloat { vertical ? size.height : size.width }
    private func offset(_ item: CompositionalBoundary) -> CGFloat { vertical ? item.offset.y : item.offset.x }

    /// Puts an item at a place along the scrolling direction; its alignment says where it is across.
    private mutating func put(_ item: CompositionalBoundary, size: CGSize, along: CGFloat) {
        let breadth = vertical ? size.width : size.height
        let before = vertical ? CompositionalAlignment.isLeading(item.alignment) : CompositionalAlignment.isTop(item.alignment)
        let after = vertical ? CompositionalAlignment.isTrailing(item.alignment) : CompositionalAlignment.isBottom(item.alignment)
        let side = across + (before ? 0 : after ? room - breadth : (room - breadth) / 2) + (vertical ? item.offset.x : item.offset.y)
        let origin = vertical ? CGPoint(x: side, y: along + offset(item)) : CGPoint(x: along + offset(item), y: side)
        let none = item.alignment == CompositionalAlignment.none
        let index = counts[item.kind, default: 0]
        counts[item.kind] = index + 1
        placed.append(CompositionalElement(kind: item.kind, item: nil, index: index,
                                           frame: none ? .zero : solver.snap(item.insets.inset(CGRect(origin: origin, size: size))),
                                           zIndex: item.zIndex + (item.pinToVisibleBounds ? 1_000_000_000 : 0),
                                           pinned: item.pinToVisibleBounds, alignment: item.alignment))
        if item.size.width.isEstimated || item.size.height.isEstimated { estimated.insert(item.kind) }
    }

    /// Places the items at the start that move the content, and answers where the content begins.
    ///
    /// QUIRK: each ends where the content begins, moved by its offset, and the section begins with the one that reaches furthest,
    /// counted without what its insets leave free at that side; those at the end are the same the other way round. Observed on
    /// Mac Catalyst 27.0 with one and two items, offsets either way and insets, pinned by boundariesWithOffsets and
    /// boundariesWithInsets.
    mutating func placeStarts(at start: CGFloat) -> CGFloat {
        let items = boundaries.filter { isStart($0) && $0.extendsBoundary }.map { ($0, solver.boundarySize($0, across: room, section: section)) }
        let depth = items.map { length($0.1) - (vertical ? $0.0.insets.top : $0.0.insets.leading) - offset($0.0) }.reduce(0, max)
        for (item, size) in items { put(item, size: size, along: start + depth - length(size)) }
        return start + depth
    }

    /// Places every other item, and answers where the whole ends.
    ///
    /// QUIRK: one at a side is in the middle of the content, which is made as long as it where it moves the content, and one
    /// without an alignment has no size; observed on Mac Catalyst 27.0 with every alignment in both scrolling directions, pinned
    /// by boundariesAtTheSides.
    mutating func placeOthers(from start: CGFloat, body: Range<CGFloat>) -> CGFloat {
        let sides = boundaries.filter { !isStart($0) && !isEnd($0) && $0.extendsBoundary && $0.alignment != CompositionalAlignment.none }
            .map { length(solver.boundarySize($0, across: room, section: section)) }
        let body = body.lowerBound..<max(body.upperBound, body.lowerBound + (sides.max() ?? 0))
        var end = body.upperBound
        for item in boundaries where isEnd(item) && item.extendsBoundary {
            let size = solver.boundarySize(item, across: room, section: section)
            put(item, size: size, along: body.upperBound)
            end = max(end, body.upperBound + length(size) - (vertical ? item.insets.bottom : item.insets.trailing) + offset(item))
        }
        for item in boundaries where !(item.extendsBoundary && (isStart(item) || isEnd(item))) {
            let size = solver.boundarySize(item, across: room, section: section), long = length(size)
            put(item, size: size, along: isEnd(item) ? body.upperBound - long : isStart(item) ? start
                : (body.lowerBound + body.upperBound - long) / 2)
        }
        placed.sort { ($0.frame.minY, $0.frame.minX) < ($1.frame.minY, $1.frame.minX) }
        return end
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

    /// A frame whose origin and size are whole pixels, each by itself, so that equal items stay equal.
    func snap(_ rect: CGRect) -> CGRect {
        CGRect(x: snap(rect.minX), y: snap(rect.minY), width: snap(rect.width), height: snap(rect.height))
    }

    /// The size of a group or an item, whose fractions of its container are cut down to whole pixels.
    ///
    /// QUIRK: three items of a third of 500 points are 166.5 points wide and stand at 0, 166.5 and 333, and a group a third
    /// of that width tall is 166.5 tall; lengths given in points are not cut. Observed with 44 layouts on Mac Catalyst 27.0
    /// (two pixels to a point), pinned by fractionsAreWholePixels.
    func wholePixels(_ size: CompositionalSize, in room: CGSize) -> CGSize {
        func length(_ dimension: CompositionalDimension) -> CGFloat {
            let length = dimension.resolved(in: room)
            switch dimension {
            case .fractionalWidth, .fractionalHeight: return floorToPixel(length + 0.0001)
            default: return length
            }
        }
        return CGSize(width: length(size.width), height: length(size.height))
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
        let insets = description.contentInsets, margins = description.margins, outer = description.boundaryMargins
        // The extent across the scrolling direction, and where it starts, of the section's content.
        let fullAcross = vertical ? container.width : container.height
        let contentAcrossStart = margins.start + (vertical ? insets.leading : insets.top)
        let contentAcross = max(0, fullAcross - margins.start - margins.end
                                - (vertical ? insets.leading + insets.trailing : insets.top + insets.bottom))
        let follow = description.supplementariesFollowContentInsets
        var edges = BoundaryPlacer(solver: self, boundaries: description.boundaries, section: section,
                                   across: follow ? contentAcrossStart : outer.start,
                                   room: follow ? contentAcross : max(0, fullAcross - outer.start - outer.end))
        func rect(along: CGFloat, across: CGFloat, size: CGSize) -> CGRect {
            vertical ? CGRect(x: across, y: along, width: size.width, height: size.height)
                     : CGRect(x: along, y: across, width: size.width, height: size.height)
        }
        func alongLength(_ size: CGSize) -> CGFloat { vertical ? size.height : size.width }
        func acrossLength(_ size: CGSize) -> CGFloat { vertical ? size.width : size.height }

        var along = edges.placeStarts(at: start + description.spaceBefore)
        let first = along
        let orthogonal = description.orthogonalScrolling != .none
        var groupBreadth: CGFloat = 0
        var groups: [SectionScrollRoom.Group] = []

        if count > 0 {
            along += vertical ? insets.top : insets.leading
            // QUIRK: the groups of a section that scrolls across are measured by the container, and not by what the
            // section's own insets leave of it; observed on Mac Catalyst 27.0 with groups of 0.4, 0.45 and 0.9 of the width and every
            // kind of scrolling, pinned by orthogonalGroupsTakeTheContainersWidth.
            let room = orthogonal ? max(0, fullAcross - margins.start - margins.end) : contentAcross
            let contentRoom = vertical ? CGSize(width: room, height: container.height) : CGSize(width: container.width, height: room)
            var cursor = 0
            var groupAlong = along
            var groupAcross = contentAcrossStart
            var deepest: CGFloat = 0
            var first = true
            while cursor < count {
                let before = cursor
                let groupSize = wholePixels(description.group.size, in: contentRoom)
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
                groupBreadth = max(groupBreadth, acrossLength(frame.size))
                let length = cursor >= count && outcome.partial
                    ? partialLength(of: description.group, size: groupSize, frame: frame, from: before, section: section, reached: sink)
                    : alongLength(frame.size)
                if orthogonal {
                    groups.append(SectionScrollRoom.Group(start: groupAcross, end: groupAcross + acrossLength(frame.size)))
                    groupAcross += acrossLength(frame.size)
                    deepest = max(deepest, length)
                } else {
                    groupAlong += length
                }
            }
            if orthogonal {
                placed.scrollFrame = rect(along: along, across: contentAcrossStart, size: vertical ? CGSize(width: contentAcross, height: deepest)
                                                                                                   : CGSize(width: deepest, height: contentAcross))
                placed.scrollRoom = SectionScrollRoom(behavior: description.orthogonalScrolling, start: contentAcrossStart, length: contentAcross, groups: groups)
            }
            along = orthogonal ? along + deepest : groupAlong
            along += vertical ? insets.bottom : insets.trailing
        }

        let sectionEnd = edges.placeOthers(from: start, body: first..<max(first, along))
        placed.boundaries = edges.placed
        // The length across that the pinned items of the section keep to.
        let moved = description.boundaries.contains { $0.extendsBoundary && (edges.isStart($0) || edges.isEnd($0)) }
        if !moved, !orthogonal, groupBreadth > 0 { placed.pinnedRoom = groupBreadth }
        placed.estimatedBoundaries = edges.estimated
        placed.frame = vertical ? CGRect(x: 0, y: start, width: container.width, height: sectionEnd - start)
                                : CGRect(x: start, y: 0, width: sectionEnd - start, height: container.height)
        // QUIRK: what is behind a section keeps to the margins its boundary items are measured from; observed on Mac Catalyst 27.0
        // with the safe area, the layout margins and neither, pinned by sectionsInMargins.
        let behind = vertical
            ? CGRect(x: outer.start, y: start, width: max(0, fullAcross - outer.start - outer.end), height: sectionEnd - start)
            : CGRect(x: start, y: outer.start, width: sectionEnd - start, height: max(0, fullAcross - outer.start - outer.end))
        for decoration in description.decorations {
            let count = edges.counts[decoration.kind, default: 0]
            edges.counts[decoration.kind] = count + 1
            placed.decorations.append(CompositionalElement(kind: decoration.kind, item: nil, index: count,
                                                           frame: snap(decoration.insets.inset(behind)), zIndex: decoration.zIndex))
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
            let resolved = wholePixels(child.size, in: room(for: n))
            sizes = Array(repeating: rowGroup ? CGSize(width: each, height: resolved.height) : CGSize(width: resolved.width, height: each), count: n)
        } else if !node.subitems.isEmpty {
            func candidates(_ n: Int) -> [CompositionalNode] { (0..<n).map { node.subitems[$0 % node.subitems.count] } }
            func fits(_ n: Int) -> Bool {
                let space = room(for: n)
                var total = spacing * CGFloat(n - 1)
                // QUIRK: items of an estimated length are counted at the lengths found so far, so a row takes as many as fit it;
                // observed on Mac Catalyst 27.0 with cells of growing widths, pinned by compositionalRowsOfMeasuredWidths.
                for (index, child) in candidates(n).enumerated() {
                    let guess = wholePixels(child.size, in: space)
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
            sizes = children.map { wholePixels($0.size, in: space) }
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
