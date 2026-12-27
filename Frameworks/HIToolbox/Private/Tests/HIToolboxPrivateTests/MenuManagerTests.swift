import Testing
import GraphiteCore
import GraphiteMenus
@testable import HIToolboxPrivate

@Suite struct MenuManagerTests {

    private func menu(_ address: UInt, id: Int16, _ items: String = "", in list: MenuList) -> MenuModel {
        let model = MenuModel(address: address, menuID: id, title: PascalString(bytes: Array("Menu \(id)".utf8)))
        model.insert(classic: Array(items.utf8), after: 0)
        list.add(model)
        return model
    }

    @Test func statusCodes() {
        #expect(MenuStatus.propertyInvalid == -5603 && MenuStatus.propertyNotFound == -5604)
        #expect(MenuStatus.menuNotFound == -5620 && MenuStatus.itemNotFound == -5622 && MenuStatus.menuInvalid == -5623)
        #expect(submenuCommandCharacter == 27 && MenuList.barHeight == 22)
    }

    @Test func itemsAreNumberedFromOne() {
        let list = MenuList()
        let file = menu(0x1000, id: 128, "New/N;Open…/O;(-;Quit/Q", in: list)
        #expect(file.count == 4)
        #expect(!file.contains(0) && file.contains(1) && file.contains(4) && !file.contains(5))
        #expect(file[1].text == "New" && file[1].key == UInt8(ascii: "N"))
        #expect(file[3].isSeparator && !file[3].isEnabled)
        #expect(file.references.count == 4, "every item has its references")
    }

    @Test func insertingAfterAnItem() {
        let list = MenuList()
        let edit = menu(0x1000, id: 129, "Cut;Paste", in: list)
        #expect(edit.insert(classic: Array("Copy".utf8), after: 1) == 2)
        #expect(edit.insert(classic: Array("Undo;-".utf8), after: 0) == 1)
        #expect(edit.menu.items.map { MacRoman.decode($0.text.bytes) } == ["Undo", "-", "Cut", "Copy", "Paste"])
        #expect(edit.insert(MenuModel.classicItems(Array("Select All".utf8)), after: 99) == 6, "past the end is the end")
        #expect(MenuModel.classicItems([]).isEmpty && MenuModel.classicItems(Array(";".utf8)).count == 2)
        let plain = MenuModel.plainItem(Array("(Not disabled".utf8))
        #expect(plain.isEnabled && plain.text == "(Not disabled" && plain.attributes.contains(.ignoreMeta))
    }

    // The 2009 Menu Manager reference: inserting a menu in the menu list
    // increments its reference count, and removing it decrements that.
    @Test func theListOwnsItsMenus() {
        let list = MenuList()
        var owners: [UInt: Int] = [:]
        list.ownershipHandler = { inserted, removed in
            for address in inserted { owners[address, default: 0] += 1 }
            for address in removed { owners[address, default: 0] -= 1 }
        }
        let file = menu(0x1000, id: 128, "New", in: list), edit = menu(0x2000, id: 129, "Cut", in: list)
        let sizes = menu(0x3000, id: 130, "9", in: list)
        list.insert(file, beforeID: 0)
        list.insert(file, beforeID: 0)
        list.insert(edit, beforeID: 128)
        list.insert(sizes, beforeID: -1)
        #expect(owners == [0x1000: 1, 0x2000: 1, 0x3000: 1], "one in the list already isn't counted again")
        #expect(list.barMenus.map(\.address) == [0x2000, 0x1000])
        list.delete(menuID: 129)
        list.delete(menuID: 999)
        #expect(owners == [0x1000: 1, 0x2000: 0, 0x3000: 1])
        list.clear()
        #expect(owners.values.allSatisfy { $0 == 0 })
    }

    @Test func removingItems() {
        let list = MenuList()
        let model = menu(0x1000, id: 1, "A;B;C;D", in: list)
        var references = MenuItemReferences()
        references.iconHandle = 0x2000
        model.setReferences(references, of: 2)
        let removed = model.remove(from: 2, count: 2)
        #expect(removed.map(\.iconHandle) == [0x2000, 0])
        #expect(model.menu.items.map(\.text) == ["A", "D"])
        #expect(model.remove(from: 2, count: 10).count == 1 && model.count == 1)
        #expect(model.remove(from: 0, count: 1).isEmpty && model.remove(from: 5, count: 1).isEmpty)
    }

