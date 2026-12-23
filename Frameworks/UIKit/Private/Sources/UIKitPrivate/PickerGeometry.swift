/// Column widths, row placement and selection of a picker view.
public enum PickerGeometry {
    /// The space at each side of the columns.
    public static let margin = 9.0
    /// The space between two columns.
    public static let spacing = 5.0
    /// A row's height unless the delegate gives one.
    public static let rowHeight = 32.0

    /// The width of each of a number of equal columns in a picker of a width, in whole points.
    /// QUIRK: in a 320 point picker one column is 302 wide, two are 148 and three 97, which is 9 points at each side and 5 between, rounded down; observed on Mac Catalyst 27.0, pinned by pickerGeometry.
    public static func columnWidth(totalWidth: Double, count: Int) -> Double {
        guard count > 0 else { return 0 }
        let room = totalWidth - 2 * margin - spacing * Double(count - 1)
        return max((room / Double(count)).rounded(.down), 0)
    }

    /// Where each column starts, given their widths, with the group centered in the picker.
    public static func columnOffsets(totalWidth: Double, widths: [Double]) -> [Double] {
        let total = widths.reduce(0, +) + spacing * Double(max(widths.count - 1, 0))
        var x = (totalWidth - total) / 2
        return widths.map { width in
            defer { x += width + spacing }
            return x
        }
    }

    /// The column under an x position, if any.
    public static func column(atX x: Double, offsets: [Double], widths: [Double]) -> Int? {
        zip(offsets, widths).enumerated().first { x >= $0.element.0 && x < $0.element.0 + $0.element.1 }?.offset
    }

    /// The row a tap lands on: rows sit above and below the selected one, centered in the picker's height.
    public static func row(atY y: Double, height: Double, rowHeight: Double, selected: Int, count: Int) -> Int? {
        guard count > 0, rowHeight > 0 else { return nil }
        let steps = ((y - height / 2) / rowHeight).rounded()
        let row = selected + Int(steps)
        return row >= 0 && row < count ? row : nil
    }

    // MARK: Wheels

    /// The space above the first row and below the last that lets either rest in the middle of a column
    /// of a height.
    public static func wheelInset(height: Double, rowHeight: Double) -> Double {
        max((height - rowHeight) / 2, 0)
    }

    /// The offset of a column's content that puts a row in the middle.
    public static func wheelOffset(row: Int, rowHeight: Double, inset: Double) -> Double {
        Double(row) * rowHeight - inset
    }

    /// The row nearest the middle at an offset, kept among the rows there are.
    public static func wheelRow(offset: Double, rowHeight: Double, inset: Double, count: Int) -> Int {
        guard count > 0, rowHeight > 0 else { return 0 }
        let row = Int(((offset + inset) / rowHeight).rounded())
        return min(max(row, 0), count - 1)
    }

    /// The offset a spinning column comes to rest at: the one that centers the row nearest where it was headed.
    public static func wheelRestingOffset(target: Double, rowHeight: Double, inset: Double, count: Int) -> Double {
        wheelOffset(row: wheelRow(offset: target, rowHeight: rowHeight, inset: inset, count: count), rowHeight: rowHeight, inset: inset)
    }

    /// The rows any part of which shows in a column of a height at an offset.
    /// QUIRK: with 40 point rows in a 216 point picker the delegate is asked for the selected row's view and
    /// three on each side; observed on Mac Catalyst 27.0, pinned by wheelRows and runPickerRowViewTests.
    public static func wheelRows(offset: Double, height: Double, rowHeight: Double, count: Int) -> Range<Int> {
        guard count > 0, rowHeight > 0, height > 0 else { return 0..<0 }
        let first = max(Int((offset / rowHeight).rounded(.down)), 0)
        let last = min(Int(((offset + height) / rowHeight).rounded(.up)), count)
        return first < last ? first..<last : 0..<0
    }
}
