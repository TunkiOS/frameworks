import Foundation
import Testing
@testable import UIKitPrivate

// The rectangles here were read from the system's UIKit on Mac Catalyst 27.0: a 320-point-wide
// table with sections of three and two rows, with and without header titles.
@Suite struct TableLayoutTests {
    func sections(_ style: TableStyle, titles: Bool) -> [TableLayout.Section] {
        [3, 2].enumerated().map { section, rows in
            TableLayout.Section(
                headerHeight: TableMetrics.headerHeight(style: style, section: section, given: nil, hasContent: titles),
                rowHeights: Array(repeating: TableMetrics.rowHeight(given: nil, estimate: nil), count: rows),
                footerHeight: TableMetrics.footerHeight(style: style, given: nil, hasContent: false))
        }
    }

    @Test func plainWithoutHeaders() {
        let layout = TableLayout.styled(.plain, width: 320, sections: sections(.plain, titles: false))
        #expect(layout.contentHeight == 220)
        #expect(layout.rect(forSection: 0) == CGRect(x: 0, y: 0, width: 320, height: 132))
        #expect(layout.rect(forSection: 1) == CGRect(x: 0, y: 132, width: 320, height: 88))
        #expect(layout.rect(forHeaderIn: 1) == CGRect(x: 0, y: 132, width: 320, height: 0))
        #expect(layout.rect(forFooterIn: 0) == CGRect(x: 0, y: 132, width: 320, height: 0))
        #expect(layout.rect(forRow: RowPath(section: 0, row: 2)) == CGRect(x: 0, y: 88, width: 320, height: 44))
        #expect(layout.row(at: CGPoint(x: 10, y: 50)) == RowPath(section: 0, row: 1))
        #expect(layout.row(at: CGPoint(x: 10, y: 5000)) == nil)
    }

    @Test func plainWithTitles() {
        let layout = TableLayout.styled(.plain, width: 320, sections: sections(.plain, titles: true))
        #expect(layout.contentHeight == 345)
        #expect(layout.rect(forSection: 0) == CGRect(x: 0, y: 0, width: 320, height: 194.5))
        #expect(layout.rect(forHeaderIn: 0) == CGRect(x: 0, y: 22, width: 320, height: 40.5))
        #expect(layout.rect(forHeaderIn: 1) == CGRect(x: 0, y: 216.5, width: 320, height: 40.5))
        #expect(layout.rect(forRow: RowPath(section: 0, row: 0)) == CGRect(x: 0, y: 62.5, width: 320, height: 44))
        #expect(layout.rect(forRow: RowPath(section: 1, row: 0)) == CGRect(x: 0, y: 257, width: 320, height: 44))
        #expect(layout.row(at: CGPoint(x: 10, y: 50)) == nil)
    }

    @Test func grouped() {
        let layout = TableLayout.styled(.grouped, width: 320, sections: sections(.grouped, titles: false))
        #expect(layout.contentHeight == 327.5)
        #expect(layout.rect(forSection: 0) == CGRect(x: 0, y: 35, width: 320, height: 149.5))
        #expect(layout.rect(forFooterIn: 0) == CGRect(x: 0, y: 167, width: 320, height: 17.5))
        #expect(layout.rect(forHeaderIn: 1) == CGRect(x: 0, y: 184.5, width: 320, height: 17.5))
        #expect(layout.rect(forRow: RowPath(section: 1, row: 0)) == CGRect(x: 0, y: 202, width: 320, height: 44))
        let titled = TableLayout.styled(.grouped, width: 320, sections: sections(.grouped, titles: true))
        #expect(titled.contentHeight == 356)
        #expect(titled.rect(forSection: 1) == CGRect(x: 0, y: 190, width: 320, height: 146))
        #expect(titled.rect(forRow: RowPath(section: 1, row: 0)) == CGRect(x: 0, y: 230.5, width: 320, height: 44))
    }

