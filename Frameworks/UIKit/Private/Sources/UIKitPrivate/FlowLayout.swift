import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The measurements of one section of a flow layout.
public struct FlowSection: Equatable, Sendable {
    public var itemSizes: [CGSize]
    /// The section's insets, as top, left, bottom, right.
    public var inset: ContentInsets
    public var lineSpacing: CGFloat
    public var interitemSpacing: CGFloat
    public var headerSize: CGSize
    public var footerSize: CGSize

    public init(itemSizes: [CGSize], inset: ContentInsets = .zero, lineSpacing: CGFloat = 10, interitemSpacing: CGFloat = 10,
                headerSize: CGSize = .zero, footerSize: CGSize = .zero) {
        self.itemSizes = itemSizes
        self.inset = inset
        self.lineSpacing = lineSpacing
        self.interitemSpacing = interitemSpacing
        self.headerSize = headerSize
        self.footerSize = footerSize
    }
}

/// The frames of a flow layout: items in lines across the scrolling direction, a line ending when the
/// next item does not fit, with each section's header before it and footer after it.
///
/// QUIRK: how a line's items are spread was observed on Mac Catalyst 27.0 by laying out 330 and 320
/// point wide collection views with items of equal and mixed sizes and reading their frames: a full
/// line is justified to both edges; a line that holds one item centers it; the last line of a section,
/// when not full, starts at the leading edge with the spacing a full line of its first item's size
/// would have; items are centered across a line's depth. Pinned by `FlowLayoutTests`.
public struct FlowLayout: Equatable, Sendable {
    public var itemFrames: [[CGRect]] = []
    public var headerFrames: [CGRect] = []
    public var footerFrames: [CGRect] = []
    public var contentSize: CGSize = .zero

    public init() {}

    /// The same layout from right to left, across the width of the content.
    public var mirrored: FlowLayout {
        let width = contentSize.width
        func turned(_ rect: CGRect) -> CGRect { CGRect(x: width - rect.maxX, y: rect.minY, width: rect.width, height: rect.height) }
        var made = self
        made.itemFrames = itemFrames.map { $0.map(turned) }
        made.headerFrames = headerFrames.map(turned)
        made.footerFrames = footerFrames.map(turned)
        return made
    }

