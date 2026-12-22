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
}