    @Test func insetGrouped() {
        let margins = TableLayout.RowMargins(left: 8, right: 8)
        let layout = TableLayout.styled(.insetGrouped, width: 320, sections: sections(.insetGrouped, titles: false), rowMargins: margins)
        #expect(layout.rect(forRow: RowPath(section: 0, row: 0)) == CGRect(x: 8, y: 35, width: 304, height: 44))
        #expect(layout.contentHeight == 327.5)
        let uneven = TableLayout.styled(.insetGrouped, width: 400, sections: sections(.insetGrouped, titles: false), rowMargins: .init(left: 40, right: 2))
        #expect(uneven.rect(forRow: RowPath(section: 1, row: 0)).minX == 40 && uneven.rect(forRow: RowPath(section: 1, row: 0)).width == 358)
        // Another style's rows are the table's width.
        let plain = TableLayout.styled(.plain, width: 320, sections: sections(.plain, titles: false), rowMargins: margins)
        #expect(plain.rect(forRow: RowPath(section: 0, row: 0)).width == 320)
    }

    /// The margins of the cells of inset grouped tables, measured on Mac Catalyst 27.0.
    @Test func cellMarginsOfInsetRows() {
        func margin(_ left: CGFloat, _ right: CGFloat, _ width: CGFloat) -> CGFloat { TableLayout.RowMargins(left: left, right: right).cellMargin(tableWidth: width) }
        #expect(margin(1, 1, 400) == 16 && margin(100, 100, 402) == 16 && margin(8, 8, 403) == 20)
        #expect(margin(0, 16, 400) == 8 && margin(16, 0, 400) == 8 && margin(0, 0, 500) == 8)
    }

