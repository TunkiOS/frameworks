#if os(macOS)
import AppKitPrivate
import Foundation

// A form is a matrix of form cells in one column. Its setters set every
// entry; an entry is a title and a field.

@objc @implementation
extension NSForm {
    /// Makes an empty form.
    /// Makes a form from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUp()
    }

    /// Makes an empty form with an empty frame.
    @objc override init() {
        super.init()
        setUp()
    }

    /// A form tracks the mouse in its cells, which have no size until entries come, and puts 3 points between entries.
    /// QUIRK: a new form is in track mode with cells of no size and an intercell spacing of 1 by 3; observed on macOS 27.0.1 with NSForm, pinned by MatrixTests.
    @nonobjc private final func setUp() {
        mode = .trackModeMatrix
        cellSize = .zero
        intercellSpacing = NSSize(width: 1, height: 3)
    }

    /// The entries as form cells.
    @nonobjc private final var entries: [NSFormCell] { cells.compactMap { $0 as? NSFormCell } }

    /// The entry being edited: the key cell, or -1.
    @objc func indexOfSelectedItem() -> Int {
        guard let key = keyCell, window?.firstResponder === self else { return -1 }
        return cells.firstIndex { $0 === key } ?? -1
    }

    /// The entries take the form's new width.
    /// QUIRK: resizing a form sets its cell width to the new width, wider or narrower; observed on macOS 27.0.1, pinned by CellTests.
    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        cellSize = NSSize(width: newSize.width, height: cellSize.height)
    }

    /// The width of every entry.
    @objc(setEntryWidth:) func setEntryWidth(_ width: CGFloat) { cellSize = NSSize(width: width, height: cellSize.height) }
    /// The space between entries.
    @objc(setInterlineSpacing:) func setInterlineSpacing(_ spacing: CGFloat) { intercellSpacing = NSSize(width: intercellSpacing.width, height: spacing) }
    /// Borders every entry's field.
    @objc(setBordered:) func setBordered(_ flag: Bool) { for entry in entries { entry.isBordered = flag } }
    /// Bezels every entry's field.
    @objc(setBezeled:) func setBezeled(_ flag: Bool) { for entry in entries { entry.isBezeled = flag } }
    /// Aligns every entry's title.
    @objc(setTitleAlignment:) func setTitleAlignment(_ mode: NSTextAlignment) { for entry in entries { entry.titleAlignment = mode } }
    /// Aligns every entry's text.
    @objc(setTextAlignment:) func setTextAlignment(_ mode: NSTextAlignment) { for entry in entries { entry.alignment = mode } }
    /// Sets every entry's title font.
    @objc(setTitleFont:) func setTitleFont(_ fontObj: NSFont) { for entry in entries { entry.titleFont = fontObj } }
    /// Sets every entry's text font.
    @objc(setTextFont:) func setTextFont(_ fontObj: NSFont) { for entry in entries { entry.font = fontObj } }
    /// Sets every entry's title writing direction.
    @objc(setTitleBaseWritingDirection:) func setTitleBaseWritingDirection(_ writingDirection: NSWritingDirection) {
        for entry in entries { entry.titleBaseWritingDirection = writingDirection }
    }
    /// Sets every entry's text writing direction.
    @objc(setTextBaseWritingDirection:) func setTextBaseWritingDirection(_ writingDirection: NSWritingDirection) {
        for entry in entries { entry.baseWritingDirection = writingDirection }
    }
    /// Sets every entry's preferred field width.
    @objc(setPreferredTextFieldWidth:) func setPreferredTextFieldWidth(_ preferredWidth: CGFloat) {
        for entry in entries { entry.preferredTextFieldWidth = preferredWidth }
    }
    /// The first entry's preferred field width, or -1.
    @objc func preferredTextFieldWidth() -> CGFloat { entries.first?.preferredTextFieldWidth ?? -1 }

    /// The entry at the index.
    @objc(cellAtIndex:) func cell(at index: Int) -> Any! { cell(atRow: index, column: 0) }
    /// Marks the entry for drawing.
    @objc(drawCellAtIndex:) func drawCell(at index: Int) { drawCell(atRow: index, column: 0) }

    /// Adds an entry at the end.
    @objc(addEntry:) func addEntry(_ title: String) -> NSFormCell { insertEntry(title, at: numberOfRows) }

    /// Inserts an entry; cells with no width take the form's.
    /// QUIRK: adding an entry to a form whose cells have no width gives them the form's width; observed on macOS 27.0.1 with addEntry:, pinned by MatrixTests.
    @objc(insertEntry:atIndex:) func insertEntry(_ title: String, at index: Int) -> NSFormCell! {
        let entry = makeCell(atRow: index, column: 0) as? NSFormCell ?? NSFormCell(textCell: title)
        entry.title = title
        if numberOfColumns == 0 { renewRows(0, columns: 1) }
        if cellSize.width == 0 { cellSize = NSSize(width: bounds.width, height: cellSize.height) }
        insertRow(index, with: [entry])
        return entry
    }

    /// Removes the entry.
    @objc(removeEntryAtIndex:) func removeEntry(at index: Int) { removeRow(index) }

    /// The index of the first entry with the tag, or -1.
    @objc(indexOfCellWithTag:) func indexOfCell(withTag tag: Int) -> Int { cells.firstIndex { $0.tag == tag } ?? -1 }

    /// Starts editing the entry at the index.
    @objc(selectTextAtIndex:) func selectText(at index: Int) { _ = selectText(atRow: index, column: 0) }
}
#endif
