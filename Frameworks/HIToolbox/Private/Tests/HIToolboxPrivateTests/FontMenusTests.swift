import Testing
import GraphiteCore
import GraphiteMenus
@testable import HIToolboxPrivate

@Suite struct FontMenusTests {

    private func family(_ number: Int16, _ name: String, _ styles: [Int16] = [0]) -> FontMenuFamily {
        FontMenuFamily(number: number, name: Array(name.utf8), styles: styles)
    }

    private func menu(_ items: String = "") -> MenuModel {
        let model = MenuModel(address: 0x1000, menuID: 130)
        model.insert(classic: Array(items.utf8), after: 0)
        return model
    }

    @Test func familiesAreInTheOrderOfTheirNames() {
        let shown = FontMenuFamily.shown([family(20, "Times"), family(3, "geneva"), family(900, ".Hidden"), family(901, "%Old"), family(902, ""),
                                          family(4, "Monaco")])
        #expect(shown.map(\.number) == [3, 4, 20])
    }

    @Test func stylesHaveNames() {
        #expect(FontMenuFamily.name(ofStyle: 0) == "Plain")
        #expect(FontMenuFamily.name(ofStyle: 3) == "Bold Italic")
        #expect(FontMenuFamily.name(ofStyle: 32) == "Condensed")
    }

    @Test func fontsGoAfterAnItem() {
        let model = menu("Other…;Show Fonts")
        let submenus = model.insertFonts([family(20, "Times", [0, 1]), family(3, "Geneva")], after: 1, firstSubmenuID: nil, generation: 7)
        #expect(submenus.isEmpty && model.count == 4)
        #expect(model[2].text == "Geneva" && model[3].text == "Times" && model[3].submenuID == 0)
        #expect(model.fontItems == [2, 3])
        #expect(model.fontChoice(of: 3) == FontChoice(family: 20))
        #expect(model.fontChoice(of: 1) == nil && model.fontChoice(of: 9) == nil)
        #expect(model.standardFonts == StandardFontMenu(generation: 7, after: 1, firstSubmenuID: nil))
    }

    @Test func familiesOfSeveralStylesGetSubmenus() {
        let model = menu()
        let times = family(20, "Times", [0, 1, 2]), courier = family(22, "Courier", [0, 1])
        let submenus = model.insertFonts([times, family(3, "Geneva"), courier], after: 0, firstSubmenuID: 200, generation: 1)
        #expect(submenus == [FontSubmenu(menuID: 200, family: courier), FontSubmenu(menuID: 201, family: times)])
        #expect((1...3).map { model[$0].submenuID } == [200, 0, 201])
        #expect(model.standardFonts?.submenuIDs == [200, 201])

        let styles = menu()
        styles.insertStyles(of: times)
        #expect(styles.count == 3 && styles[1].text == "Plain" && styles[3].text == "Italic")
        #expect(styles.fontChoice(of: 2) == FontChoice(family: 20, style: 1))
    }

    @Test func submenuIDsRunOut() {
        let submenus = menu().insertFonts([family(1, "A", [0, 1]), family(2, "B", [0, 1])], after: 0, firstSubmenuID: .max, generation: 1)
        #expect(submenus.map(\.menuID) == [.max])
    }

    @Test func itemsKeepTheirFontsWhenOthersMove() {
        let model = menu()
        _ = model.insertFonts([family(3, "Geneva"), family(20, "Times")], after: 0, firstSubmenuID: nil, generation: 1)
        model.insert(classic: Array("First;-".utf8), after: 0)
        #expect(model.fontItems == [3, 4] && model.fontChoice(of: 4)?.family == 20)
    }

    @Test func oneFamilyIsChecked() {
        let model = menu("Other")
        model[1].mark = .checkmark
        _ = model.insertFonts([family(3, "Geneva"), family(20, "Times")], after: 1, firstSubmenuID: nil, generation: 1)
        model.checkFont(20)
        #expect((1...3).map { model[$0].mark } == [.checkmark, .none, .checkmark])
        model.checkFont(3)
        #expect((2...3).map { model[$0].mark } == [.checkmark, .none])
        model.checkFont(nil)
        #expect((1...3).map { model[$0].mark } == [.checkmark, .none, .none], "the program's own item is left alone")
    }
}
