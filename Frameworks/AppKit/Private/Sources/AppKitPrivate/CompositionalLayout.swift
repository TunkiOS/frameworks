import Foundation

// A layout built from parts: each section repeats a group, a group places
// items or smaller groups side by side, down a column or where a function
// says, and every size is given against the container it sits in. This file
// works out the frames; the classes that describe the parts live in AppKit.

/// A length given absolutely, as a share of the container's width or
/// height, or as an estimate taken at face value.
public enum CompositionalDimension: Equatable {
    /// A share of the container's width.
    case fractionalWidth(Double)
    /// A share of the container's height.
    case fractionalHeight(Double)
    /// A number of points.
    case absolute(Double)
    /// A number of points the content may change; used as given.
    case estimated(Double)

    /// The length in a container of a size.
    public func resolve(in container: LayoutSize) -> Double {
        switch self {
        case .fractionalWidth(let share): return share * container.width
        case .fractionalHeight(let share): return share * container.height
        case .absolute(let value), .estimated(let value): return value
        }
    }

    /// The number the dimension was made with.
    public var value: Double {
        switch self {
        case .fractionalWidth(let v), .fractionalHeight(let v), .absolute(let v), .estimated(let v): return v
        }
    }
}

/// A width and a height, each given as a dimension.
public struct CompositionalSize: Equatable {
    /// The width.
    public var width: CompositionalDimension
    /// The height.
    public var height: CompositionalDimension

    /// Makes a size.
    public init(width: CompositionalDimension, height: CompositionalDimension) {
        self.width = width
        self.height = height
    }

    /// The size in a container.
    public func resolve(in container: LayoutSize) -> LayoutSize {
        LayoutSize(width: width.resolve(in: container), height: height.resolve(in: container))
    }
}

/// Space between parts: exactly so much, or at least so much and more when there is room.
public enum CompositionalSpacing: Equatable {
    /// Exactly this much.
    case fixed(Double)
    /// At least this much; leftover room is shared out.
    case flexible(Double)

    /// The least space.
    public var value: Double {
        switch self {
        case .fixed(let v), .flexible(let v): return v
        }
    }
}

/// Insets measured from the leading and trailing edges rather than the left and right.
public struct DirectionalInsets: Equatable {
    /// From the top.
    public var top: Double
    /// From the leading edge.
    public var leading: Double
    /// From the bottom.
    public var bottom: Double
    /// From the trailing edge.
    public var trailing: Double

    /// Makes insets.
    public init(top: Double = 0, leading: Double = 0, bottom: Double = 0, trailing: Double = 0) {
        self.top = top
        self.leading = leading
        self.bottom = bottom
        self.trailing = trailing
    }

    /// No insets.
    public static let zero = DirectionalInsets()
}

/// Edges named by direction: the bits of a directional rectangle edge set.
public struct DirectionalEdges: OptionSet, Equatable {
    /// The raw bits.
    public let rawValue: UInt
    /// Makes edges from bits.
    public init(rawValue: UInt) { self.rawValue = rawValue }
    /// The top edge.
    public static let top = DirectionalEdges(rawValue: 1)
    /// The leading edge.
    public static let leading = DirectionalEdges(rawValue: 2)
    /// The bottom edge.
    public static let bottom = DirectionalEdges(rawValue: 4)
    /// The trailing edge.
    public static let trailing = DirectionalEdges(rawValue: 8)
}

/// A point on a rectangle, named by its edges, moved by an offset in points or as a share of the rectangle's size.
public struct CompositionalAnchor: Equatable {
    /// The edges the point lies on; with neither edge of an axis, the middle of it.
    public var edges: DirectionalEdges
    /// How far the point is moved.
    public var offset: (x: Double, y: Double)
    /// Whether the offset is a share of the anchored rectangle's size.
    public var fractional: Bool

