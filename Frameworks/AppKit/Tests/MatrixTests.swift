import AppKit
import Foundation

// Matrices and forms. Values marked QUIRK were read from the system's AppKit
// (macOS 27.0.1) through its public API.

/// Counts the actions a matrix sends.
final class MatrixActionLog: NSObject {
    var matrixSenders = 0
    var cellSenders = 0
    @objc func fromMatrix(_ sender: Any?) { matrixSenders += 1 }
    @objc func fromCell(_ sender: Any?) { cellSenders += 1 }
}

func runMatrixTests() {
    // QUIRK: a new matrix is a radio matrix of 100 by 15 action cells, 1 apart, with no cell of its own.
    let plain = NSMatrix(frame: NSRect(x: 0, y: 0, width: 200, height: 100))
    check(plain.mode == .radioModeMatrix, "a new matrix is a radio matrix")
    check(plain.cellSize == NSSize(width: 100, height: 15), "cells are 100 by 15")
    check(plain.intercellSpacing == NSSize(width: 1, height: 1), "cells are 1 apart")
    check(plain.cellClass == NSActionCell.self, "cells are action cells")
    check(plain.prototype == nil, "no prototype")
    check(plain.cell == nil, "a matrix has no cell of its own")
    check(plain.numberOfRows == 0 && plain.numberOfColumns == 0, "a new matrix is empty")
    check(plain.isSelectionByRect, "selection by rectangle is on")
    check(!plain.allowsEmptySelection, "an empty selection is not allowed")
    check(plain.backgroundColor == NSColor.controlColor, "the background is the control color")

    // A prototype is copied, and its size is the cells' size.
    let proto = NSButtonCell(textCell: "Choice")
    proto.setButtonType(.radio)
    let radios = NSMatrix(frame: NSRect(x: 0, y: 0, width: 200, height: 100), mode: .radioModeMatrix, prototype: proto, numberOfRows: 3, numberOfColumns: 2)
    check(radios.prototype !== proto, "the prototype is a copy")
    check(radios.cellSize == proto.cellSize, "the cell size is the prototype's")
    check(radios.numberOfRows == 3 && radios.numberOfColumns == 2, "three rows of two")
    check(radios.selectedRow == 0 && radios.selectedColumn == 0, "a radio matrix chooses its first cell")
    check(radios.cell(atRow: 0, column: 0)?.state == .on, "the first cell is on")
    check(radios.cells.count == 6, "six cells")

    // Choosing in a radio matrix turns the previous cell off.
    radios.selectCell(atRow: 2, column: 1)
    check(radios.selectedRow == 2 && radios.selectedColumn == 1, "the chosen cell")
    check(radios.cell(atRow: 0, column: 0)?.state == .off, "the previous cell is off")
    check(radios.cell(atRow: 2, column: 1)?.state == .on, "the chosen cell is on")
    check(radios.selectedCells.count == 1, "one cell is chosen")

    // QUIRK: with no empty selection, turning the chosen radio cell off does nothing.
    radios.setState(0, atRow: 2, column: 1)
    check(radios.cell(atRow: 2, column: 1)?.state == .on, "the chosen radio cell stays on")
    radios.deselectSelectedCell()
    check(radios.selectedRow == 2, "a radio matrix keeps its choice")

    // QUIRK: inserting a row before the chosen one moves the choice down; removing the chosen row chooses the first cell.
    radios.insertRow(0)
    check(radios.numberOfRows == 4 && radios.selectedRow == 3, "the choice moves with its row")
    radios.removeRow(3)
    check(radios.selectedRow == 0 && radios.selectedColumn == 0, "removing the chosen row chooses the first cell")
    check(radios.numberOfRows == 3, "three rows again")

    // QUIRK: removing every column keeps the rows.
    radios.removeColumn(1)
    radios.removeColumn(0)
    check(radios.numberOfColumns == 0 && radios.numberOfRows == 3, "rows stay without columns")

    // QUIRK: renewing clears the choice and every state, then a radio matrix chooses its first cell.
    radios.renewRows(2, columns: 2)
    check(radios.numberOfRows == 2 && radios.numberOfColumns == 2, "renewed to two by two")
    check(radios.selectedRow == 0 && radios.selectedColumn == 0, "a renewed radio matrix chooses its first cell")
    check(radios.cells.filter { $0.state == .on }.count == 1, "only the chosen cell is on")

    // Tags.
    for (n, cell) in radios.cells.enumerated() { cell.tag = 10 + n }
    check(radios.selectCell(withTag: 13), "a cell with the tag is chosen")
    check(radios.selectedRow == 1 && radios.selectedColumn == 1, "the tagged cell")
    check(radios.selectedTag() == 13, "the chosen tag")
    // QUIRK: a missing tag keeps the choice.
    check(!radios.selectCell(withTag: 99), "no cell with the tag")
    check(radios.selectedTag() == 13, "the choice stays")

    // Positions.
    var row = 7, column = 7
    let grid = NSMatrix(frame: NSRect(x: 0, y: 0, width: 300, height: 100), mode: .trackModeMatrix, cellClass: NSButtonCell.self, numberOfRows: 2, numberOfColumns: 2)
    grid.cellSize = NSSize(width: 50, height: 20)
    check(grid.isFlipped, "a matrix is flipped")
    check(grid.cellFrame(atRow: 1, column: 1) == NSRect(x: 51, y: 21, width: 50, height: 20), "cells are laid out with their spacing")
    check(grid.getRow(&row, column: &column, for: NSPoint(x: 60, y: 30)), "a point in a cell")
    check(row == 1 && column == 1, "the cell under the point")
    // QUIRK: a point between cells answers no, with -1 for the row and column.
    check(!grid.getRow(&row, column: &column, for: NSPoint(x: 50.5, y: 5)), "a point between cells")
    check(row == -1 && column == -1, "no row or column")
    var cellRow = 0, cellColumn = 0
    check(grid.getRow(&cellRow, column: &cellColumn, of: grid.cell(atRow: 1, column: 0)!), "the place of a cell")
    check(cellRow == 1 && cellColumn == 0, "row 1, column 0")

    // QUIRK: sizing to the cells rounds up to whole points.
    grid.cellSize = NSSize(width: 46.25, height: 10.25)
    grid.sizeToCells()
    check(grid.frame.size == NSSize(width: 94, height: 22), "sized to the cells, rounded up")

    // QUIRK: in a track or highlight matrix choosing turns the chosen cell on and leaves the others alone.
    grid.cell(atRow: 0, column: 0)?.state = .on
    grid.selectCell(atRow: 1, column: 1)
    check(grid.cell(atRow: 1, column: 1)?.state == .on, "the chosen cell is on")
    check(grid.cell(atRow: 0, column: 0)?.state == .on, "the other cell is untouched")
    check(grid.selectedCells.count == 1, "only the chosen cell counts as chosen")

    // QUIRK: a list matrix highlights and turns on the chosen cell, clearing the others, and counts every highlighted or on cell.
    let list = NSMatrix(frame: .zero, mode: .listModeMatrix, cellClass: NSButtonCell.self, numberOfRows: 3, numberOfColumns: 1)
    list.selectCell(atRow: 0, column: 0)
    list.selectCell(atRow: 2, column: 0)
    check(list.cell(atRow: 2, column: 0)?.isHighlighted == true, "the chosen cell is highlighted")
    check(list.cell(atRow: 0, column: 0)?.state == .off, "the other cell is cleared")
    list.setSelectionFrom(0, to: 1, anchor: 0, highlight: true)
    check(list.selectedRow == 1, "a range ends at its last cell")
    check(list.selectedCells.count >= 2, "the range is chosen")
    list.selectAll(nil)
    check(list.selectedCells.count == 3, "every cell is chosen")

    // QUIRK: a cell's own action goes to its target, or the matrix's; without one the matrix's action goes out.
    let log = MatrixActionLog()
    let actions = NSMatrix(frame: .zero, mode: .trackModeMatrix, cellClass: NSButtonCell.self, numberOfRows: 1, numberOfColumns: 2)
    check(!actions.sendAction(), "no action to send")
    actions.target = log
    actions.action = #selector(MatrixActionLog.fromMatrix(_:))
    actions.selectCell(atRow: 0, column: 0)
    check(actions.sendAction(), "the matrix's action is sent")
    check(log.matrixSenders == 1, "the matrix's action arrived")
    actions.cell(atRow: 0, column: 1)?.action = #selector(MatrixActionLog.fromCell(_:))
    actions.selectCell(atRow: 0, column: 1)
    check(actions.sendAction(), "the cell's action is sent")
    check(log.cellSenders == 1 && log.matrixSenders == 1, "the cell's action went to the matrix's target")

    // Adding and putting cells.
    let built = NSMatrix(frame: .zero, mode: .highlightModeMatrix, cellClass: NSTextFieldCell.self, numberOfRows: 0, numberOfColumns: 0)
    built.addRow()
    check(built.numberOfRows == 1 && built.numberOfColumns == 1, "adding a row to an empty matrix makes one cell")
    check(built.cell(atRow: 0, column: 0) is NSTextFieldCell, "cells are made of the cell class")
    let put = NSTextFieldCell(textCell: "put")
    built.putCell(put, atRow: 0, column: 0)
    check(built.cell(atRow: 0, column: 0) === put, "a put cell replaces the old one")
    built.addColumn()
    check(built.numberOfColumns == 2, "a column is added")

    runFormTests()
}

