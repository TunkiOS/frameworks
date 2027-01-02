import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where the accessories of a list cell go, and the content between them.
///
/// QUIRK: the slots and the spaces between them were observed on Mac Catalyst 27.0 by giving cells of a plain list
/// each accessory, while editing and not, and reading the frames; pinned by `ListCellLayoutTests` and
/// runListAccessoryTests.
public struct ListCellLayout: Equatable, Sendable {
    /// An accessory's own size, and the width of the slot it is centred in; 0 for its own width.
    public struct Accessory: Equatable, Sendable {
        public var size: CGSize
        public var slot: CGFloat

        public init(size: CGSize, slot: CGFloat) {
            self.size = size
            self.slot = slot
        }
    }

    /// The width of a slot of the standard dimension.
    public static let standardSlot: CGFloat = 24
    /// The space after a leading accessory before the next, and between trailing ones.
    public static let leadingSpacing: CGFloat = 16
    public static let trailingSpacing: CGFloat = 8

    public private(set) var content: CGRect
    /// The accessories' frames, in the order given.
    public private(set) var leading: [CGRect] = []
    public private(set) var trailing: [CGRect] = []
    /// The line before the last trailing accessory, when asked for.
    public private(set) var divider: CGRect?

    /// - Parameters:
    ///   - leading: the accessories from the leading edge in.
    ///   - trailing: the accessories before the trailing edge, that at the edge last.
    ///   - dividesLast: whether a line goes before the last trailing accessory.
    ///   - margin: the space between the cell's edge and the first accessory.
    ///   - trailingMargin: the space at the trailing edge, where it is another.
    ///   - indent: how far the content is moved in, and the leading accessories with it.
    ///   - safe: how far the safe area keeps everything from the leading and the trailing edge.
    public init(size: CGSize, leading: [Accessory], trailing: [Accessory], dividesLast: Bool = false, margin: CGFloat, trailingMargin: CGFloat? = nil,
                indent: CGFloat = 0, indentsAccessories: Bool = true, safe: (leading: CGFloat, trailing: CGFloat) = (0, 0)) {
        func frame(_ accessory: Accessory, in slot: ClosedRange<CGFloat>) -> CGRect {
            let y = (max(0, size.height - accessory.size.height) / 2 * 2).rounded(.up) / 2
            return CGRect(x: slot.lowerBound + (slot.upperBound - slot.lowerBound - accessory.size.width) / 2, y: y,
                          width: accessory.size.width, height: accessory.size.height)
        }
        func width(_ accessory: Accessory) -> CGFloat { accessory.slot > 0 ? accessory.slot : accessory.size.width }

        var start = safe.leading + (indentsAccessories ? indent : 0)
        for (index, accessory) in leading.enumerated() {
            start += index == 0 ? margin : Self.leadingSpacing
            let end = start + width(accessory)
            self.leading.append(frame(accessory, in: start...end))
            start = end
        }
        if !indentsAccessories { start += indent }

        var end = size.width - safe.trailing
        for (index, accessory) in trailing.reversed().enumerated() {
            end -= index == 0 ? (trailingMargin ?? margin) : Self.trailingSpacing
            let begin = end - width(accessory)
            self.trailing.insert(frame(accessory, in: begin...end), at: 0)
            end = begin
            if index == 0 && dividesLast {
                end -= Self.trailingSpacing + 1
                divider = CGRect(x: end, y: 0, width: 1, height: size.height)
            }
        }
        if dividesLast && trailing.count == 1 { end -= Self.trailingSpacing }
        content = CGRect(x: start, y: 0, width: max(0, end - start), height: size.height)
    }
}

/// The lines between the rows of a list section.
public enum ListSeparators {
    /// How a row's line starts: with the content, or at the row's edge.
    public enum Line: Equatable, Sendable {
        case none, inset, full
    }

    /// The lines over the top and bottom of a row.
    ///
    /// QUIRK: observed on Mac Catalyst 27.0 by laying out lists of each appearance and reading the lines' frames: a
    /// plain list has one under every row, a grouped one also lines from edge to edge around the section, an inset
    /// grouped or plain sidebar only between rows, and a sidebar none. A first row that is the header counts for none
    /// of them, and before a footer a plain list's last row has none. Pinned by `ListCellLayoutTests` and
    /// runListSeparatorTests.
    public static func of(row: Int, rows: Int, appearance: ListSectionMetrics.Appearance, startsWithHeader: Bool = false,
                          endsWithFooter: Bool = false) -> (top: Line, bottom: Line) {
        let start = startsWithHeader ? 1 : 0
        guard row >= start else { return (.none, .none) }
        let first = row == start, last = row == rows - 1
        switch appearance {
        case .plain: return (.none, last && endsWithFooter ? .none : .inset)
        case .grouped: return (first ? .full : .none, last ? .full : .inset)
        case .insetGrouped, .sidebarPlain: return (.none, last ? .none : .inset)
        case .sidebar: return (.none, .none)
        }
    }

    /// Where an inset line ends, before the row's trailing edge.
    public static let trailingInset: CGFloat = 16

    /// A line's frame over a row's first or last point.
    /// - Parameter insets: how far an inset line's ends are from the row's edges.
    public static func frame(_ line: Line, atTop: Bool, row: CGRect, insets: (leading: CGFloat, trailing: CGFloat)) -> CGRect? {
        let y = atTop ? row.minY : row.maxY - 1
        switch line {
        case .none: return nil
        case .full: return CGRect(x: row.minX, y: y, width: row.width, height: 1)
        case .inset: return CGRect(x: row.minX + insets.leading, y: y, width: max(0, row.width - insets.leading - insets.trailing), height: 1)
        }
    }
}