    /// Makes an anchor.
    public init(edges: DirectionalEdges, offset: (x: Double, y: Double) = (0, 0), fractional: Bool = false) {
        self.edges = edges
        self.offset = offset
        self.fractional = fractional
    }

    /// Whether two anchors are the same.
    public static func == (a: CompositionalAnchor, b: CompositionalAnchor) -> Bool {
        a.edges == b.edges && a.offset.x == b.offset.x && a.offset.y == b.offset.y && a.fractional == b.fractional
    }

    /// The anchored point of a rectangle.
    func point(in rect: LayoutRect) -> (x: Double, y: Double) {
        let x = edges.contains(.leading) ? rect.minX : edges.contains(.trailing) ? rect.maxX : rect.midX
        let y = edges.contains(.top) ? rect.minY : edges.contains(.bottom) ? rect.maxY : rect.midY
        return (x, y)
    }
}

/// A view fastened to an item, such as a badge.
public struct CompositionalSupplementary: Equatable {
    /// Its size, against the item's.
    public var size: CompositionalSize
    /// The kind of view.
    public var kind: String
    /// The point of the item it is fastened to.
    public var containerAnchor: CompositionalAnchor
    /// The point of its own that meets the item's; nil for the same edges as the item's point.
    public var itemAnchor: CompositionalAnchor?
    /// Its order front to back.
    public var zIndex: Int

    /// Makes a supplementary view.
    public init(size: CompositionalSize, kind: String, containerAnchor: CompositionalAnchor, itemAnchor: CompositionalAnchor? = nil, zIndex: Int = 1) {
        self.size = size
        self.kind = kind
        self.containerAnchor = containerAnchor
        self.itemAnchor = itemAnchor
        self.zIndex = zIndex
    }

    /// Its frame on an item's frame.
    public func frame(on item: LayoutRect) -> LayoutRect {
        let own = size.resolve(in: item.size)
        let target = containerAnchor.point(in: item)
        let anchor = itemAnchor ?? CompositionalAnchor(edges: containerAnchor.edges)
        let probe = LayoutRect(x: 0, y: 0, width: own.width, height: own.height)
        let local = anchor.point(in: probe)
        var x = target.x - local.x
        var y = target.y - local.y
        for a in [containerAnchor] + (itemAnchor.map { [$0] } ?? []) {
            x += a.fractional ? a.offset.x * own.width : a.offset.x
            y += a.fractional ? a.offset.y * own.height : a.offset.y
        }
        return LayoutRect(x: x, y: y, width: own.width, height: own.height)
    }
}

/// A header, footer or other view along an edge of a section or of the whole layout.
public struct CompositionalBoundary: Equatable {
    /// Where along the edges it sits, as a rectangle alignment: 1 top, 2 top-leading, 3 leading, 4 bottom-leading, 5 bottom, 6 bottom-trailing, 7 trailing, 8 top-trailing.
    public var alignment: Int
    /// Its size, against the section's.
    public var size: CompositionalSize
    /// The kind of view.
    public var kind: String
    /// How far it is moved, in points.
    public var offset: (x: Double, y: Double)
    /// Whether it makes the section longer rather than overlapping it.
    public var extendsBoundary: Bool
    /// Its order front to back.
    public var zIndex: Int

    /// Makes a boundary view.
    public init(alignment: Int, size: CompositionalSize, kind: String, offset: (x: Double, y: Double) = (0, 0), extendsBoundary: Bool = true, zIndex: Int = 1) {
        self.alignment = alignment
        self.size = size
        self.kind = kind
        self.offset = offset
        self.extendsBoundary = extendsBoundary
        self.zIndex = zIndex
    }

    /// Whether two boundary views are the same.
    public static func == (a: CompositionalBoundary, b: CompositionalBoundary) -> Bool {
        a.alignment == b.alignment && a.size == b.size && a.kind == b.kind && a.offset.x == b.offset.x
            && a.offset.y == b.offset.y && a.extendsBoundary == b.extendsBoundary && a.zIndex == b.zIndex
    }

