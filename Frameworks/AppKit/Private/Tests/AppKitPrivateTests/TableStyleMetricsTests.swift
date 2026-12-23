import Testing
import AppKitPrivate

/// The measurements of table styles, as observed on macOS 27.0.
struct TableStyleMetricsTests {
    @Test func plainIsTighterThanInset() {
        let plain = TableStyleMetrics(effectiveStyle: 1), inset = TableStyleMetrics(effectiveStyle: 3)
        #expect(plain.rowHeight == 17 && plain.headerHeight == 25 && plain.topPadding == 0)
        #expect(inset.rowHeight == 24 && inset.topPadding == 5 && inset.rowBackgroundInset == 10 && inset.usesUniformInsets)
    }

    @Test func sourceLists() {
        let list = TableStyleMetrics(effectiveStyle: 5)
        #expect(list.groupRowHeight == 19 && list.topPadding == 10 && list.selectionMaterial == 4 && !list.usesUniformInsets)
    }

    @Test func newerLookIsRounder() {
        #expect(TableStyleMetrics(effectiveStyle: 3).cornerRadius == 5)
        #expect(TableStyleMetrics(effectiveStyle: 3, newerLook: true).cornerRadius == 8)
    }

    @Test func valuesAreNamedForTheirProperties() {
        let values = TableStyleMetrics(effectiveStyle: 1).values
        #expect(values["rowHeight"] == 17 && values["indentationPerLevel"] == 16)
    }

    @Test func stylesAndNames() {
        #expect([0, 1, 2, 3, 4, 5, 6].map(TableStyleMetrics.tableViewStyle) == [-1, 4, 1, 2, 2, 3, -1])
        #expect(TableStyleMetrics.names(effectiveStyle: 4) == ("InsetFullWidth", "Inset"))
        #expect(TableStyleMetrics.names(effectiveStyle: 7) == ("NSTableViewEffectiveStyle(7)", "Private"))
    }
}
