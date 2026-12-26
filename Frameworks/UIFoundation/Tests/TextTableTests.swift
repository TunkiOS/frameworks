import Foundation
import CoreGraphics
import UIFoundation

// Text blocks, tables and cells, as the system's on macOS 27.0.1 and Mac Catalyst 27.0.

func runTextTableTests() {
    let block = NSTextBlock()
    check(block.contentWidth == 0 && block.contentWidthValueType == 0 && block.verticalAlignment == 0 && block.backgroundColor == nil && block.borderColor(for: .minXEdge) == nil
        && block.width(forLayer: -1, rectEdge: .minXEdge) == 0 && block.widthValueType(forLayer: 0, rectEdge: .maxYEdge) == 0, "a new block has nothing set")
    check(archived(block).isEmpty, "and nothing but its class in its archive: \(archived(block))")
    block.setValue(50, type: 1, forDimension: 0)
    check(block.contentWidth == 50 && block.contentWidthValueType == 1, "the content width is the first dimension")
    block.setWidth(2, type: 0, forLayer: 0)
    check([CGRectEdge.minXEdge, .minYEdge, .maxXEdge, .maxYEdge].allSatisfy { block.width(forLayer: 0, rectEdge: $0) == 2 }, "a layer's width on every edge")
    block.setWidth(7, type: 1, forLayer: 1, rectEdge: .maxXEdge)
    check(block.width(forLayer: 1, edge: 2) == 7 && block.widthValueType(forLayer: 1, edge: 2) == 1 && block.width(forLayer: 1, edge: 0) == 0, "AppKit's edges have Core Graphics' numbers")
    block.verticalAlignment = 1
    let values = archived(block)
    let expected: [String: Double] = ["NSParam0": 50, "NSParam12": 2, "NSParam13": 2, "NSParam14": 2, "NSParam15": 2, "NSParam18": 7]
    check(Set(values.keys) == Set(expected.keys).union(["NSValueTypes"]), "the archive's keys: \(values.keys.sorted())")
    for (key, value) in expected { check(values[key] as? Double == value, "\(key) is \(value): \(String(describing: values[key]))") }
    check(values["NSValueTypes"] as? Int == 1 << 30 | 1 << 18 | 1, "NSValueTypes has a bit for each percentage and the alignment: \(String(describing: values["NSValueTypes"]))")
    let zero = NSTextBlock()
    zero.setWidth(0, type: 0, forLayer: 1)
    check(archived(zero).isEmpty, "a width of 0 is not written")

    let read = roundTrip(block)
    check(read?.contentWidth == 50 && read?.contentWidthValueType == 1 && read?.width(forLayer: 0, rectEdge: .maxYEdge) == 2 && read?.width(forLayer: 1, rectEdge: .maxXEdge) == 7
        && read?.widthValueType(forLayer: 1, rectEdge: .maxXEdge) == 1 && read?.verticalAlignment == 1, "a block reads back")
    // QUIRK: a copy is another block with the same settings, and blocks are equal to themselves only.
    let copy = block.copy() as? NSTextBlock
    check(copy !== block && copy?.isEqual(block) == false && copy?.contentWidth == 50 && copy?.width(forLayer: 0, rectEdge: .minXEdge) == 2 && copy?.verticalAlignment == 1, "a copy is another block with the same settings")
    check(!NSTextBlock().isEqual(NSTextBlock()), "two new blocks are not equal")

    let table = NSTextTable()
    check(table.numberOfColumns == 0 && table.layoutAlgorithm == 0 && !table.collapsesBorders && !table.hidesEmptyCells, "a new table has no columns")
    check(archived(table)["NSNumCols"] as? Int == 0 && archived(table)["NSTableFlags"] as? Int == 0 && archived(table).count == 2, "which it writes: \(archived(table))")
    table.numberOfColumns = 4
    table.collapsesBorders = true
    table.setWidth(1, type: 0, forLayer: 0)
    let tableCopy = table.copy() as? NSTextTable
    check(tableCopy !== table && tableCopy?.numberOfColumns == 4 && tableCopy?.collapsesBorders == true && tableCopy?.width(forLayer: 0, rectEdge: .minXEdge) == 1, "a table's copy is a table")
    for (flag, set) in [(1, { (table: NSTextTable) in table.collapsesBorders = true }), (2, { $0.hidesEmptyCells = true }), (4, { $0.layoutAlgorithm = 1 })] {
        let flagged = NSTextTable()
        set(flagged)
        check(archived(flagged)["NSTableFlags"] as? Int == flag, "a table's flag \(flag): \(archived(flagged))")
    }

    let cell = NSTextTableBlock(table: table, startingRow: 1, rowSpan: 2, startingColumn: 3, columnSpan: 4)
    cell.setWidth(5, type: 0, forLayer: -1)
    check(cell.table === table && cell.startingRow == 1 && cell.rowSpan == 2 && cell.startingColumn == 3 && cell.columnSpan == 4, "a cell keeps its table and place")
    let cellCopy = cell.copy() as? NSTextTableBlock
    check(cellCopy !== cell && cellCopy?.table === table && cellCopy?.startingRow == 1 && cellCopy?.rowSpan == 2 && cellCopy?.startingColumn == 3 && cellCopy?.columnSpan == 4
        && cellCopy?.width(forLayer: -1, rectEdge: .minXEdge) == 5, "a cell's copy is a cell of the same table")
    let place = archived(cell)
    check(place["NSRowNum"] as? Int == 1 && place["NSRowSpan"] as? Int == 2 && place["NSColNum"] as? Int == 3 && place["NSColSpan"] as? Int == 4 && place["NSTable"] != nil, "a cell's archive: \(place)")
    let readCell = roundTrip(cell)
    check(readCell?.startingColumn == 3 && readCell?.table.numberOfColumns == 4 && readCell?.table.collapsesBorders == true && readCell?.width(forLayer: -1, rectEdge: .maxYEdge) == 5, "a cell reads back with its table")
}
