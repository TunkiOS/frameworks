import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The lines a row of a table draws in its cell, over its first and last points.
///
/// QUIRK: which lines there are, and how far they go, were observed on Mac Catalyst 27.0 by laying out tables of
/// each style and reading the frames of the lines in their cells; pinned by `TableSeparatorsTests` and
/// runTableSeparatorTests.
public struct TableSeparators: Equatable, Sendable {
    /// How a line runs.
    public enum Line: Equatable, Sendable {
        /// There is no line.
        case none
        /// From edge to edge.
        case full
        /// Between the separator insets.
        case inset
    }

    public var top: Line
    public var bottom: Line

    public init(top: Line, bottom: Line) {
        self.top = top
        self.bottom = bottom
    }

    /// The lines of a row of a section.
    ///
    /// - A plain table draws an inset line under each row, but for the last one before a header or footer.
    /// - A grouped table also draws a line from edge to edge above each section's first row and below its last.
    /// - An inset grouped table draws lines between the rows of a section only.
    /// - Parameter endsWithView: whether a header or footer follows the section's rows.
    public static func of(row: Int, rows: Int, style: TableStyle, endsWithView: Bool) -> TableSeparators {
        let last = row == rows - 1
        switch style {
        case .plain: return TableSeparators(top: .none, bottom: last && endsWithView ? .none : .inset)
        case .grouped: return TableSeparators(top: row == 0 ? .full : .none, bottom: last ? .full : .inset)
        case .insetGrouped: return TableSeparators(top: .none, bottom: last ? .none : .inset)
        }
    }

    /// Where a line goes in a cell's bounds, at the top or the bottom, or nil for none.
    public static func frame(_ line: Line, atTop: Bool, in bounds: CGRect, leading: CGFloat, trailing: CGFloat) -> CGRect? {
        let y = atTop ? bounds.minY : bounds.maxY - TableMetrics.separatorHeight
        switch line {
        case .none: return nil
        case .full: return CGRect(x: bounds.minX, y: y, width: bounds.width, height: TableMetrics.separatorHeight)
        case .inset:
            return CGRect(x: bounds.minX + leading, y: y, width: max(0, bounds.width - leading - trailing), height: TableMetrics.separatorHeight)
        }
    }

    /// The left and right ends of a cell's inset separator, from its edges.
    ///
    /// - Parameters:
    ///   - given: the inset the cell or its table was given, or nil or negative to leave it automatic: 16 points at the left,
    ///     or the deepest of the margins there, or where the text after the image starts, and the cell's margin at the right.
    ///   - leadingMargins: the left margins an automatic inset is no smaller than: the table's and the content view's.
    ///   - leastLeading: the left of an automatic inset with no deeper margins.
    ///   - afterImage: where the text starts in a cell with an image, which only an automatic inset follows.
    ///   - fromMargins: whether a given inset is measured from the automatic one's margins, not the edges.
    public static func insets(given: (left: CGFloat, right: CGFloat)?, fromMargins: Bool, margins: (left: CGFloat, right: CGFloat),
                              leadingMargins: [CGFloat] = [], leastLeading: CGFloat = automaticLeading, afterImage: CGFloat? = nil)
        -> (left: CGFloat, right: CGFloat) {
        guard let given, given.left >= 0, given.right >= 0 else {
            return (afterImage ?? leadingMargins.reduce(leastLeading, max), margins.right)
        }
        return fromMargins ? (given.left + margins.left, given.right + margins.right) : given
    }

    /// Where an automatic separator, and the text of a cell in a table, starts.
    public static let automaticLeading: CGFloat = 16
}
