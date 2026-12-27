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
    }

    @Test func whatAnItemHas() {
        let menu = make()
        let missing: MenuItemDataFlags = [.cfString, .iconID, .iconHandle, .submenuID, .submenu, .virtualKey]
        #expect(menu.available(everything, item: 1) == MenuItemDataFlags.ofItem.subtracting(missing))
        menu[1].setText("Öffnen")
        menu[1].icon = 3
        menu[1].submenuID = 200
        menu[1].attributes.insert(.useVirtualKey)
        #expect(menu.available(everything, item: 1) == MenuItemDataFlags.ofItem.subtracting([.text, .iconHandle]))
        #expect(!MenuItemDataFlags.ofItem.contains(.attributedText) && !MenuItemDataFlags.ofItem.contains(.font))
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
