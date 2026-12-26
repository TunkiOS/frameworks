import Testing
@testable import UIKitPrivate
import Foundation

@Suite struct TableSeparatorsTests {
    private func lines(_ style: TableStyle, _ row: Int, ends: Bool = false) -> TableSeparators {
        TableSeparators.of(row: row, rows: 3, style: style, endsWithView: ends)
    }

    @Test func linesByStyle() {
        let bounds = CGRect(x: 0, y: 0, width: 320, height: 44)
        func frame(_ line: TableSeparators.Line, top: Bool = false) -> CGRect? {
            TableSeparators.frame(line, atTop: top, in: bounds, leading: 16, trailing: 8)
        }
        let inset = CGRect(x: 16, y: 43, width: 296, height: 1), full = CGRect(x: 0, y: 43, width: 320, height: 1)
        // Plain: under every row, but for the last before a header or footer.
        #expect(frame(lines(.plain, 0).bottom) == inset && frame(lines(.plain, 0).top, top: true) == nil)
        #expect(frame(lines(.plain, 2).bottom) == inset && frame(lines(.plain, 2, ends: true).bottom) == nil)
        // Grouped: full lines around the section.
        #expect(frame(lines(.grouped, 0).top, top: true) == CGRect(x: 0, y: 0, width: 320, height: 1))
        #expect(frame(lines(.grouped, 1).bottom) == inset && frame(lines(.grouped, 2).bottom) == full)
        // Inset grouped: only between rows.
        #expect(frame(lines(.insetGrouped, 0).top, top: true) == nil && frame(lines(.insetGrouped, 0).bottom) == inset)
        #expect(frame(lines(.insetGrouped, 2).bottom) == nil)
    }

    @Test func insets() {
        func ends(_ given: (CGFloat, CGFloat)?, _ fromMargins: Bool) -> [CGFloat] {
            let found = TableSeparators.insets(given: given.map { (left: $0.0, right: $0.1) }, fromMargins: fromMargins, margins: (left: 8, right: 8))
            return [found.left, found.right]
        }
        #expect(ends((30, 10), false) == [30, 10])
        #expect(ends((30, 10), true) == [38, 18])
        #expect(ends(nil, false) == [16, 8])
        #expect(ends((0, 0), false) == [0, 0])
        #expect(ends((-1, -1), false) == [16, 8])
    }
}
