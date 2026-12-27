// What Menus.h says of the flags of a MenuItemDataRec.

import GraphiteCore
import GraphiteMenus
@testable import HIToolboxPrivate
import Testing

@Suite struct MenuItemDataTests {

    private func make() -> MenuModel {
        let menu = MenuModel(address: 1, menuID: 128, title: PascalString("File"))
        menu.insert(classic: Array("Open".utf8), after: 0)
        return menu
    }

    private let everything = MenuItemDataFlags(rawValue: .max)

    @Test func whatAMenuHas() {
        let menu = make()
        #expect(menu.available(everything, item: 0) == [.text, .enabled, .refCon, .attributes, .properties])
        menu.menu.setTitle("Datei")
        #expect(menu.available([.text, .cfString, .mark], item: 0) == .cfString)
        #expect(menu.available(.text, item: 0) == .text)
        menu.font = 9
        #expect(menu.available([.font, .attributedText], item: 0) == .font)
    }

    @Test func whatAnItemHas() {
        let menu = make()
        let missing: MenuItemDataFlags = [.cfString, .iconID, .iconHandle, .submenuID, .submenu, .virtualKey, .attributedText, .font]
        #expect(menu.available(everything, item: 1) == MenuItemDataFlags.ofItem.subtracting(missing))
        menu[1].setText("Öffnen")
        menu[1].icon = 3
        menu[1].submenuID = 200
        menu[1].attributes.insert(.useVirtualKey)
        #expect(menu.available(everything, item: 1) == MenuItemDataFlags.ofItem.subtracting([.text, .iconHandle, .attributedText, .font]))
        var references = menu.references(of: 1)
        references.attributedText = 7
        references.font = 8
        menu.setReferences(references, of: 1)
        #expect(menu.available([.font, .attributedText], item: 1) == [.font, .attributedText])
    }

    @Test func aCopyOfAnItemKeepsAllButItsViews() {
        var references = MenuItemReferences()
        references.font = 1
        references.viewClass = 2
        references.viewEvent = 3
        references.views = [4: 5]
        #expect(references.shared == [1, 2, 3] && references.retained == [1, 2, 3, 5])
        #expect(references.copy.views.isEmpty && references.copy.retained == references.shared)
    }

    @Test func aViewIsFoundInItsMenu() {
        let list = MenuList(), menu = make()
        menu.insert(classic: Array("Close".utf8), after: 1)
        list.add(menu)
        var references = menu.references(of: 2)
        references.views = [2: 40]
        menu.setReferences(references, of: 2)
        #expect(list.item(withView: 40)?.item == 2 && list.item(withView: 41) == nil)
        // The number is the item's now.
        menu.remove(from: 1, count: 1)
        #expect(list.item(withView: 40)?.item == 1)
    }

    @Test func properties() {
        let menu = make()
        let key = MenuPropertyKey(creator: "abcd", tag: "size"), other = MenuPropertyKey(creator: "abcd", tag: "kind")
        menu[1].properties[key] = MenuProperty(data: [1], attributes: 1)
        menu.add([key: [2, 3], other: [4]], to: 1)
        #expect(menu.properties(of: 1) == [key: MenuProperty(data: [2, 3], attributes: 1), other: MenuProperty(data: [4])])
        menu.add([key: [5]], to: 0)
        #expect(menu.properties(of: 0) == [key: MenuProperty(data: [5])])
    }
}
