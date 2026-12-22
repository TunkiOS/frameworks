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
        let layout = TableLayout.styled(.insetGrouped, width: 320, sections: sections(.insetGrouped, titles: false))
        #expect(layout.rect(forRow: RowPath(section: 0, row: 0)) == CGRect(x: 8, y: 35, width: 304, height: 44))
        #expect(layout.contentHeight == 327.5)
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
}