func runFormTests() {
    // QUIRK: a form cell made plainly is titled "Field:"; one made with text is titled with it, right-aligned, bezeled and editable.
    check(NSFormCell().title == "Field:", "a plain form cell's title")
    let cell = NSFormCell(textCell: "Name:")
    check(cell.title == "Name:", "the title is the text")
    check(cell.stringValue == "", "the value starts empty")
    check(cell.isBezeled && cell.isEditable && cell.isSelectable, "a form cell is bezeled and editable")
    check(!cell.isBordered, "a form cell has no border")
    check(cell.titleAlignment == .right, "the title is right-aligned")
    check(cell.preferredTextFieldWidth == -1, "no preferred field width")

    // QUIRK: the title is 4 points wider than its text, and the cell 12 wider than title and value, 21 high.
    let textWidth = ("Name:" as NSString).size(withAttributes: [.font: cell.titleFont]).width
    check(abs(cell.titleWidth - (textWidth + 4)) < 0.01, "the title width")
    cell.titleWidth = 60
    check(cell.titleWidth == 60, "a set title width is kept")
    check(cell.cellSize.height == 21, "a form cell is 21 high")
    check(cell.cellSize.width >= 72, "the cell holds the title and the spacing")

    // QUIRK: a form is a track matrix of form cells, 1 by 3 apart; an entry takes the form's width.
    let form = NSForm(frame: NSRect(x: 0, y: 0, width: 240, height: 100))
    check(form.mode == .trackModeMatrix, "a form is a track matrix")
    check(form.cellClass == NSFormCell.self, "a form's cells are form cells")
    check(form.intercellSpacing == NSSize(width: 1, height: 3), "entries are 3 apart")
    let first = form.addEntry("First:")
    let second = form.addEntry("Second:")
    check(form.numberOfRows == 2 && form.numberOfColumns == 1, "two entries in one column")
    check(first.title == "First:" && second.title == "Second:", "the entries' titles")
    check(form.cellSize.width == 240, "the entries take the form's width")
    check(form.cell(at: 1) as AnyObject? === second, "the entry at an index")
    let inserted: NSFormCell = form.insertEntry("Middle:", at: 1)
    check(form.cell(at: 1) as AnyObject? === inserted && form.cell(at: 2) as AnyObject? === second, "an inserted entry")
    second.tag = 5
    check(form.indexOfCell(withTag: 5) == 2, "the index of a tag")
    form.removeEntry(at: 0)
    check(form.numberOfRows == 2 && form.cell(at: 0) as AnyObject? === inserted, "an entry is removed")
    form.setEntryWidth(180)
    check(form.cellSize.width == 180, "the entry width")
    form.setInterlineSpacing(6)
    check(form.intercellSpacing.height == 6, "the spacing between entries")
    form.setTitleAlignment(.left)
    check(inserted.titleAlignment == .left && second.titleAlignment == .left, "every entry takes the alignment")
    form.setBordered(true)
    check(second.isBordered, "every entry takes the border")

    runMatrixCodingTests()
}