    /// Whether it sits before the content along the scrolling axis.
    func leads(horizontal: Bool) -> Bool { horizontal ? [2, 3, 4].contains(alignment) : [1, 2, 8].contains(alignment) }
    /// Whether it sits after the content along the scrolling axis.
    func trails(horizontal: Bool) -> Bool { horizontal ? [6, 7, 8].contains(alignment) : [4, 5, 6].contains(alignment) }
}

/// One item: its size against its group's, the space inside it and the space around it.
public struct CompositionalItem: Equatable {
    /// Its size.
    public var size: CompositionalSize
    /// Space inside its slot that the item does not cover.
    public var contentInsets = DirectionalInsets.zero
    /// Space kept around its slot, leading, top, trailing and bottom; nil sides keep none.
    public var edgeSpacing: [CompositionalSpacing?] = [nil, nil, nil, nil]
    /// Views fastened to it.
    public var supplementaries: [CompositionalSupplementary] = []

    /// Makes an item.
    public init(size: CompositionalSize) { self.size = size }

    /// The space before it on each axis and in all along each axis.
    var outsets: (leading: Double, top: Double, trailing: Double, bottom: Double) {
        (edgeSpacing[0]?.value ?? 0, edgeSpacing[1]?.value ?? 0, edgeSpacing[2]?.value ?? 0, edgeSpacing[3]?.value ?? 0)
    }
}

/// How a group places what is in it.
public enum CompositionalGroupKind: Equatable {
    /// Side by side, leading to trailing.
    case horizontal
    /// One below the other.
    case vertical
    /// Where a function of the group's size says.
    case custom
}

/// A custom group's frame for one item, in the group's coordinates, with its order front to back.
public struct CompositionalCustomFrame: Equatable {
    /// The frame.
    public var frame: LayoutRect
    /// The order front to back.
    public var zIndex: Int

    /// Makes a frame.
    public init(frame: LayoutRect, zIndex: Int = 0) {
        self.frame = frame
        self.zIndex = zIndex
    }
}

/// An item or a group of them.
public indirect enum CompositionalElement {
    /// A single item.
    case item(CompositionalItem)
    /// A group of elements.
    case group(CompositionalGroup)

    /// The element's own item settings.
    var item: CompositionalItem {
        switch self {
        case .item(let item): return item
        case .group(let group): return group.item
        }
    }
}

/// A group: elements placed across, down, or by a function, repeated or counted.
public struct CompositionalGroup {
    /// The group's own size, insets and spacing.
    public var item: CompositionalItem
    /// How it places its elements.
    public var kind: CompositionalGroupKind
    /// What it places, in turn.
    public var subitems: [CompositionalElement]
    /// When set, the first element exactly this many times, sharing the group's length.
    public var count: Int?
    /// The space between elements.
    public var interItemSpacing: CompositionalSpacing?
    /// For a custom group, the frames for a group of a size.
    public var customFrames: ((LayoutSize) -> [CompositionalCustomFrame])?

    /// Makes a group.
    public init(item: CompositionalItem, kind: CompositionalGroupKind, subitems: [CompositionalElement], count: Int? = nil,
                interItemSpacing: CompositionalSpacing? = nil, customFrames: ((LayoutSize) -> [CompositionalCustomFrame])? = nil) {
        self.item = item
        self.kind = kind
        self.subitems = subitems
        self.count = count
        self.interItemSpacing = interItemSpacing
        self.customFrames = customFrames
    }
}

/// A section: a group repeated until the section's items are placed.
public struct CompositionalSection {
    /// The repeated group.
    public var group: CompositionalGroup
    /// Space inside the section's edges.
    public var contentInsets = DirectionalInsets.zero
    /// The space between groups.
    public var interGroupSpacing = 0.0
    /// Whether the groups run across the scrolling axis in one line.
    public var orthogonal = false
    /// Headers, footers and other views along its edges.
    public var boundaries: [CompositionalBoundary] = []
    /// Whether the boundary views keep inside the content insets across the scrolling axis.
    public var supplementariesFollowContentInsets = true
    /// Background views behind the section: their kind, order and insets.
    public var decorations: [(kind: String, zIndex: Int, insets: DirectionalInsets)] = []

