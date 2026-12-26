import Testing
@testable import UIKitPrivate
import Foundation

@Suite struct ListCellLayoutTests {
    private func accessory(_ width: CGFloat, _ height: CGFloat, slot: CGFloat = 24) -> ListCellLayout.Accessory {
        ListCellLayout.Accessory(size: CGSize(width: width, height: height), slot: slot)
    }

    @Test func accessoriesOfARow() {
        let layout = ListCellLayout(size: CGSize(width: 320, height: 50.5), leading: [accessory(14, 14, slot: 0)],
                                    trailing: [accessory(18, 21, slot: 0), accessory(19, 18), accessory(26, 26), accessory(14, 14, slot: 0)], margin: 16)
        #expect(layout.leading == [CGRect(x: 16, y: 18.5, width: 14, height: 14)])
        #expect(layout.trailing == [CGRect(x: 200, y: 15, width: 18, height: 21), CGRect(x: 228.5, y: 16.5, width: 19, height: 18),
                                    CGRect(x: 257, y: 12.5, width: 26, height: 26), CGRect(x: 290, y: 18.5, width: 14, height: 14)])
        #expect(layout.content == CGRect(x: 30, y: 0, width: 170, height: 50.5))
    }

    @Test func accessoriesWhileEditing() {
        let layout = ListCellLayout(size: CGSize(width: 320, height: 73.5), leading: [accessory(26, 26), accessory(26, 26), accessory(22, 11)],
                                    trailing: [accessory(19, 18), accessory(27, 15)], dividesLast: true, margin: 16)
        #expect(layout.leading == [CGRect(x: 15, y: 24, width: 26, height: 26), CGRect(x: 55, y: 24, width: 26, height: 26),
                                   CGRect(x: 97, y: 31.5, width: 22, height: 11)])
        #expect(layout.divider == CGRect(x: 271, y: 0, width: 1, height: 73.5))
        #expect(layout.trailing == [CGRect(x: 241.5, y: 28, width: 19, height: 18), CGRect(x: 278.5, y: 29.5, width: 27, height: 15)])
        #expect(layout.content == CGRect(x: 120, y: 0, width: 119, height: 73.5))
    }

    @Test func indentation() {
        let size = CGSize(width: 320, height: 50)
        #expect(ListCellLayout(size: size, leading: [], trailing: [], margin: 16, indent: 20).content == CGRect(x: 20, y: 0, width: 300, height: 50))
        let moved = ListCellLayout(size: size, leading: [accessory(14, 14, slot: 0)], trailing: [], margin: 16, indent: 20)
        #expect(moved.leading[0].minX == 36 && moved.content.minX == 50)
        let still = ListCellLayout(size: size, leading: [accessory(14, 14, slot: 0)], trailing: [], margin: 16, indent: 20, indentsAccessories: false)
        #expect(still.leading[0].minX == 16 && still.content.minX == 50)
    }

    @Test func separators() {
        func lines(_ appearance: ListSectionMetrics.Appearance) -> [[ListSeparators.Line]] {
            (0..<3).map { let found = ListSeparators.of(row: $0, rows: 3, appearance: appearance); return [found.top, found.bottom] }
        }
        #expect(lines(.plain) == [[.none, .inset], [.none, .inset], [.none, .inset]])
        #expect(lines(.grouped) == [[.full, .inset], [.none, .inset], [.none, .full]])
        #expect(lines(.insetGrouped) == [[.none, .inset], [.none, .inset], [.none, .none]])
        #expect(lines(.sidebar).allSatisfy { $0 == [.none, .none] })
        let row = CGRect(x: 16, y: 35, width: 288, height: 50.5)
        #expect(ListSeparators.frame(.inset, atTop: false, row: row, insets: (46, 16)) == CGRect(x: 62, y: 84.5, width: 226, height: 1))
        #expect(ListSeparators.frame(.full, atTop: true, row: row, insets: (46, 16)) == CGRect(x: 16, y: 35, width: 288, height: 1))
        #expect(ListSeparators.frame(.none, atTop: true, row: row, insets: (0, 0)) == nil)
    }
}

@Suite struct ListSeparatorEndsTests {
    @Test func headersAndFootersTakeLines() {
        func lines(_ appearance: ListSectionMetrics.Appearance) -> [[ListSeparators.Line]] {
            (0..<3).map {
                let found = ListSeparators.of(row: $0, rows: 3, appearance: appearance, startsWithHeader: true, endsWithFooter: true)
                return [found.top, found.bottom]
            }
        }
        #expect(lines(.plain) == [[.none, .none], [.none, .inset], [.none, .none]])
        #expect(lines(.grouped) == [[.none, .none], [.full, .inset], [.none, .full]])
        #expect(lines(.insetGrouped) == [[.none, .none], [.none, .inset], [.none, .none]])
    }
}