/// Archives as a matrix would, with the keys the closure writes.
@objc(MatrixArchive) private final class MatrixArchive: NSObject, NSCoding {
    let fill: (NSCoder) -> Void
    init(_ fill: @escaping (NSCoder) -> Void) { self.fill = fill }
    init?(coder: NSCoder) { nil }
    func encode(with coder: NSCoder) { fill(coder) }
}

/// The matrix an archive of the keys decodes to.
private func decodedMatrix(_ fill: @escaping (NSCoder) -> Void) -> NSMatrix? {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSMatrix", for: MatrixArchive.self)
    archiver.encode(MatrixArchive(fill), forKey: NSKeyedArchiveRootObjectKey)
    guard let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { return nil }
    unarchiver.requiresSecureCoding = false
    return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSMatrix
}

/// Button cells tagged 0 up, the one at `on` turned on.
private func taggedCells(_ count: Int, on: Int? = nil) -> [NSCell] {
    (0..<count).map { index in
        let cell = NSButtonCell(textCell: "c\(index)")
        cell.tag = index
        if index == on { cell.state = .on }
        return cell
    }
}

/// The position of a matrix's key cell, or (-1, -1).
private func keyPosition(_ matrix: NSMatrix) -> (Int, Int) {
    var (row, column) = (-1, -1)
    if let key = matrix.keyCell, matrix.getRow(&row, column: &column, of: key) { return (row, column) }
    return (-1, -1)
}