    @Test func rowsInRect() {
        let layout = TableLayout.styled(.plain, width: 320, sections: sections(.plain, titles: false))
        #expect(layout.rows(in: CGRect(x: 0, y: 40, width: 320, height: 100)) == [
            RowPath(section: 0, row: 0), RowPath(section: 0, row: 1), RowPath(section: 0, row: 2), RowPath(section: 1, row: 0)])
        #expect(layout.sections(in: CGRect(x: 0, y: 140, width: 320, height: 10)) == [1])
    }

    @Test func headerViewsAndEmptyTable() {
        let layout = TableLayout(width: 100, sections: [TableLayout.Section(rowHeights: [10])], tableHeaderHeight: 30, tableFooterHeight: 20)
        #expect(layout.rect(forRow: RowPath(section: 0, row: 0)).minY == 30)
        #expect(layout.contentHeight == 60)
        #expect(layout.tableFooterRect == CGRect(x: 0, y: 40, width: 100, height: 20))
        let empty = TableLayout.styled(.grouped, width: 100, sections: [])
        #expect(empty.contentHeight == 0)
        #expect(empty.rect(forSection: 3) == .zero)
        #expect(empty.rect(forRow: RowPath(section: 0, row: 0)) == .zero)
    }

    @Test func floatingHeaders() {
        let layout = TableLayout.styled(.plain, width: 320, sections: sections(.plain, titles: true))
        #expect(layout.floatingHeaderRect(in: 0, visibleTop: 0).minY == 22)
        #expect(layout.floatingHeaderRect(in: 0, visibleTop: 100).minY == 100)
        // Pushed up by the end of its section.
        #expect(layout.floatingHeaderRect(in: 0, visibleTop: 180).minY == 154)
    }

    /// Sections of 4 rows with a header of 40 and a footer of 30 points, in a view 200 points high with 10 covered at the top.
    @Test func scrollingLeavesRoomForHeaders() {
        func offsets(_ style: TableStyle, _ row: RowPath) -> [CGFloat] {
            let layout = TableLayout(width: 300, sections: Array(repeating: .init(headerHeight: 40, rowHeights: [50, 50, 50, 50], footerHeight: 30), count: 3))
            return [TableScrollPosition.top, .middle, .bottom, .none].map {
                layout.offset(toShow: row, position: $0, current: 300, viewHeight: 200, insetTop: 10, insetBottom: 0, style: style)
            }
        }
        // The second section begins at 270: its rows are at 310, 360, 410 and 460.
        #expect(offsets(.plain, RowPath(section: 1, row: 1)) == [310, 280, 240, 300])
        #expect(offsets(.plain, RowPath(section: 1, row: 0)) == [260, 230, 190, 260])
        #expect(offsets(.grouped, RowPath(section: 1, row: 0)) == [260, 230, 160, 260])
        #expect(offsets(.grouped, RowPath(section: 1, row: 1)) == [350, 280, 210, 300])
        #expect(offsets(.grouped, RowPath(section: 1, row: 3)) == [450, 380, 340, 340])
        #expect(offsets(.plain, RowPath(section: 1, row: 3)) == [410, 380, 340, 340])
    }

    /// The space a grouped table has of its own at its two ends, and a plain one above headers.
    @Test func groupedTableEnds() {
        func layout(_ style: TableStyle, header: CGFloat = 0, footer: CGFloat = 0, hasHeader: Bool = false) -> [CGFloat] {
            let layout = TableLayout.styled(style, width: 300, sections: [.init(hasHeader: hasHeader, rowHeights: [50])], tableHeaderHeight: header, tableFooterHeight: footer)
            return [layout.rect(forRow: RowPath(section: 0, row: 0)).minY, layout.tableFooterRect.minY, layout.contentHeight]
        }
        #expect(layout(.grouped) == [35, 85, 105])
        #expect(layout(.grouped, header: 30) == [30, 80, 100])
        #expect(layout(.grouped, footer: 25) == [35, 85, 110])
        #expect(layout(.grouped, header: 30, footer: 25) == [30, 80, 105])
        #expect(layout(.grouped, hasHeader: true) == [0, 50, 70])
        #expect(layout(.plain) == [0, 50, 50])
        #expect(layout(.plain, hasHeader: true) == [22, 72, 72])
    }

    @Test func groupedHeaderPadding() {
        func tops(_ padding: CGFloat?, hasHeader: Bool = true) -> [CGFloat] {
            let section = TableLayout.Section(headerHeight: 33, hasHeader: hasHeader, rowHeights: [50], footerHeight: 17.5)
            let layout = TableLayout.styled(.grouped, width: 400, sections: [section, section], headerTopPadding: padding)
            return [0, 1].map { layout.rect(forRow: RowPath(section: $0, row: 0)).minY } + [layout.contentHeight]
        }
        #expect(tops(nil) == [33, 133.5, 221])
        #expect(tops(5) == [38, 143.5, 231])
        #expect(tops(30) == [63, 193.5, 281])
        #expect(tops(30, hasHeader: false) == [33, 133.5, 221])
    }

    @Test func scrollingToARow() {
        let rows = TableLayout.Section(rowHeights: Array(repeating: 44, count: 100))
        let layout = TableLayout(width: 320, sections: [rows])
        let row = RowPath(section: 0, row: 10)
        #expect(layout.offset(toShow: row, position: .top, current: 0, viewHeight: 400, insetTop: 0, insetBottom: 0) == 440)
        #expect(layout.offset(toShow: row, position: .bottom, current: 0, viewHeight: 400, insetTop: 0, insetBottom: 0) == 84)
        #expect(layout.offset(toShow: row, position: .middle, current: 0, viewHeight: 400, insetTop: 0, insetBottom: 0) == 262)
        #expect(layout.offset(toShow: row, position: .none, current: 0, viewHeight: 400, insetTop: 0, insetBottom: 0) == 84)
        #expect(layout.offset(toShow: RowPath(section: 0, row: 1), position: .none, current: 0, viewHeight: 400,
                              insetTop: 0, insetBottom: 0) == 0)
        #expect(layout.offset(toShow: RowPath(section: 0, row: 99), position: .top, current: 0, viewHeight: 400,
                              insetTop: 0, insetBottom: 0) == 4000)
    }

    @Test func heights() {
        #expect(TableMetrics.rowHeight(given: 60, estimate: nil) == 60)
        #expect(TableMetrics.rowHeight(given: -1, estimate: 80) == 80)
        #expect(TableMetrics.headerHeight(style: .plain, section: 0, given: 12, hasContent: false) == 12)
        #expect(TableMetrics.headerHeight(style: .grouped, section: 1, given: TableMetrics.automatic, hasContent: false) == 17.5)
    }
}

@Suite struct TableMeasuringTests {
    @Test func aMeasuredRowMovesTheRest() {
        var layout = TableLayout(width: 320, sections: [TableLayout.Section(rowHeights: [44, 44]), TableLayout.Section(rowHeights: []),
                                                        TableLayout.Section(rowHeights: [44])])
        let height = layout.contentHeight
        #expect(layout.setRowHeight(60, at: RowPath(section: 0, row: 0)) == 16)
        #expect(layout.rect(forRow: RowPath(section: 0, row: 1)).minY == 60 && layout.contentHeight == height + 16)
        #expect(layout.rect(forRow: RowPath(section: 2, row: 0)).minY == 104)
        #expect(layout.setRowHeight(60, at: RowPath(section: 0, row: 0)) == 0 && layout.setRowHeight(9, at: RowPath(section: 4, row: 0)) == 0)
        #expect(layout.row(after: nil) == RowPath(section: 0, row: 0))
        #expect(layout.row(after: RowPath(section: 0, row: 1)) == RowPath(section: 2, row: 0))
        #expect(layout.row(after: RowPath(section: 2, row: 0)) == nil)
    }