    @Test func enablingTheMenuAndItsItems() {
        let list = MenuList()
        let model = menu(0x1000, id: 1, "A;B", in: list)
        model.setEnabled(false, item: 0)
        #expect(!model.isEnabled(item: 0) && model.isEnabled(item: 1), "item 0 is the title alone")
        model.setEnabled(false, item: 1)
        model.setEnabled(false, item: 2)
        #expect(!model.hasEnabledItems && !model.isEnabled(item: 3))
        model.setAllEnabled(true)
        #expect(model.isEnabled(item: 0) && model.isEnabled(item: 1) && model.isEnabled(item: 2))
    }

    @Test func commandCharacters() {
        let list = MenuList()
        let model = menu(0x1000, id: 1, "Cut/X;Size", in: list)
        #expect(model.commandCharacter(of: 1) == UInt16(UInt8(ascii: "X")) && model.commandCharacter(of: 2) == 0)
        // The classic's way to a submenu: its ID in the mark, then hMenuCmd.
        model[2].mark = MenuMark(rawValue: 9)
        model.setCommandCharacter(submenuCommandCharacter, of: 2)
        #expect(model[2].submenuID == 9 && model[2].mark == .none && model.commandCharacter(of: 2) == 27)
        model.setCommandCharacter(UInt16(UInt8(ascii: "c")), of: 1)
        #expect(model[1].key == UInt8(ascii: "c"))
    }

    @Test func theMenuList() {
        let list = MenuList()
        let apple = menu(0x1000, id: 1, in: list)
        let file = menu(0x2000, id: 128, in: list)
        let edit = menu(0x3000, id: 129, in: list)
        let fonts = menu(0x4000, id: 200, in: list)
        list.insert(file, beforeID: 0)
        list.insert(edit, beforeID: 0)
        list.insert(apple, beforeID: 128)
        list.insert(fonts, beforeID: -1)
        list.insert(file, beforeID: 1)
        #expect(list.barMenus.map(\.menu.menuID) == [1, 128, 129], "a menu already listed stays where it is")
        #expect(list.listed(menuID: 200) === fonts && list.listed(menuID: 7) == nil)
        list.insert(menu(0x5000, id: 130, in: list), beforeID: 999)
        #expect(list.barMenus.last?.menu.menuID == 130, "before an ID not in the bar is at the end")
        list.delete(menuID: 128)
        #expect(list.barMenus.map(\.menu.menuID) == [1, 129, 130])
        list.clear()
        #expect(list.listedMenus.isEmpty && list.model(at: 0x2000) === file, "the menus outlive the list")
    }

    @Test func aMenuThatGoesLeavesTheList() {
        let list = MenuList()
        let model = menu(0x1000, id: 128, in: list)
        list.insert(model, beforeID: 0)
        #expect(list.forget(0x1000) === model)
        #expect(list.model(at: 0x1000) == nil && list.listed(menuID: 128) == nil)
        #expect(list.forget(0x1000) == nil, "once")
    }