/// Decoding, from archives with the keys and flags macOS writes.
/// QUIRK: the values were read on macOS 27.0.1 by unarchiving the same archives with the system's NSMatrix.
private func runMatrixCodingTests() {
    let radio = Int32(bitPattern: 0x4400_0000), list = Int32(bitPattern: 0x2400_0000)

    // The cells fill the grid row by row.
    let grid = decodedMatrix { coder in
        coder.encode(radio, forKey: "NSMatrixFlags")
        coder.encode(2, forKey: "NSNumRows")
        coder.encode(2, forKey: "NSNumCols")
        coder.encode(taggedCells(4, on: 2), forKey: "NSCells")
    }
    check(grid?.numberOfRows == 2 && grid?.numberOfColumns == 2, "a decoded matrix has the archived rows and columns")
    check(grid?.cells.map(\.tag) == [0, 1, 2, 3], "a decoded matrix has the archived cells in order")
    check(grid?.cell(atRow: 1, column: 0)?.tag == 2, "the cells fill the grid row by row")

    // QUIRK: a radio matrix selects the cell that is on, and makes it the key cell.
    check(grid?.mode == .radioModeMatrix, "the flags give the mode")
    check(grid?.selectedRow == 1 && grid?.selectedColumn == 0, "a decoded radio matrix selects the cell that is on")
    check(grid.map(keyPosition).map { $0 == (1, 0) } == true, "the selected cell is the key cell")
    check(grid?.cells.map(\.state) == [.off, .off, .on, .off], "the cells keep their states")

    // QUIRK: with no cell on, a radio matrix turns its first cell on, whatever the archive names as selected.
    let named = decodedMatrix { coder in
        let cells = taggedCells(4)
        coder.encode(radio, forKey: "NSMatrixFlags")
        coder.encode(2, forKey: "NSNumRows")
        coder.encode(2, forKey: "NSNumCols")
        coder.encode(cells, forKey: "NSCells")
        coder.encode(cells[3], forKey: "NSSelectedCell")
        coder.encode(1, forKey: "NSSelectedRow")
        coder.encode(1, forKey: "NSSelectedCol")
    }
    check(named?.selectedRow == 0 && named?.selectedColumn == 0, "a radio matrix with no cell on selects its first")
    check(named?.cell(atRow: 0, column: 0)?.state == .on, "and turns it on")

    // A radio matrix that allows an empty selection stays empty.
    let empty = decodedMatrix { coder in
        coder.encode(Int32(bitPattern: 0x5400_0000), forKey: "NSMatrixFlags")
        coder.encode(1, forKey: "NSNumRows")
        coder.encode(2, forKey: "NSNumCols")
        coder.encode(taggedCells(2), forKey: "NSCells")
    }
    check(empty?.allowsEmptySelection == true, "the flags allow an empty selection")
    check(empty?.selectedRow == -1 && empty?.selectedCell() == nil, "a radio matrix that may be empty selects nothing")

    // QUIRK: other modes come back with no selection, their cells' states kept.
    let chosen = decodedMatrix { coder in
        let cells = taggedCells(4, on: 3)
        coder.encode(list, forKey: "NSMatrixFlags")
        coder.encode(2, forKey: "NSNumRows")
        coder.encode(2, forKey: "NSNumCols")
        coder.encode(cells, forKey: "NSCells")
        coder.encode(cells[3], forKey: "NSSelectedCell")
        coder.encode(1, forKey: "NSSelectedRow")
        coder.encode(1, forKey: "NSSelectedCol")
    }
    check(chosen?.mode == .listModeMatrix, "a list matrix's flags")
    check(chosen?.selectedRow == -1 && chosen?.selectedColumn == -1, "a decoded list matrix selects nothing")
    check(chosen.map(keyPosition).map { $0 == (-1, -1) } == true, "a decoded list matrix has no key cell")
    check(chosen?.cell(atRow: 1, column: 1)?.state == .on, "a decoded list matrix keeps its cells' states")

    // The settings, sizes, classes, colors and double action.
    let settings = decodedMatrix { coder in
        let prototype = NSButtonCell(textCell: "p")
        prototype.tag = 7
        coder.encode(Int32(bitPattern: 0x2B10_0000), forKey: "NSMatrixFlags")
        coder.encode(NSSize(width: 30, height: 12), forKey: "NSCellSize")
        coder.encode(NSSize(width: 5, height: 6), forKey: "NSIntercellSpacing")
        coder.encode("NSButtonCell", forKey: "NSCellClass")
        coder.encode(prototype, forKey: "NSProtoCell")
        coder.encode("copy:", forKey: "NSDoubleAction")
        coder.encode(NSColor.red, forKey: "NSCellBackgroundColor")
        coder.encode(NSColor.blue, forKey: "NSBackgroundColor")
    }
    check(settings?.mode == .listModeMatrix, "the mode of a matrix with several flags")
    check(settings?.isAutoscroll == true && settings?.drawsCellBackground == true && settings?.drawsBackground == true, "the flags give the drawing and scrolling settings")
    check(settings?.isSelectionByRect == false && settings?.allowsEmptySelection == false && settings?.autosizesCells == false, "settings whose bits are clear are off")
    check(settings?.tabKeyTraversesCells == false, "a tab setting that was set is kept")
    check(settings?.cellSize == NSSize(width: 30, height: 12) && settings?.intercellSpacing == NSSize(width: 5, height: 6), "the archived sizes")
    check(settings?.cellClass == NSButtonCell.self, "the cell class is read from its name")
    check((settings?.prototype as? NSButtonCell).map { $0.tag == 7 && $0.title == "p" } == true, "the prototype")
    check(settings?.doubleAction == #selector(NSText.copy(_:)), "the double action is read from its name")
    check(settings?.cellBackgroundColor == NSColor.red && settings?.backgroundColor == NSColor.blue, "the colors")
    check(settings?.makeCell(atRow: 0, column: 0) is NSButtonCell && settings?.makeCell(atRow: 0, column: 0).tag == 7 && settings?.makeCell(atRow: 0, column: 0).title == "p", "new cells copy the decoded prototype")

    // QUIRK: an archive without flags or sizes is a track matrix of zero-sized cells, without selection by rectangle.
    let bare = decodedMatrix { _ in }
    check(bare?.mode == .trackModeMatrix, "no flags is a track matrix")
    check(bare?.isSelectionByRect == false, "no flags turns selection by rectangle off")
    check(bare?.cellSize == .zero && bare?.intercellSpacing == .zero, "missing sizes are zero")
    check(bare?.numberOfRows == 0 && bare?.cells.isEmpty == true, "no cells")
    check(bare?.cellBackgroundColor == nil, "no cell background color")
    check(bare?.tabKeyTraversesCells == true, "tab moves between a track matrix's cells until set")

    // QUIRK: until it is set, tab moves between cells in every mode but radio, following the mode.
    let modes = NSMatrix(frame: .zero)
    check(!modes.tabKeyTraversesCells, "tab doesn't move between a radio matrix's cells")
    modes.mode = .listModeMatrix
    check(modes.tabKeyTraversesCells, "it does in a list matrix")
    modes.mode = .radioModeMatrix
    check(!modes.tabKeyTraversesCells, "and not once the matrix is radio again")
    modes.tabKeyTraversesCells = true
    modes.mode = .listModeMatrix
    modes.mode = .radioModeMatrix
    check(modes.tabKeyTraversesCells, "a set value stays, whatever the mode")
}
