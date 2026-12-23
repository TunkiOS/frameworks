import UIKitPrivate
import Foundation
import CoreGraphics

/// One column of a picker view: a scroll view whose content is the column's rows, one row's height
/// apart, inset so that the first and last rows can rest in the middle. The rows that show are views:
/// the delegate's, or labels with its titles. Spinning is the scroll view's own dragging and coasting,
/// brought to rest on a row.
final class PickerColumn: NSObject, UIScrollViewDelegate {
    weak var picker: UIPickerView?
    let index: Int
    let scrollView = UIScrollView(frame: .zero)
    /// The cell of each row that shows, which holds the row's view.
    private var cells: [Int: UIView] = [:]
    /// The delegate's views of rows that went out of sight, for it to use again.
    private var reusable: [UIView] = []
    private var rowCount = 0
    private var rowHeight: CGFloat = CGFloat(PickerGeometry.rowHeight)
    private var inset: CGFloat = 0
    /// Set while the column moves itself, so its scrolling is not taken for the user's.
    private var placing = false

    init(picker: UIPickerView, index: Int) {
        self.picker = picker
        self.index = index
        super.init()
        scrollView.delegate = self
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.clipsToBounds = true
        scrollView.backgroundColor = nil
    }

    /// Whether the user is spinning the column or it is still coasting.
    var isMoving: Bool { scrollView.isDragging || scrollView.isDecelerating }

    /// Places the column and its content; a column at rest is put on its selected row.
    func layout(frame: CGRect, count: Int, rowHeight: CGFloat, selected: Int) {
        let resized = scrollView.frame != frame || count != rowCount || rowHeight != self.rowHeight
        rowCount = count
        self.rowHeight = rowHeight
        inset = CGFloat(PickerGeometry.wheelInset(height: Double(frame.height), rowHeight: Double(rowHeight)))
        placing = true
        scrollView.frame = frame
        scrollView.contentSize = CGSize(width: frame.width, height: CGFloat(count) * rowHeight)
        scrollView.contentInset = UIEdgeInsets(top: inset, left: 0, bottom: inset, right: 0)
        if !isMoving { scrollView.contentOffset = CGPoint(x: 0, y: offset(of: selected)) }
        placing = false
        if resized { for cell in cells.values { cell.frame.size = CGSize(width: frame.width, height: rowHeight) } }
        tile()
    }

    /// Moves the column to a row, easing there when animated.
    func scroll(to row: Int, animated: Bool) {
        placing = !animated
        scrollView.setContentOffset(CGPoint(x: 0, y: offset(of: row)), animated: animated)
        placing = false
        tile()
    }

    /// Drops every row's view, so the delegate is asked for them again.
    func reload() {
        for cell in cells.values { cell.removeFromSuperview() }
        cells.removeAll()
        reusable.removeAll()
        tile()
    }

    /// The delegate's view of a row next to the middle one or in it, when the delegate gives views.
    func view(of row: Int) -> UIView? {
        guard abs(row - centeredRow) <= 1, let cell = cells[row], !(cell is PickerTitleCell) else { return nil }
        return cell.subviews.first
    }

    /// The row in the middle of the column.
    var centeredRow: Int {
        PickerGeometry.wheelRow(offset: Double(scrollView.contentOffset.y), rowHeight: Double(rowHeight),
                                inset: Double(inset), count: rowCount)
    }

    private func offset(of row: Int) -> CGFloat {
        let kept = rowCount > 0 ? min(max(row, 0), rowCount - 1) : 0
        return CGFloat(PickerGeometry.wheelOffset(row: kept, rowHeight: Double(rowHeight), inset: Double(inset)))
    }

    /// Makes cells for the rows that came into sight and lets go of those that left it.
    private func tile() {
        guard let picker else { return }
        let rows = PickerGeometry.wheelRows(offset: Double(scrollView.contentOffset.y), height: Double(scrollView.bounds.height),
                                            rowHeight: Double(rowHeight), count: rowCount)
        for (row, cell) in cells where !rows.contains(row) {
            if !(cell is PickerTitleCell), let view = cell.subviews.first {
                view.removeFromSuperview()
                reusable.append(view)
            }
            cell.removeFromSuperview()
            cells[row] = nil
        }
        let width = scrollView.bounds.width
        let delegate = picker.delegate
        for row in rows where cells[row] == nil {
            let frame = CGRect(x: 0, y: CGFloat(row) * rowHeight, width: width, height: rowHeight)
            let cell: UIView
            if let delegate, delegate.responds(to: #selector(UIPickerViewDelegate.pickerView(_:viewForRow:forComponent:reusing:))) {
                cell = UIView(frame: frame)
                let reused = reusable.popLast()
                if let view = delegate.pickerView?(picker, viewForRow: row, forComponent: index, reusing: reused) {
                    view.frame = CGRect(x: 0, y: 0, width: width, height: rowHeight)
                    cell.addSubview(view)
                }
            } else {
                let title = PickerTitleCell(frame: frame)
                title.title = picker.pickerRecord.title(row: row, column: index, in: picker)
                cell = title
            }
            cells[row] = cell
            scrollView.addSubview(cell)
        }
        let centered = centeredRow
        for (row, cell) in cells {
            (cell as? PickerTitleCell)?.isCentered = row == centered
        }
    }

    // MARK: Scroll view delegate

    func scrollViewDidScroll(_ scrollView: UIScrollView) { tile() }

    /// A spin comes to rest with a row in the middle.
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint,
                                   targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        targetContentOffset.pointee.y = CGFloat(PickerGeometry.wheelRestingOffset(
            target: Double(targetContentOffset.pointee.y), rowHeight: Double(rowHeight), inset: Double(inset), count: rowCount))
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { settle() }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) { settle() }

    /// Once still, the middle row is chosen, and the delegate told when that is a change.
    private func settle() {
        guard !placing, let picker else { return }
        let row = centeredRow
        if scrollView.contentOffset.y != offset(of: row) { scroll(to: row, animated: true) }
        guard rowCount > 0, picker.pickerRecord.selected[index] ?? 0 != row else { return }
        picker.pickerRecord.selected[index] = row
        picker.delegate?.pickerView?(picker, didSelectRow: row, inComponent: index)
    }
}

/// A row shown by its title: the delegate's text, centered, gray away from the middle of the column.
final class PickerTitleCell: UIView {
    var title: NSAttributedString? { didSet { setNeedsDisplay() } }
    var isCentered = false { didSet { if isCentered != oldValue { setNeedsDisplay() } } }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        backgroundColor = nil
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let title, title.length > 0 else { return }
        let text = NSMutableAttributedString(attributedString: title)
        let whole = NSRange(location: 0, length: text.length)
        if text.attribute(.font, at: 0, effectiveRange: nil) == nil {
            text.addAttribute(.font, value: UIFont.systemFont(ofSize: 17), range: whole)
        }
        if !isCentered { text.addAttribute(.foregroundColor, value: ControlDrawing.secondary, range: whole) }
        let size = text.size()
        text.draw(at: CGPoint(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2))
    }
}