    /// Makes a section.
    public init(group: CompositionalGroup) { self.group = group }
}

/// A frame of one element the layout placed.
public struct CompositionalFrame: Equatable {
    /// The frame.
    public var rect: LayoutRect
    /// The order front to back.
    public var zIndex: Int

    /// Makes a frame.
    public init(rect: LayoutRect, zIndex: Int) {
        self.rect = rect
        self.zIndex = zIndex
    }
}

/// What a compositional layout worked out.
public struct CompositionalFrames: Equatable {
    /// Each section's items.
    public var items: [[CompositionalFrame]] = []
    /// Supplementary views by kind, then by section and index.
    public var supplementaries: [String: [[Int]: CompositionalFrame]] = [:]
    /// Decoration views by kind, then by section and index.
    public var decorations: [String: [[Int]: CompositionalFrame]] = [:]
    /// Each section's frame, boundary views included.
    public var sections: [LayoutRect] = []
    /// The size of all the content.
    public var contentSize = LayoutSize.zero

    /// Makes empty frames.
    public init() {}
}

/// Works out the frames of a compositional layout.
public struct CompositionalLayoutModel {
    /// Whether the content scrolls sideways rather than down.
    public var horizontal = false
    /// The space between sections.
    public var interSectionSpacing = 0.0
    /// Views along the edges of the whole layout.
    public var boundaries: [CompositionalBoundary] = []

    /// Makes a model with the defaults of a new configuration: scrolling down, no spacing.
    public init() {}

    /// The frames for sections of the counts given, in a container of a size; `section` gives each section's description.
    public func layout(counts: [Int], container: LayoutSize, section: (Int) -> CompositionalSection) -> CompositionalFrames {
        var frames = CompositionalFrames()
        var cursor = 0.0
        let outer = boundaries.filter { $0.leads(horizontal: horizontal) }
        for boundary in outer {
            let size = boundary.size.resolve(in: container)
            let rect = horizontal ? LayoutRect(x: cursor, y: 0, width: size.width, height: size.height)
                : LayoutRect(x: 0, y: cursor, width: size.width, height: size.height)
            frames.supplementaries[boundary.kind, default: [:]][[0]] = CompositionalFrame(rect: offset(rect, boundary.offset), zIndex: boundary.zIndex)
            if boundary.extendsBoundary { cursor += horizontal ? size.width : size.height }
        }
        for (index, count) in counts.enumerated() {
            if index > 0 { cursor += interSectionSpacing }
            let placed = layOut(section: section(index), index: index, count: count, start: cursor, container: container, into: &frames)
            cursor = placed
        }
        for boundary in boundaries where boundary.trails(horizontal: horizontal) {
            let size = boundary.size.resolve(in: container)
            let rect = horizontal ? LayoutRect(x: cursor, y: 0, width: size.width, height: size.height)
                : LayoutRect(x: 0, y: cursor, width: size.width, height: size.height)
            frames.supplementaries[boundary.kind, default: [:]][[0]] = CompositionalFrame(rect: offset(rect, boundary.offset), zIndex: boundary.zIndex)
            if boundary.extendsBoundary { cursor += horizontal ? size.width : size.height }
        }
        frames.contentSize = horizontal ? LayoutSize(width: cursor, height: container.height) : LayoutSize(width: container.width, height: cursor)
        return frames
    }