    @Test func heightsBeforeMeasuring() {
        #expect(TableMetrics.placeholderHeight(measured: 51, estimate: 60) == 51)
        #expect(TableMetrics.placeholderHeight(measured: nil, estimate: 60) == 60)
        #expect(TableMetrics.placeholderHeight(measured: nil, estimate: -1) == 40.04)
        #expect(TableMetrics.viewHeight(style: .plain, section: 0, header: true, hasLabels: false) == 28)
        #expect(TableMetrics.viewHeight(style: .grouped, section: 0, header: true, hasLabels: true) == 55.5)
        #expect(TableMetrics.viewHeight(style: .grouped, section: 1, header: true, hasLabels: true) == 38)
        #expect(TableMetrics.viewHeight(style: .grouped, section: 1, header: true, hasLabels: true, hasDetail: true) == 52.5)
        #expect(TableMetrics.viewHeight(style: .grouped, section: 0, header: true, hasLabels: true, hasDetail: true) == 70)
        #expect(TableMetrics.viewHeight(style: .grouped, section: 1, header: false, hasLabels: true) == 30)
        #expect(TableMetrics.viewHeight(style: .grouped, section: 0, header: true, hasLabels: false) == 17.5)
    }
}

@Suite struct ListUpdateTests {
    @Test func insertAndDeleteRows() throws {
        var update = ListUpdate()
        update.deletedRows = [RowPath(section: 0, row: 1)]
        update.insertedRows = [RowPath(section: 0, row: 0)]
        try update.validate(before: [3], after: [3])
        let map = update.rowMap(before: [3], after: [3])
        #expect(map[RowPath(section: 0, row: 0)] == RowPath(section: 0, row: 1))
        #expect(map[RowPath(section: 0, row: 1)] == nil)
        #expect(map[RowPath(section: 0, row: 2)] == RowPath(section: 0, row: 2))
    }

    @Test func wrongCountsAreCaught() {
        var update = ListUpdate()
        update.insertedRows = [RowPath(section: 0, row: 0)]
        #expect(throws: ListUpdate.Inconsistency.self) { try update.validate(before: [3], after: [3]) }
        #expect(throws: ListUpdate.Inconsistency.self) { try ListUpdate().validate(before: [3], after: [3, 1]) }
        var out = ListUpdate()
        out.deletedRows = [RowPath(section: 0, row: 5)]
        #expect(throws: ListUpdate.Inconsistency.self) { try out.validate(before: [3], after: [2]) }
    }

    @Test func sections() throws {
        var update = ListUpdate()
        update.deletedSections = [0]
        update.insertedSections = [1]
        try update.validate(before: [2, 3], after: [3, 4])
        #expect(update.sectionMap(before: 2, after: 2) == [nil, 0])
        let map = update.rowMap(before: [2, 3], after: [3, 4])
        #expect(map[RowPath(section: 1, row: 2)] == RowPath(section: 0, row: 2))
        #expect(map[RowPath(section: 0, row: 0)] == nil)
    }

    @Test func moves() throws {
        var update = ListUpdate()
        update.movedRows = [(RowPath(section: 0, row: 0), RowPath(section: 1, row: 0))]
        try update.validate(before: [2, 1], after: [1, 2])
        let map = update.rowMap(before: [2, 1], after: [1, 2])
        #expect(map[RowPath(section: 0, row: 0)] == RowPath(section: 1, row: 0))
        #expect(map[RowPath(section: 0, row: 1)] == RowPath(section: 0, row: 0))
        #expect(map[RowPath(section: 1, row: 0)] == RowPath(section: 1, row: 1))
        var sections = ListUpdate()
        sections.movedSections = [(0, 2)]
        #expect(sections.sectionMap(before: 3, after: 3) == [2, 0, 1])
    }

