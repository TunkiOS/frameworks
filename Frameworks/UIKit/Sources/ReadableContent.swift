import UIKitPrivate
import Foundation
import CoreGraphics

// The part of a view whose lines are short enough to read, and the tables whose rows keep to it.

extension UIView {
    /// The width of text that is easy to read at the view's text size.
    ///
    /// Documented to go with the text size. The system's is the same for every size on a Mac, where the text has one size;
    /// what an iPhone or iPad has for each could not be observed, so here it goes with the size of the body font.
    @nonobjc var readableWidth: ReadableWidth {
        ReadableWidth(bodySize: Double(UIFont.preferredFont(forTextStyle: .body, compatibleWith: traitCollection).pointSize))
    }

    /// The insets of the readable content guide from the bounds.
    @nonobjc var readableInsets: UIEdgeInsets {
        // The guide begins at a whole pixel.
        let insets = insetsOf(readableWidth.insets(margins: layoutInsets(effectiveMargins), width: Double(bounds.width))), scale = pixelsOfPoint
        let left = (insets.left * scale).rounded() / scale
        return UIEdgeInsets(top: insets.top, left: left, bottom: insets.bottom, right: insets.right + insets.left - left)
    }
}

extension UITableView {
    /// The margins that bring a table's rows to the readable width, in place of its own, or nil where they are not narrowed.
    ///
    /// QUIRK: they are the table's own margins as a program reads them too, the same at both sides beside the safe area, and
    /// those the program sets wait until the rows no longer follow; observed on Mac Catalyst 27.0, pinned by
    /// runTableReadableWidthTests.
    @nonobjc var readableSideMargin: CGFloat? {
        guard table.cellLayoutMarginsFollowReadableWidth else { return nil }
        let safe = safeAreaInsets
        return readableWidth.sideMargin(width: Double(bounds.width - safe.left - safe.right)).map { CGFloat($0) }
    }

    /// Whether the safe area leaves out something at both sides of the table.
    @nonobjc var isBetweenSafeAreas: Bool {
        let safe = safeAreaInsets
        return safe.left > 0 && safe.right > 0
    }

    /// The side margins of an inset grouped table's cells and of its titles, where its rows do not reach its sides.
    @nonobjc var rowSideMargin: CGFloat { TableMetrics.rowSideMargin(tableWidth: bounds.width, betweenSafeAreas: isBetweenSafeAreas) }

    /// The separator inset a program reads while none is set.
    ///
    /// QUIRK: its left is the table's side margin, 16 points or 20 in a table wider than 402, or its own margin where the rows
    /// begin if that is more, without the safe area at the left; the rows of an inset grouped table have their margin there
    /// whatever the table's is. The right is 0, though the line ends at the cell's margin. Observed on Mac Catalyst 27.0,
    /// pinned by runTableSafeAreaTests.
    @nonobjc var automaticSeparatorInset: UIEdgeInsets {
        guard table.style != .insetGrouped else { return UIEdgeInsets(top: 0, left: rowSideMargin, bottom: 0, right: 0) }
        let margins = layoutMargins, leading = runsRightToLeft ? margins.right : margins.left
        return UIEdgeInsets(top: 0, left: max(TableMetrics.sideMargin(width: bounds.width), leading - safeAreaInsets.left), bottom: 0, right: 0)
    }

    /// What a table that is not inset grouped keeps free at the sides of its content views.
    @nonobjc var contentSafeArea: TableLayout.RowMargins {
        guard table.insetsContentViewsToSafeArea, table.style != .insetGrouped else { return TableLayout.RowMargins() }
        let safe = safeAreaInsets
        return TableLayout.RowMargins(left: safe.left, right: safe.right)
    }

    /// The side margins an inset grouped table gives its headers and footers, before the safe area is added.
    ///
    /// QUIRK: they reach as far into the rows as the cells' margins do, but for rows that are narrowed to the readable width:
    /// those take the safe area off once more, so that a title is nearer to the side of the rows than their text, 8 points in
    /// at the least; observed on Mac Catalyst 27.0 with safe areas of 0 to 59 points, pinned by runTableReadableWidthTests.
    @nonobjc var insetHeaderMargins: TableLayout.RowMargins? {
        guard table.style == .insetGrouped else { return nil }
        let rows = rowMargins, side = rowSideMargin, safe = safeAreaInsets, times: CGFloat = readableSideMargin == nil ? 1 : 2
        return TableLayout.RowMargins(left: max(0, rows.left + side - safe.left * times), right: max(0, rows.right + side - safe.right * times))
    }

    /// The side margins of the titles in an inset grouped table's headers and footers, inside their content views.
    @nonobjc var titleMargins: TableLayout.RowMargins? {
        guard let own = insetHeaderMargins else { return nil }
        let rows = rowMargins, safe = safeAreaInsets
        return TableLayout.RowMargins(left: max(8, own.left + safe.left - rows.left), right: max(8, own.right + safe.right - rows.right))
    }
}
