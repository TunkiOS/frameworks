import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIPickerView {
    @nonobjc final let pickerRecord = PickerRecord()

    /// Reads the PickerView's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodePickerView(from: coder)
    }

    /// Writes the PickerView's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodePickerView(to: coder)
    }

    /// Makes a picker at a frame; one with no size gets the picker's own, 320 by 216 points.
    /// QUIRK: so does `init`, which asks for no size; observed on Mac Catalyst 27.0, pinned by runMadeViewTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: CGRect(origin: frame.origin, size: frame.size == .zero ? PickerRecord.size : frame.size))
        clipsToBounds = true
        backgroundColor = .clear
    }

    /// The size of a picker nobody gave a frame, whatever this one's frame is.
    /// QUIRK: 320 by 216 points for every size offered; observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
    @objc public override var intrinsicContentSize: CGSize { PickerRecord.size }
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { PickerRecord.size }

    /// The data source; the counts are asked for again when it changes.
    @objc weak var dataSource: (any UIPickerViewDataSource)? {
        get { pickerRecord.dataSource }
        set { pickerRecord.dataSource = newValue; pickerRecord.invalidate(); pickerRecord.reloadColumns(); setNeedsLayout() }
    }

    /// The delegate.
    @objc weak var delegate: (any UIPickerViewDelegate)? {
        get { pickerRecord.delegate }
        set { pickerRecord.delegate = newValue; pickerRecord.reloadColumns(); setNeedsLayout() }
    }

    /// The number of columns, asked of the data source once until reloaded.
    /// QUIRK: a picker with no data source has one column with no rows; observed on Mac Catalyst 27.0, pinned by runPickerViewTests.
    @objc var numberOfComponents: Int { pickerRecord.counts(of: self).count }

    /// The rows of a column.
    /// QUIRK: a column past the last raises NSRangeException; observed on Mac Catalyst 27.0, pinned by runPickerViewTests.
    @objc(numberOfRowsInComponent:) func numberOfRows(inComponent component: Int) -> Int {
        let counts = pickerRecord.counts(of: self)
        guard counts.indices.contains(component) else {
            PickerRecord.raiseRange(component, counts.count)
            return 0
        }
        return counts[component]
    }

    /// The size of a column's rows: the delegate's, or an equal share of the width and 32 high.
    /// QUIRK: rows are 32 points high unless the delegate says; observed on Mac Catalyst 27.0, pinned by runPickerViewTests.
    @objc(rowSizeForComponent:) func rowSize(forComponent component: Int) -> CGSize {
        CGSize(width: pickerRecord.width(of: component, in: self), height: pickerRecord.rowHeight(of: component, in: self))
    }

    /// The delegate's view of the selected row or one next to it; nil for other rows and rows shown by title.
    /// QUIRK: the delegate is asked for every row in sight, yet only the selected row and the one on each side
    /// are given back, and a picker whose delegate gives titles gives none; observed with 40 point rows on
    /// Mac Catalyst 27.0, pinned by runPickerRowViewTests.
    @objc(viewForRow:forComponent:) func view(forRow row: Int, forComponent component: Int) -> UIView? {
        guard pickerRecord.columnViews.indices.contains(component) else { return nil }
        return pickerRecord.columnViews[component].view(of: row)
    }

    /// Whether a bar marks the selected rows; kept.
    @objc var showsSelectionIndicator: Bool {
        get { pickerRecord.showsSelectionIndicator }
        set { pickerRecord.showsSelectionIndicator = newValue }
    }

    /// Asks the data source again for everything.
    @objc func reloadAllComponents() {
        pickerRecord.invalidate()
        pickerRecord.movesIntoRange = true
        pickerRecord.reloadColumns()
        setNeedsLayout()
    }

    /// Asks the data source again for a column's rows.
    @objc(reloadComponent:) func reloadComponent(_ component: Int) {
        if var counts = pickerRecord.cached, counts.indices.contains(component) {
            counts[component] = pickerRecord.dataSource?.pickerView(self, numberOfRowsInComponent: component) ?? 0
            pickerRecord.cached = counts
        }
        if pickerRecord.columnViews.indices.contains(component) { pickerRecord.columnViews[component].reload() }
        setNeedsLayout()
    }

    /// Selects a row; past the last row is ignored, and a negative row or a missing column raises.
    /// QUIRK: a row past the last is ignored, a negative row or a column past the last raises NSRangeException, and the delegate is not told; observed on Mac Catalyst 27.0, pinned by runPickerViewTests.
    @objc(selectRow:inComponent:animated:) func selectRow(_ row: Int, inComponent component: Int, animated: Bool) {
        let counts = pickerRecord.counts(of: self)
        guard counts.indices.contains(component), row >= 0 else {
            PickerRecord.raiseRange(row < 0 ? row : component, counts.count)
            return
        }
        guard row < counts[component] else { return }
        pickerRecord.selected[component] = row
        if pickerRecord.columnViews.indices.contains(component) {
            pickerRecord.columnViews[component].scroll(to: row, animated: animated && window != nil)
        }
        setNeedsLayout()
    }

    /// The selected row of a column; 0 until one is chosen, and kept when the rows shrink.
    /// QUIRK: the selection is kept when a reload leaves fewer rows; observed on Mac Catalyst 27.0, pinned by runPickerViewTests.
    @objc(selectedRowInComponent:) func selectedRow(inComponent component: Int) -> Int {
        guard component >= 0, component < pickerRecord.counts(of: self).count else { return -1 }
        return pickerRecord.selected[component] ?? 0
    }

    // MARK: Touches

    /// A tap on a row above or below the selection selects it and tells the delegate.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)
        let layout = pickerRecord.columns(in: self)
        guard let column = PickerGeometry.column(atX: Double(point.x - bounds.minX), offsets: layout.offsets, widths: layout.widths) else { return }
        let count = numberOfRows(inComponent: column)
        let selected = selectedRow(inComponent: column)
        guard let row = PickerGeometry.row(atY: Double(point.y - bounds.minY), height: Double(bounds.height),
                                           rowHeight: Double(pickerRecord.rowHeight(of: column, in: self)), selected: selected, count: count),
              row != selected else { return }
        pickerRecord.selected[column] = row
        if pickerRecord.columnViews.indices.contains(column) { pickerRecord.columnViews[column].scroll(to: row, animated: true) }
        delegate?.pickerView?(self, didSelectRow: row, inComponent: column)
    }

    // MARK: Layout and drawing

    /// Puts each column's wheel in place, at its selected row unless it is spinning.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        pickerRecord.layoutColumns(in: self)
    }

    /// The band behind the selected rows; the rows are the columns' views.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let band = CGRect(x: bounds.minX + CGFloat(PickerGeometry.margin), y: bounds.midY - 16,
                          width: bounds.width - CGFloat(2 * PickerGeometry.margin), height: 32)
        ControlDrawing.fill(band, radius: 8, color: ControlDrawing.track, in: ctx)
    }
}