    /// Places one section from `start` along the scrolling axis; gives where it ends.
    ///
    /// QUIRK: boundary views sit outside the section's content insets along the scrolling axis, the background decoration covers the whole section across the full width, and when a section has decorations its items are ordered one above them; observed on macOS 27.0.1 through NSCollectionViewCompositionalLayout, pinned by CompositionalLayoutTests.
    func layOut(section: CompositionalSection, index: Int, count: Int, start: Double, container: LayoutSize, into frames: inout CompositionalFrames) -> Double {
        let insets = section.contentInsets
        let across = horizontal ? container.height : container.width
        let content = horizontal
            ? LayoutSize(width: container.width - insets.leading - insets.trailing, height: container.height - insets.top - insets.bottom)
            : LayoutSize(width: container.width - insets.leading - insets.trailing, height: container.height - insets.top - insets.bottom)
        var cursor = start
        let follow = section.supplementariesFollowContentInsets
        func boundaryRect(_ boundary: CompositionalBoundary) -> LayoutRect {
            let room = horizontal
                ? LayoutSize(width: container.width, height: follow ? content.height : container.height)
                : LayoutSize(width: follow ? content.width : container.width, height: container.height)
            let size = boundary.size.resolve(in: room)
            if horizontal {
                return LayoutRect(x: cursor, y: follow ? insets.top : 0, width: size.width, height: size.height)
            }
            return LayoutRect(x: follow ? insets.leading : 0, y: cursor, width: size.width, height: size.height)
        }
        for boundary in section.boundaries where boundary.leads(horizontal: horizontal) {
            let rect = boundaryRect(boundary)
            frames.supplementaries[boundary.kind, default: [:]][[index, 0]] = CompositionalFrame(rect: offset(rect, boundary.offset), zIndex: boundary.zIndex)
            if boundary.extendsBoundary { cursor += horizontal ? rect.width : rect.height }
        }
        cursor += horizontal ? insets.leading : insets.top
        let itemZ = section.decorations.isEmpty ? 0 : 1
        var items: [CompositionalFrame] = []
        var remaining = count
        var lineStart = horizontal ? insets.top : insets.leading
        var lineLength = 0.0
        var first = true
        while remaining > 0 {
            let size = section.group.item.size.resolve(in: content)
            let origin: (Double, Double)
            if section.orthogonal {
                if !first { lineStart += section.interGroupSpacing }
                origin = horizontal ? (cursor, lineStart) : (lineStart, cursor)
            } else {
                if !first { cursor += section.interGroupSpacing }
                origin = horizontal ? (cursor, insets.top) : (insets.leading, cursor)
            }
            let slot = LayoutRect(x: origin.0, y: origin.1, width: size.width, height: size.height)
            var placed: [CompositionalFrame] = []
            place(.group(section.group), in: slot, remaining: remaining, z: itemZ, into: &placed)
            if placed.isEmpty { break }
            items += placed
            remaining -= placed.count
            if section.orthogonal {
                lineStart += horizontal ? size.height : size.width
                lineLength = max(lineLength, horizontal ? size.width : size.height)
            } else {
                cursor += groupLength(section.group, in: slot, placed: placed)
            }
            first = false
        }
        if section.orthogonal { cursor += lineLength }
        cursor += horizontal ? insets.trailing : insets.bottom
        for boundary in section.boundaries where boundary.trails(horizontal: horizontal) {
            let rect = boundaryRect(boundary)
            frames.supplementaries[boundary.kind, default: [:]][[index, 0]] = CompositionalFrame(rect: offset(rect, boundary.offset), zIndex: boundary.zIndex)
            if boundary.extendsBoundary { cursor += horizontal ? rect.width : rect.height }
        }
        let sectionRect = horizontal ? LayoutRect(x: start, y: 0, width: cursor - start, height: across)
            : LayoutRect(x: 0, y: start, width: across, height: cursor - start)
        for (offsetIndex, decoration) in section.decorations.enumerated() {
            let d = decoration.insets
            let rect = LayoutRect(x: sectionRect.x + d.leading, y: sectionRect.y + d.top,
                                  width: sectionRect.width - d.leading - d.trailing, height: sectionRect.height - d.top - d.bottom)
            frames.decorations[decoration.kind, default: [:]][[index, offsetIndex]] = CompositionalFrame(rect: rect, zIndex: decoration.zIndex)
        }
        for (itemIndex, frame) in items.enumerated() {
            for supplementary in elementSupplementaries(at: itemIndex, in: section.group) {
                frames.supplementaries[supplementary.kind, default: [:]][[index, itemIndex]] = CompositionalFrame(rect: supplementary.frame(on: frame.rect), zIndex: supplementary.zIndex)
            }
        }
        frames.items.append(items)
        frames.sections.append(sectionRect)
        return cursor
    }