    @Test func reloads() throws {
        var update = ListUpdate()
        update.reloadedRows = [RowPath(section: 0, row: 1)]
        try update.validate(before: [3], after: [3])
        let map = update.rowMap(before: [3], after: [3])
        #expect(map[RowPath(section: 0, row: 1)] == nil)
        #expect(map[RowPath(section: 0, row: 2)] == RowPath(section: 0, row: 2))
    }
}

// Read from a 320 by 44 point cell on Mac Catalyst 27.0.
@Suite struct CellLayoutTests {
    let bounds = CGRect(x: 0, y: 0, width: 320, height: 44)

    @Test func standardAccessories() {
        #expect(CellLayout.frames(in: bounds, accessoryType: 0, accessoryViewSize: nil).content.width == 320)
        #expect(CellLayout.frames(in: bounds, accessoryType: 1, accessoryViewSize: nil).content.width == 301.5)
        #expect(CellLayout.frames(in: bounds, accessoryType: 2, accessoryViewSize: nil).content.width == 269.5)
        #expect(CellLayout.frames(in: bounds, accessoryType: 3, accessoryViewSize: nil).content.width == 288)
        #expect(CellLayout.frames(in: bounds, accessoryType: 4, accessoryViewSize: nil).content.width == 288)
        #expect(CellLayout.frames(in: bounds, accessoryType: 99, accessoryViewSize: nil).accessory == nil)
    }

    @Test func accessoryView() {
        let frames = CellLayout.frames(in: bounds, accessoryType: 1, accessoryViewSize: CGSize(width: 30, height: 20))
        #expect(frames.accessory == CGRect(x: 282, y: 12, width: 30, height: 20))
        #expect(frames.content == CGRect(x: 0, y: 0, width: 282, height: 44))
    }

    @Test func partsInATable() {
        func parts(_ type: Int) -> CellLayout.Parts { CellLayout.parts(in: bounds, accessoryType: type, accessoryViewSize: nil, margin: 16) }
        #expect(parts(0) == CellLayout.Parts(content: bounds))
        #expect(parts(1).mark == CGRect(x: 293.5, y: 15, width: 10.5, height: 14) && parts(1).content.width == 293.5)
        #expect(parts(2).detailButton == CGRect(x: 260.5, y: 9, width: 26, height: 26) && parts(2).content.width == 261.5)
        #expect(parts(3).mark == CGRect(x: 282.5, y: 13, width: 19, height: 18) && parts(3).content.width == 280)
        #expect(parts(4).detailButton == CGRect(x: 279, y: 9, width: 26, height: 26) && parts(4).content.width == 280)
        let view = CellLayout.parts(in: bounds, accessoryType: 3, accessoryViewSize: CGSize(width: 30, height: 20), margin: 16)
        #expect(view.accessoryView == CGRect(x: 274, y: 12, width: 30, height: 20) && view.mark == nil && view.content.width == 274)
    }

    @Test func partsWhileEditing() {
        let parts = CellLayout.parts(in: bounds, accessoryType: 0, accessoryViewSize: nil, margin: 16, editControlSize: CGSize(width: 26, height: 26),
                                     indents: true, reorderControlWidth: 27)
        #expect(parts.editControl == CGRect(x: 15, y: 8, width: 26, height: 26))
        #expect(parts.reorderControl == CGRect(x: 277, y: 0, width: 27, height: 44))
        #expect(parts.content == CGRect(x: 40, y: 0, width: 237, height: 44))
        #expect(CellLayout.parts(in: bounds, accessoryType: 0, accessoryViewSize: nil, margin: 16, indents: true).content.minX == 40)
    }
}

/// A cell's parts while it is edited, with an accessory, and from right to left; read on Mac Catalyst 27.0.
@Suite struct EditedCellLayoutTests {
    let bounds = CGRect(x: 0, y: 0, width: 400, height: 44)

    func parts(margin: CGFloat = 16, reserved: CGFloat = 0) -> CellLayout.Parts {
        CellLayout.parts(in: bounds, accessoryType: 1, accessoryViewSize: nil, margin: margin, leadingMargin: margin, reserved: reserved,
                         editControlSize: CGSize(width: 26, height: 26), indents: true, reorderControlWidth: 27)
    }

    @Test func aLineStandsBeforeTheReorderControl() {
        #expect(parts().reorderControl?.minX == 357 && parts().reorderLine == CGRect(x: 348, y: 0, width: 1, height: 44))
        #expect(parts().mark?.minX == 329.5 && parts().content == CGRect(x: 40, y: 0, width: 289.5, height: 44))
        let plain = CellLayout.parts(in: bounds, accessoryType: 0, accessoryViewSize: nil, margin: 16, reorderControlWidth: 27)
        #expect(plain.reorderLine == nil)
    }

