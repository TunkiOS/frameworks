import Testing
import GraphiteEvents
@testable import HIToolboxPrivate

/// The Keyboard Layout API's catalog. The 2002 Keyboard Layout Services
/// reference says every system has the U.S. layout, identifier 0, and
/// lists the property tags and what each holds.
@Suite struct KeyboardLayoutCatalogTests {

    @Test func theUSLayoutIsTheOnlyOne() {
        #expect(KeyboardLayoutCatalog.layouts.count == 1)
        #expect(KeyboardLayoutCatalog.contains(index: 0))
        #expect(!KeyboardLayoutCatalog.contains(index: 1))
        #expect(!KeyboardLayoutCatalog.contains(index: -1))
        #expect(KeyboardLayoutCatalog.index(identifier: 0) == 0)
        #expect(KeyboardLayoutCatalog.index(identifier: 1) == nil)
    }

    @Test func aLayoutIsFoundByItsExactName() {
        #expect(KeyboardLayoutCatalog.index(named: "U.S.") == 0)
        #expect(KeyboardLayoutCatalog.index(named: "u.s.") == nil)
        #expect(KeyboardLayoutCatalog.index(named: "") == nil)
    }

    @Test func numbersAndNamesComeByTag() {
        #expect(KeyboardLayoutCatalog.property(2, ofLayoutAt: 0) == .number(0))
        #expect(KeyboardLayoutCatalog.property(4, ofLayoutAt: 0) == .text("U.S."))
        #expect(KeyboardLayoutCatalog.property(5, ofLayoutAt: 0) == .text("U.S."))
        #expect(KeyboardLayoutCatalog.property(6, ofLayoutAt: 0) == .number(0))
        #expect(KeyboardLayoutCatalog.property(9, ofLayoutAt: 0) == .number(0))
    }

    @Test func theLayoutHasUnicodeDataAndNoKCHR() {
        #expect(KeyboardLayoutCatalog.property(7, ofLayoutAt: 0) == .number(2))
        #expect(KeyboardLayoutCatalog.property(0, ofLayoutAt: 0) == .nothing)
        #expect(KeyboardLayoutCatalog.property(3, ofLayoutAt: 0) == .nothing)
        #expect(KeyboardLayoutCatalog.property(1, ofLayoutAt: 0) == .data(KeyboardLayout.us.unicodeLayoutBytes))
    }

    @Test func unknownTagsAndLayoutsHaveNoProperty() {
        #expect(KeyboardLayoutCatalog.property(8, ofLayoutAt: 0) == nil)
        #expect(KeyboardLayoutCatalog.property(100, ofLayoutAt: 0) == nil)
        #expect(KeyboardLayoutCatalog.property(2, ofLayoutAt: 1) == nil)
    }
}
