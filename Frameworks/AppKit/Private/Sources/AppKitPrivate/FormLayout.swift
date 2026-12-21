import Foundation

/// The widths of a form cell: a title, then the field.
public enum FormLayout {
    /// The space a title takes: its text and a margin.
    /// QUIRK: a form cell's title width is its title's text width plus 4; observed on macOS 27.0.1 with NSFormCell.titleWidth, pinned by MatrixTests.
    public static func titleWidth(textWidth: Double) -> Double { textWidth + 4 }

    /// The size of a form cell: the title, a margin and the value.
    /// QUIRK: a form cell is its title width plus 12 plus its value's text width across, and 21 high; observed on macOS 27.0.1 with NSFormCell.cellSize, pinned by MatrixTests.
    public static func cellSize(titleWidth: Double, valueWidth: Double) -> LayoutSize {
        LayoutSize(width: titleWidth + 12 + valueWidth, height: 21)
    }

    /// The part of a cell's frame the title is drawn in, from the left.
    public static func titleRect(in frame: LayoutRect, titleWidth: Double) -> LayoutRect {
        LayoutRect(x: frame.minX, y: frame.minY, width: min(titleWidth, frame.width), height: frame.height)
    }

    /// The part of a cell's frame the field takes, after the title and a gap.
    public static func fieldRect(in frame: LayoutRect, titleWidth: Double) -> LayoutRect {
        let start = min(frame.minX + titleWidth + 4, frame.maxX)
        return LayoutRect(x: start, y: frame.minY, width: frame.maxX - start, height: frame.height)
    }
}