    @Test func aWiderMarginMovesTheEditControl() {
        #expect(parts(margin: 18).editControl?.minX == 17 && parts(margin: 18).content.minX == 42)
        #expect(parts(margin: 50).editControl?.minX == 49 && parts(margin: 50).content.minX == 74)
    }

    @Test func rightToLeftIsTheMirrorImage() {
        let turned = parts().mirrored(in: bounds)
        #expect(turned.content == CGRect(x: 70.5, y: 0, width: 289.5, height: 44))
        #expect(turned.reorderControl?.minX == 16 && turned.reorderLine?.minX == 51 && turned.mark?.minX == 60 && turned.editControl?.minX == 359)
    }
}

/// Where the labels of a header or footer stand, with lines of 21 and 17 points; read on Mac Catalyst 27.0.
@Suite struct HeaderLabelTopTests {
    @Test func tops() {
        func tops(_ style: TableStyle?, header: Bool = true, height: CGFloat, detail: CGFloat? = nil) -> (text: CGFloat, detail: CGFloat?) {
            TableMetrics.labelTops(style: style, section: 1, header: header, height: height, text: 21, detail: detail)
        }
        #expect(tops(.plain, height: 28).text == 4 && tops(.plain, height: 40).text == 10)
        #expect(tops(nil, height: 40).text == 9.5 && tops(nil, height: 28).text == -2.5)
        #expect(tops(.plain, height: 28, detail: 17).detail == nil && tops(nil, height: 28, detail: 17).detail == nil)
    }
}

struct TableMoveTests {
    /// Two sections of three rows of 40 points, the second with a header of 20.
    let layout = TableLayout(width: 320, sections: [
        TableLayout.Section(rowHeights: [40, 40, 40]),
        TableLayout.Section(headerHeight: 20, rowHeights: [40, 40, 40]),
        TableLayout.Section(headerHeight: 20, rowHeights: [], footerHeight: 10),
    ])
    func path(_ section: Int, _ row: Int) -> RowPath { RowPath(section: section, row: row) }

    @Test func targetsWithinASection() {
        #expect([-10, 10, 50, 90, 119].map { layout.moveTarget(of: path(0, 1), toward: $0) } == [path(0, 0), path(0, 0), path(0, 1), path(0, 2), path(0, 2)])
        #expect(layout.moveTarget(of: path(1, 2), toward: 130) == path(1, 0))
    }

    @Test func targetsInOtherSections() {
        // The header at 120, then rows from 140; the empty section from 260 to 290.
        #expect([130, 150, 170, 250].map { layout.moveTarget(of: path(0, 1), toward: $0) } == [path(1, 0), path(1, 0), path(1, 1), path(1, 3)])
        #expect([90, 110].map { layout.moveTarget(of: path(1, 1), toward: $0) } == [path(0, 2), path(0, 3)])
        #expect([265, 285, 900].map { layout.moveTarget(of: path(0, 1), toward: $0) } == [path(2, 0), path(2, 0), path(2, 0)])
        #expect(TableLayout(width: 320, sections: []).moveTarget(of: path(0, 0), toward: 5) == path(0, 0))
    }

    @Test func roomForTheMovedRow() {
        func offsets(_ source: RowPath, _ target: RowPath, _ paths: [RowPath]) -> [CGFloat] {
            paths.map { layout.moveOffset(of: $0, moving: source, to: target) }
        }
        let first = [path(0, 0), path(0, 1), path(0, 2)]
        #expect(offsets(path(0, 0), path(0, 1), first) == [0, -40, 0])
        #expect(offsets(path(0, 2), path(0, 0), first) == [40, 40, 0])
        #expect(offsets(path(0, 1), path(0, 1), first) == [0, 0, 0])
        // Into the next section and back: the header between moves too.
        #expect(offsets(path(0, 2), path(1, 1), [path(1, -1), path(1, 0), path(1, 1)]) == [-40, -40, 0])
        #expect(offsets(path(1, 0), path(0, 2), [path(0, 1), path(0, 2), path(1, -1), path(1, 1)]) == [0, 40, 40, 0])
    }
}
