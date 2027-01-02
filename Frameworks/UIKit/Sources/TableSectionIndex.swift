import UIKitPrivate
import Foundation
import CoreGraphics

/// The section index titles down the side of a table where its lines end; a touch or drag on them scrolls to their sections.
final class TableIndexView: UIControl {
    /// QUIRK: the index is 30 points wide and as tall as the table, over its right side in every style, and the
    /// cells' content ends where it starts; observed on Mac Catalyst 27.0, pinned by runTableIndexTests.
    static let width: CGFloat = 30
    private static let font = UIFont.systemFont(ofSize: 11, weight: .semibold)

    weak var table: UITableView?
    let titles: [String]
    private var shown: Int?

    init(titles: [String], table: UITableView) {
        self.titles = titles
        self.table = table
        super.init(frame: .zero)
        isOpaque = false
        contentMode = .redraw
        updateBackground()
    }

    required init?(coder: NSCoder) { nil }

    private var indexLayout: SectionIndexLayout {
        SectionIndexLayout(titles: titles.count, height: bounds.height, lineHeight: Self.font.lineHeight.rounded(.up))
    }

    func updateBackground() {
        backgroundColor = (isTracking ? table?.table.sectionIndexTrackingBackgroundColor : nil) ?? table?.table.sectionIndexBackgroundColor
    }

    override func draw(_ rect: CGRect) {
        let color = table?.table.sectionIndexColor ?? tintColor ?? .systemBlue
        for line in indexLayout.lines {
            guard let title = line.title.map({ titles[$0] }), title != UITableView.indexSearch else {
                draw(line, color: color)
                continue
            }
            let attributes: [NSAttributedString.Key: Any] = [.font: Self.font, .foregroundColor: color]
            let size = (title as NSString).size(withAttributes: attributes)
            (title as NSString).draw(at: CGPoint(x: (bounds.width - size.width) / 2, y: line.y), withAttributes: attributes)
        }
    }

    /// Draws a dot for titles left out, or a magnifying glass for the search title.
    private func draw(_ line: SectionIndexLayout.Line, color: UIColor) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let middle = CGPoint(x: bounds.midX, y: line.y + Self.font.lineHeight / 2)
        if line.title == nil {
            color.setFill()
            context.fillEllipse(in: CGRect(x: middle.x - 1.5, y: middle.y - 1.5, width: 3, height: 3))
        } else {
            color.setStroke()
            context.setLineWidth(1.5)
            context.strokeEllipse(in: CGRect(x: middle.x - 4.5, y: middle.y - 4.5, width: 7, height: 7))
            context.addLines(between: [CGPoint(x: middle.x + 1.5, y: middle.y + 1.5), CGPoint(x: middle.x + 4.5, y: middle.y + 4.5)])
            context.strokePath()
        }
    }

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        shown = nil
        // The drag chooses titles; it does not scroll the table as well.
        table?.panGestureRecognizer.isEnabled = false
        table?.panGestureRecognizer.isEnabled = true
        go(to: touch.location(in: self).y)
        return true
    }

    override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        go(to: touch.location(in: self).y)
        return true
    }

    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        super.endTracking(touch, with: event)
        updateBackground()
    }

    override func cancelTracking(with event: UIEvent?) {
        super.cancelTracking(with: event)
        updateBackground()
    }

    /// Scrolls to the section of the title at a height, once for each title the touch comes to.
    func go(to y: CGFloat) {
        updateBackground()
        guard let table, let index = indexLayout.title(at: y), index != shown else { return }
        shown = index
        table.scrollToSection(ofIndexTitle: titles[index], at: index)
    }
}

extension UITableView {
    /// The width the cells leave to the index, and to the safe area beside it.
    @nonobjc var sectionIndexWidth: CGFloat {
        guard table.sectionIndex != nil else { return 0 }
        let safe = safeAreaInsets
        return TableIndexView.width + (runsRightToLeft ? safe.left : safe.right)
    }

    /// Asks the data source for the titles when they may have changed, and shows them if there are enough rows.
    @nonobjc func updateSectionIndex() {
        guard !table.indexIsCurrent else { return }
        table.indexIsCurrent = true
        let titles = dataSource?.sectionIndexTitles?(for: self) ?? []
        let rows = tableLayout.sections.reduce(0) { $0 + $1.rowHeights.count }
        let shown = rows >= table.sectionIndexMinimumDisplayRowCount ? titles : []
        guard shown != table.sectionIndex?.titles ?? [] else { return }
        let had = table.sectionIndex != nil
        table.sectionIndex?.removeFromSuperview()
        table.sectionIndex = shown.isEmpty ? nil : TableIndexView(titles: shown, table: self)
        guard had != (table.sectionIndex != nil) else { return }
        // The rows are as wide as before, but their content is not.
        table.measuredRows.removeAll()
        for cell in table.visibleCells.values { cell.setNeedsLayout() }
    }

    /// Keeps the index over the visible part, before the views that scroll.
    @nonobjc func layOutSectionIndex() {
        guard let index = table.sectionIndex else { return }
        let width = sectionIndexWidth
        index.frame = directed(CGRect(x: bounds.maxX - width, y: bounds.minY, width: width, height: bounds.height), in: bounds)
        index.layer.zPosition = 1
        if index.superview !== self { addSubview(index) }
    }

    /// Scrolls to the section the data source gives for a title: its header when it has one, else its first row.
    @nonobjc func scrollToSection(ofIndexTitle title: String, at index: Int) {
        let section = dataSource?.tableView?(self, sectionForSectionIndexTitle: title, at: index) ?? index
        let layout = tableLayout
        guard layout.sections.indices.contains(section) else { return }
        for row in 0..<min(1, layout.numberOfRows(in: section)) { measureRow(at: RowPath(section: section, row: row)) }
        let inset = adjustedContentInset
        let lowest = -inset.top, highest = max(lowest, contentSize.height - bounds.height + inset.bottom)
        setContentOffset(CGPoint(x: contentOffset.x, y: min(max(rect(forSection: section).minY - inset.top, lowest), highest)), animated: false)
    }
}
