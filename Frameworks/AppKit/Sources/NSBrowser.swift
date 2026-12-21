#if os(macOS)
import Foundation

// A browser keeps its settings, the titles of its columns and the row
// selected in each loaded column. It does not lay out or draw columns.

@objc @implementation
extension NSBrowser {
    private var browserCellClass: AnyClass = NSBrowserCell.self
    private var browserPrototype: Any?
    private var browserDoubleAction: Selector?
    private var browserMaxVisible = 3
    private var browserMinWidth: CGFloat = 100
    private var browserSeparates = true
    private var browserTitled = true
    private var browserScroller = true
    private var browserMultiple = false
    private var browserEmpty = true
    private var browserSeparator = "/"
    private var browserLastColumn = 0
    private var browserTitles: [Int: String] = [:]
    private var browserSelections: [Int: Int] = [:]

    /// Back to the first column with nothing selected.
    @objc func loadColumnZero() {
        browserLastColumn = 0
        browserSelections.removeAll()
        needsDisplay = true
    }
    /// The double-click message.
    @objc var doubleAction: Selector? {
        get { browserDoubleAction }
        set { browserDoubleAction = newValue }
    }
    /// Sets the row cell class; the prototype follows it.
    @objc(setCellClass:) func setCellClass(_ factoryId: AnyClass) {
        browserCellClass = factoryId
        browserPrototype = nil
    }
    /// The row cell copied for each row; a new cell of the row cell class until set.
    @objc var cellPrototype: Any! {
        get {
            if browserPrototype == nil, let kind = browserCellClass as? NSObject.Type { browserPrototype = kind.init() }
            return browserPrototype
        }
        set { browserPrototype = newValue }
    }
    /// The row source; not retained.
    @objc weak var delegate: (any NSBrowserDelegate)?
    /// Whether a horizontal scroller shows.
    @objc var hasHorizontalScroller: Bool {
        get { browserScroller }
        set { browserScroller = newValue }
    }
    /// Whether columns are drawn apart.
    @objc var separatesColumns: Bool {
        get { browserSeparates }
        set { browserSeparates = newValue }
    }
    /// Whether columns are titled.
    @objc(titled) var isTitled: Bool {
        @objc(isTitled) get { browserTitled }
        set { browserTitled = newValue }
    }
    /// The narrowest column.
    @objc var minColumnWidth: CGFloat {
        get { browserMinWidth }
        set { browserMinWidth = newValue }
    }
    /// The most columns shown.
    @objc var maxVisibleColumns: Int {
        get { browserMaxVisible }
        set { browserMaxVisible = newValue }
    }
    /// Whether several rows can be selected.
    @objc var allowsMultipleSelection: Bool {
        get { browserMultiple }
        set { browserMultiple = newValue }
    }
    /// Whether the selection can be empty.
    @objc var allowsEmptySelection: Bool {
        get { browserEmpty }
        set { browserEmpty = newValue }
    }
    /// Sets a column title.
    @objc(setTitle:ofColumn:) func setTitle(_ string: String, ofColumn column: Int) { browserTitles[column] = string }
    /// A column title.
    @objc(titleOfColumn:) func title(ofColumn column: Int) -> String? { browserTitles[column] }
    /// The path separator; "/" until set.
    @objc var pathSeparator: String {
        get { browserSeparator }
        set { browserSeparator = newValue }
    }
    /// Accepts any path without changing the selection.
    @objc(setPath:) func setPath(_ path: String) -> Bool { true }
    /// The separator alone: the root.
    @objc func path() -> String { browserSeparator }
    /// The rightmost column with a selection.
    @objc var selectedColumn: Int { browserSelections.keys.max() ?? -1 }
    /// Selects a row; columns to the right lose their selection and the column becomes the last.
    @objc(selectRow:inColumn:) func selectRow(_ row: Int, inColumn column: Int) {
        browserSelections = browserSelections.filter { $0.key < column }
        browserSelections[column] = row
        browserLastColumn = column
    }
    /// The row selected in a column.
    @objc(selectedRowInColumn:) func selectedRow(inColumn column: Int) -> Int { browserSelections[column] ?? -1 }
    /// Redraws.
    @objc(reloadColumn:) func reloadColumn(_ column: Int) { needsDisplay = true }
    /// Nothing to check.
    @objc func validateVisibleColumns() {}
    /// Every column shows already.
    @objc(scrollColumnToVisible:) func scrollColumnToVisible(_ column: Int) {}
    /// The last loaded column; never below 0.
    @objc var lastColumn: Int {
        get { browserLastColumn }
        set { browserLastColumn = max(0, newValue) }
    }
    /// The loaded columns, up to the most shown.
    @objc var numberOfVisibleColumns: Int { min(browserMaxVisible, browserLastColumn + 1) }
    /// The first column.
    @objc var firstVisibleColumn: Int { 0 }
    /// The last loaded column.
    @objc var lastVisibleColumn: Int { browserLastColumn }
    /// Nothing to lay out.
    @objc func tile() {}
}

@objc @implementation
extension NSBrowserCell {
    private var cellLeaf = false
    private var cellLoaded = true
    private var cellAlternateImage: NSImage?

    /// Makes an empty cell.
    @objc override init() { super.init() }
    /// Makes a cell showing the text.
    @objc(initTextCell:) override init(textCell string: String) { super.init(textCell: string) }
    /// Makes a cell showing the image.
    @objc(initImageCell:) override init(imageCell image: NSImage?) { super.init(imageCell: image) }
    /// Makes a cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder) }

    /// No branch arrow.
    @objc class var branchImage: NSImage? { nil }
    /// No highlighted branch arrow.
    @objc class var highlightedBranchImage: NSImage? { nil }
    /// Whether the row is a leaf.
    @objc(leaf) var isLeaf: Bool {
        @objc(isLeaf) get { cellLeaf }
        set { cellLeaf = newValue }
    }
    /// Whether the row is loaded.
    /// QUIRK: a new browser cell is already loaded; observed on macOS 27.0.1 with -[NSBrowserCell isLoaded], pinned by ControlParityTests.
    @objc(loaded) var isLoaded: Bool {
        @objc(isLoaded) get { cellLoaded }
        set { cellLoaded = newValue }
    }
    /// Unhighlighted and off.
    @objc func reset() {
        isHighlighted = false
        state = .off
    }
    /// Highlighted and on.
    @objc func set() {
        isHighlighted = true
        state = .on
    }
    /// The highlighted image.
    @objc var alternateImage: NSImage? {
        get { cellAlternateImage }
        set { cellAlternateImage = newValue }
    }
}
#endif