    /// How far a group placed in a slot reaches along the scrolling axis.
    ///
    /// QUIRK: a group of estimated length takes the length of what it holds, edge spacing
    /// included; a custom group holding fewer items than it has frames gives up the length
    /// by which its unused frames reach past its used ones; observed on macOS 27.0.1
    /// through NSCollectionViewCompositionalLayout, pinned by CollectionLayoutTests.
    func groupLength(_ group: CompositionalGroup, in slot: LayoutRect, placed: [CompositionalFrame]) -> Double {
        let length = horizontal ? slot.width : slot.height
        func reach(_ rect: LayoutRect) -> Double { horizontal ? rect.x + rect.width - slot.x : rect.y + rect.height - slot.y }
        if case .estimated = horizontal ? group.item.size.width : group.item.size.height {
            return placed.map { reach($0.rect) }.max() ?? length
        }
        let insets = group.item.contentInsets
        let inner = LayoutSize(width: slot.width - insets.leading - insets.trailing, height: slot.height - insets.top - insets.bottom)
        guard group.kind == .custom, let customs = group.customFrames?(inner), placed.count < customs.count else { return length }
        func far(_ frames: ArraySlice<CompositionalCustomFrame>) -> Double {
            frames.map { horizontal ? $0.frame.x + $0.frame.width : $0.frame.y + $0.frame.height }.max() ?? 0
        }
        return length - far(customs[...]) + far(customs.prefix(placed.count))
    }

    /// The views fastened to the item placed at a position of a group's repeated pattern.
    func elementSupplementaries(at position: Int, in group: CompositionalGroup) -> [CompositionalSupplementary] {
        let leaves = leafItems(of: .group(group))
        guard !leaves.isEmpty else { return [] }
        return leaves[position % leaves.count].supplementaries
    }

    /// The items of an element, in order, a counted or repeated group giving its first element's.
    func leafItems(of element: CompositionalElement) -> [CompositionalItem] {
        switch element {
        case .item(let item): return [item]
        case .group(let group):
            if let count = group.count, let first = group.subitems.first { return Array(repeating: leafItems(of: first), count: max(count, 1)).flatMap { $0 } }
            return group.subitems.flatMap(leafItems(of:))
        }
    }

    /// Places an element in its slot, at most `remaining` items; adds their frames.
    func place(_ element: CompositionalElement, in slot: LayoutRect, remaining: Int, z: Int, into placed: inout [CompositionalFrame]) {
        guard remaining > 0 else { return }
        switch element {
        case .item(let item):
            let i = item.contentInsets
            placed.append(CompositionalFrame(rect: LayoutRect(x: slot.x + i.leading, y: slot.y + i.top,
                                                              width: slot.width - i.leading - i.trailing,
                                                              height: slot.height - i.top - i.bottom), zIndex: z))
        case .group(let group):
            let inner = LayoutRect(x: slot.x + group.item.contentInsets.leading, y: slot.y + group.item.contentInsets.top,
                                   width: slot.width - group.item.contentInsets.leading - group.item.contentInsets.trailing,
                                   height: slot.height - group.item.contentInsets.top - group.item.contentInsets.bottom)
            switch group.kind {
            case .custom:
                let customs = group.customFrames?(inner.size) ?? []
                for custom in customs.prefix(remaining) {
                    placed.append(CompositionalFrame(rect: LayoutRect(x: inner.x + custom.frame.x, y: inner.y + custom.frame.y,
                                                                      width: custom.frame.width, height: custom.frame.height), zIndex: custom.zIndex))
                }
            case .horizontal, .vertical:
                line(group, in: inner, remaining: remaining, z: z, into: &placed)
            }
        }
    }