    @Test func commandSearchesGoThroughSubmenus() {
        let list = MenuList()
        let file = menu(0x1000, id: 128, "New;Open Recent;Close", in: list)
        let recent = menu(0x2000, id: 200, "One;Clear", in: list)
        file[1].commandID = "new "
        file[3].commandID = "clos"
        recent[2].commandID = "clos"
        var references = MenuItemReferences()
        references.submenu = recent.address
        file.setReferences(references, of: 2)
        list.insert(file, beforeID: 0)
        #expect(list.submenu(of: file, item: 2) === recent)
        let found = list.items(withCommandID: FourCharCode("clos").rawValue, from: nil)
        #expect(found.map { $0.menu.address } == [0x2000, 0x1000] && found.map(\.item) == [2, 3],
                "a submenu is searched where its parent item is")
        #expect(list.items(withCommandID: FourCharCode("clos").rawValue, from: recent).count == 1)
        #expect(list.items(withCommandID: 0, from: nil).isEmpty)
        // A submenu by ID resolves through the list once it is there.
        file[1].submenuID = 300
        #expect(list.submenu(of: file, item: 1) == nil)
        let more = menu(0x3000, id: 300, "X", in: list)
        list.insert(more, beforeID: -1)
        #expect(list.submenu(of: file, item: 1) === more)
    }

    @Test func menuKeys() {
        let list = MenuList()
        let file = menu(0x1000, id: 128, "New/N;Open…/o;Close/W", in: list)
        let edit = menu(0x2000, id: 129, "Undo/Z;Cut/X", in: list)
        list.insert(file, beforeID: 0)
        list.insert(edit, beforeID: 0)
        #expect(list.menuKey(UInt16(UInt8(ascii: "n"))) == 128 << 16 | 1, "letters match without case")
        #expect(list.hilitedMenuID == 128 && list.lastChoice == MenuSelection(menuID: 128, itemIndex: 1))
        #expect(list.menuKey(UInt16(UInt8(ascii: "O"))) == 128 << 16 | 2)
        #expect(list.menuKey(UInt16(UInt8(ascii: "x"))) == 129 << 16 | 2)
        file.setEnabled(false, item: 3)
        #expect(list.menuKey(UInt16(UInt8(ascii: "w"))) == 0 && list.lastChoice.isNone, "a disabled item answers no key")
        edit.setEnabled(false, item: 0)
        #expect(list.menuKey(UInt16(UInt8(ascii: "z"))) == 0, "nor does an item of a disabled menu")
        file[1].modifiers = .shift
        #expect(list.find(key: UInt16(UInt8(ascii: "N")), modifiers: .none) == nil)
        #expect(list.find(key: UInt16(UInt8(ascii: "N")), modifiers: .shift)?.item == 1)
        file[2].attributes.insert(.useVirtualKey)
        file[2].virtualKey = 31
        #expect(list.find(key: 31, virtual: true, modifiers: .none)?.item == 2)
        #expect(list.find(key: UInt16(UInt8(ascii: "o")), modifiers: .none) == nil, "a virtual key is not a character")
        file[2].attributes.insert(.hidden)
        #expect(list.find(key: 31, virtual: true, modifiers: .none) == nil)
        file[2].attributes.insert(.includeInCmdKeyMatching)
        #expect(list.find(key: 31, virtual: true, modifiers: .none)?.item == 2)
    }

    @Test func rootMenuSearches() {
        let list = MenuList()
        let bar = menu(0x1000, id: 128, "In the bar/B", in: list)
        let root = menu(0x2000, id: 0, "In the root/R", in: list)
        list.insert(bar, beforeID: 0)
        #expect(list.find(key: UInt16(UInt8(ascii: "B")), modifiers: .none)?.menu === bar)
        list.rootMenu = root.address
        #expect(list.find(key: UInt16(UInt8(ascii: "B")), modifiers: .none) == nil)
        #expect(list.find(key: UInt16(UInt8(ascii: "R")), modifiers: .none)?.menu === root)
        list.forget(root.address)
        #expect(list.rootMenu == 0, "a root menu that goes away leaves the bar's")
    }

    @Test func invalidationAndSize() {
        let list = MenuList()
        let model = menu(0x1000, id: 1, "Short;A much longer item/L", in: list)
        #expect(model.isSizeInvalid && model.menu.width == nil)
        model.calculateSize()
        let width = model.menu.width ?? 0
        #expect(!model.isSizeInvalid && width > 0 && model.menu.height == 2 * 16)
        model.insert(classic: Array("An item longer than every other one".utf8), after: 2)
        #expect(model.isSizeInvalid)
        model.calculateSize()
        #expect((model.menu.width ?? 0) > width, "a longer item makes the menu wider")
        model.invalidate(from: 2, count: 5)
        #expect(Array(model.invalidItems) == [2, 3])
        model.clearInvalidItems()
        #expect(model.invalidItems.isEmpty)
    }

    @Test func theParentsOfASubmenu() {
        let list = MenuList()
        let menus = (1 ... 3).map { MenuModel(address: UInt($0) * 16, menuID: Int16($0)) }
        for menu in menus { list.add(menu) }
        menus[0].insert(classic: Array("One;Two".utf8), after: 0)
        menus[1].insert(classic: Array("Three".utf8), after: 0)
        #expect(list.parents(of: menus[2]).isEmpty)
        var references = MenuItemReferences()
        references.submenu = menus[2].address
        menus[0].setReferences(references, of: 2)
        menus[1].setReferences(references, of: 1)
        #expect(list.parents(of: menus[2]).map(\.address) == [16, 32])
    }

    @Test func resourcesNameItems() {
        let items = MenuModel.resourceItems(["Words", "", ".driver", "%hidden", "a;b/C"].map { Array($0.utf8) })
        #expect(items.map(\.displayText) == ["Words", "a;b/C"] && items.allSatisfy { $0.key == 0 })
    }

    @Test func aMenuBarResourceListsMenus() {
        #expect(MenuModel.menuBarIDs([0, 2, 0, 128, 0xFF, 0xFE]) == [128, -2])
        #expect(MenuModel.menuBarIDs([0, 0]) == [])
        #expect(MenuModel.menuBarIDs([0, 2, 0, 128]) == nil && MenuModel.menuBarIDs([]) == nil)
    }
}