    /// Lays sections out in a view `breadth` points across the scrolling direction (its width when
    /// scrolling vertically).
    ///
    /// QUIRK: `margins` stay free beside the items of every section and before and after all of the sections, where the headers
    /// and footers go from side to side through them; observed on Mac Catalyst 27.0 with the safe area and the layout margins in
    /// both scrolling directions, pinned by `flowMargins`.
    public init(sections: [FlowSection], breadth: CGFloat, vertical: Bool, margins: ContentInsets = .zero) {
        var along: CGFloat = vertical ? margins.top : margins.left

        func rect(across: CGFloat, along: CGFloat, breadth: CGFloat, depth: CGFloat) -> CGRect {
            vertical ? CGRect(x: across, y: along, width: breadth, height: depth)
                     : CGRect(x: along, y: across, width: depth, height: breadth)
        }
        func breadthOf(_ size: CGSize) -> CGFloat { max(0, vertical ? size.width : size.height) }
        func depthOf(_ size: CGSize) -> CGFloat { max(0, vertical ? size.height : size.width) }

        for section in sections {
            let headerDepth = depthOf(section.headerSize)
            headerFrames.append(rect(across: 0, along: along, breadth: headerDepth > 0 ? breadth : 0, depth: headerDepth))
            along += headerDepth
            let inset = section.inset
            let (leading, trailing) = vertical ? (inset.left + margins.left, inset.right + margins.right)
                                               : (inset.top + margins.top, inset.bottom + margins.bottom)
            along += vertical ? inset.top : inset.left
            let room = breadth - leading - trailing
            let spacing = section.interitemSpacing

            // Break the items into lines.
            var lines: [[Int]] = []
            var current: [Int] = []
            var used: CGFloat = 0
            for (index, size) in section.itemSizes.enumerated() {
                let width = breadthOf(size)
                if !current.isEmpty && used + spacing + width > room {
                    lines.append(current)
                    current = []
                    used = 0
                }
                used += (current.isEmpty ? 0 : spacing) + width
                current.append(index)
            }
            if !current.isEmpty { lines.append(current) }

            var frames = Array(repeating: CGRect.zero, count: section.itemSizes.count)
            for (number, line) in lines.enumerated() {
                if number > 0 { along += section.lineSpacing }
                let sizes = line.map { section.itemSizes[$0] }
                let widths = sizes.map(breadthOf)
                let depth = sizes.map(depthOf).max() ?? 0
                let total = widths.reduce(0, +)
                var position = leading
                var gap: CGFloat = 0
                let isLast = number == lines.count - 1
                if isLast {
                    let first = widths[0]
                    let fit = first + spacing > 0 ? Int(((room + spacing) / (first + spacing)).rounded(.down)) : line.count
                    if fit <= 1 && line.count == 1 {
                        position = leading + (room - first) / 2
                    } else if fit > line.count {
                        gap = max(spacing, (room - CGFloat(fit) * first) / CGFloat(fit - 1))
                    } else if line.count > 1 {
                        gap = (room - total) / CGFloat(line.count - 1)
                    }
                } else if line.count == 1 {
                    position = leading + (room - total) / 2
                } else {
                    gap = (room - total) / CGFloat(line.count - 1)
                }
                for (offset, index) in line.enumerated() {
                    let itemDepth = depthOf(sizes[offset])
                    frames[index] = rect(across: position, along: along + (depth - itemDepth) / 2, breadth: widths[offset], depth: itemDepth)
                    position += widths[offset] + gap
                }
                along += depth
            }
            itemFrames.append(frames)
            along += vertical ? inset.bottom : inset.right
            let footerDepth = depthOf(section.footerSize)
            footerFrames.append(rect(across: 0, along: along, breadth: footerDepth > 0 ? breadth : 0, depth: footerDepth))
            along += footerDepth
        }
        along += vertical ? margins.bottom : margins.right
        contentSize = vertical ? CGSize(width: breadth, height: along) : CGSize(width: along, height: breadth)
    }

    /// Where a section's header goes to stay in view: at the visible top while its section is there, pushed out by
    /// the section's footer. Values are along the scrolling direction.
    ///
    /// QUIRK: observed with footers' on Mac Catalyst 27.0 by pinning both and reading their frames as the view
    /// scrolled; pinned by `FlowLayoutTests` and runCollectionSizingTests.
    public static func pinnedHeader(_ natural: CGFloat, depth: CGFloat, visibleStart: CGFloat, footerStart: CGFloat) -> CGFloat {
        max(natural, min(visibleStart, footerStart - depth))
    }

    /// Where a section's footer goes to stay in view: at the visible bottom, but not above the end of its header.
    public static func pinnedFooter(_ natural: CGFloat, depth: CGFloat, visibleEnd: CGFloat, headerEnd: CGFloat) -> CGFloat {
        min(natural, max(visibleEnd - depth, headerEnd))
    }

    /// The items whose frames meet a rectangle, in order, as section and item.
    public func items(in rect: CGRect) -> [RowPath] {
        var found: [RowPath] = []
        for (section, frames) in itemFrames.enumerated() {
            for (item, frame) in frames.enumerated() where frame.intersects(rect) {
                found.append(RowPath(section: section, row: item))
            }
        }
        return found
    }

    /// The item under a point.
    public func item(at point: CGPoint) -> RowPath? {
        for (section, frames) in itemFrames.enumerated() {
            if let item = frames.firstIndex(where: { $0.contains(point) }) { return RowPath(section: section, row: item) }
        }
        return nil
    }
}