    /// Places a group's elements along its axis: a counted group shares the length; otherwise the elements in turn while they fit, with flexible spacing sharing out what is left.
    func line(_ group: CompositionalGroup, in slot: LayoutRect, remaining: Int, z: Int, into placed: inout [CompositionalFrame]) {
        let across = group.kind == .horizontal
        let length = across ? slot.width : slot.height
        let spacing = group.interItemSpacing?.value ?? 0
        var slots: [(element: CompositionalElement, rect: LayoutRect)] = []
        if let count = group.count, let first = group.subitems.first {
            let n = max(count, 1)
            let each = (length - spacing * Double(n - 1)) / Double(n)
            let size = first.item.size.resolve(in: slot.size)
            for k in 0..<n {
                let at = Double(k) * (each + spacing)
                slots.append((first, across ? LayoutRect(x: slot.x + at, y: slot.y, width: each, height: size.height)
                                            : LayoutRect(x: slot.x, y: slot.y + at, width: size.width, height: each)))
            }
        } else if !group.subitems.isEmpty {
            var used = 0.0
            var leaves = 0
            var index = 0
            // A line with flexible spacing is spread as if full, so that a short last line lines up with the others.
            let spread: Bool
            if case .flexible = group.interItemSpacing { spread = true } else { spread = false }
            while leaves < (spread ? Int.max : remaining) {
                let element = group.subitems[index % group.subitems.count]
                let size = element.item.size.resolve(in: slot.size)
                let out = element.item.outsets
                let before = across ? out.leading : out.top
                let after = across ? out.trailing : out.bottom
                let extent = across ? size.width : size.height
                let start = slots.isEmpty ? 0 : used + spacing
                if !slots.isEmpty, start + before + extent + after > length + 0.0001 { break }
                let at = start + before
                let cross = across ? out.top : out.leading
                slots.append((element, across ? LayoutRect(x: slot.x + at, y: slot.y + cross, width: size.width, height: size.height)
                                              : LayoutRect(x: slot.x + cross, y: slot.y + at, width: size.width, height: size.height)))
                used = at + extent + after
                leaves += leafItems(of: element).count
                index += 1
                if extent + before + after <= 0 { break }
            }
            if spread, slots.count > 1 {
                // QUIRK: the room left over is what the items' own lengths leave, so edge spacing
                // pushes the items past the end of the line; observed on macOS 27.0.1 through
                // NSCollectionViewCompositionalLayout, pinned by CollectionLayoutTests.
                let lengths = slots.reduce(0.0) { $0 + (across ? $1.rect.width : $1.rect.height) }
                let gap = max(spacing, (length - lengths) / Double(slots.count - 1))
                var at = 0.0
                for k in slots.indices {
                    let out = slots[k].element.item.outsets
                    let before = across ? out.leading : out.top
                    let after = across ? out.trailing : out.bottom
                    var rect = slots[k].rect
                    if across { rect.x = slot.x + at + before } else { rect.y = slot.y + at + before }
                    slots[k].rect = rect
                    at += before + (across ? rect.width : rect.height) + after + gap
                }
            }
        }
        for entry in slots {
            let left = remaining - placed.count
            guard left > 0 else { break }
            var inner: [CompositionalFrame] = []
            place(entry.element, in: entry.rect, remaining: left, z: z, into: &inner)
            placed += inner
        }
    }

    /// A rectangle moved by an offset.
    func offset(_ rect: LayoutRect, _ by: (x: Double, y: Double)) -> LayoutRect {
        LayoutRect(x: rect.x + by.x, y: rect.y + by.y, width: rect.width, height: rect.height)
    }
}