/// A picker view's sources and selection.
final class PickerRecord {
    static let size = CGSize(width: 320, height: 216)

    weak var dataSource: (any UIPickerViewDataSource)?
    weak var delegate: (any UIPickerViewDelegate)?
    /// The rows of each column, as last asked.
    var cached: [Int]?
    var selected: [Int: Int] = [:]
    /// Whether the next layout moves selections past the end to the last row.
    var movesIntoRange = false
    var showsSelectionIndicator = false

    /// The wheel of each column, made at layout.
    var columnViews: [PickerColumn] = []

    /// Forgets the counts.
    func invalidate() { cached = nil }

    /// Drops the columns' row views, so the delegate is asked for them again.
    func reloadColumns() { for column in columnViews { column.reload() } }

    /// Makes or drops wheels to match the columns, and places each over its column.
    func layoutColumns(in picker: UIPickerView) {
        let layout = columns(in: picker)
        let count = counts(of: picker)
        // QUIRK: once every column is loaded again, the next layout selects the last row where there are fewer than before, and
        // leaves a column with none; observed on Mac Catalyst 27.0, pinned by runPickerReloadTests.
        if movesIntoRange {
            movesIntoRange = false
            for (column, row) in selected where count.indices.contains(column) && count[column] > 0 { selected[column] = min(row, count[column] - 1) }
        }
        while columnViews.count > layout.widths.count { columnViews.removeLast().scrollView.removeFromSuperview() }
        while columnViews.count < layout.widths.count {
            let column = PickerColumn(picker: picker, index: columnViews.count)
            columnViews.append(column)
            picker.addSubview(column.scrollView)
        }
        for (index, column) in columnViews.enumerated() {
            let frame = CGRect(x: picker.bounds.minX + CGFloat(layout.offsets[index]), y: picker.bounds.minY,
                               width: CGFloat(layout.widths[index]), height: picker.bounds.height)
            column.layout(frame: frame, count: count[index], rowHeight: rowHeight(of: index, in: picker),
                          selected: selected[index] ?? 0)
        }
    }

    /// The rows of each column, asking the data source if needed.
    func counts(of picker: UIPickerView) -> [Int] {
        if let cached { return cached }
        guard let dataSource else { return [0] }
        let columns = max(dataSource.numberOfComponents(in: picker), 0)
        let counts = (0..<columns).map { max(dataSource.pickerView(picker, numberOfRowsInComponent: $0), 0) }
        cached = counts
        return counts
    }

    /// A column's width.
    func width(of column: Int, in picker: UIPickerView) -> CGFloat {
        if let width = delegate?.pickerView?(picker, widthForComponent: column) { return width }
        return CGFloat(PickerGeometry.columnWidth(totalWidth: Double(picker.bounds.width), count: counts(of: picker).count))
    }

    /// A column's row height.
    func rowHeight(of column: Int, in picker: UIPickerView) -> CGFloat {
        delegate?.pickerView?(picker, rowHeightForComponent: column) ?? CGFloat(PickerGeometry.rowHeight)
    }

    /// The columns' widths and where they start.
    func columns(in picker: UIPickerView) -> (widths: [Double], offsets: [Double]) {
        let widths = counts(of: picker).indices.map { Double(width(of: $0, in: picker)) }
        return (widths, PickerGeometry.columnOffsets(totalWidth: Double(picker.bounds.width), widths: widths))
    }

    /// A row's title from the delegate.
    func title(row: Int, column: Int, in picker: UIPickerView) -> NSAttributedString? {
        if let attributed = delegate?.pickerView?(picker, attributedTitleForRow: row, forComponent: column) { return attributed }
        return delegate?.pickerView?(picker, titleForRow: row, forComponent: column).map { NSAttributedString(string: $0) }
    }

    /// Raises the range exception of an index past the columns.
    static func raiseRange(_ index: Int, _ count: Int) {
        NSException(name: .rangeException, reason: "UIPickerView: index \(index) beyond bounds [0 .. \(count - 1)]", userInfo: nil).raise()
    }
}
