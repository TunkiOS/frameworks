import Testing
import GraphiteCore
import GraphiteControls
import GraphiteMenus
@testable import HIToolboxPrivate

// A pop-up button's values number its menu's items from 1, and it shows
// the chosen item's text. The range with no menu, 0 to 0, is our own.
@Suite struct PopupButtonTests {

    private func button() -> ControlModel {
        ControlModel(address: 1, window: 1,
                     control: Control(kind: .popUpMenu, bounds: Rect(top: 10, left: 20, bottom: 30, right: 160)))
    }

    private func sizes() -> Menu {
        let menu = Menu(menuID: 140, title: "Size")
        menu.append(classic: "Small;Medium;Large")
        return menu
    }

    @Test func theMenuGivesTheRangeAndTheText() {
        let made = button()
        #expect(made.isPopupButton && made.control.text.isEmpty)
        made.setPopupMenu(address: 0x1000, menu: sizes())
        #expect(made.popupMenu == 0x1000 && made.popupMenuID == 140)
        #expect(made.control.minimum == 1 && made.control.maximum == 3 && made.control.value == 1)
        #expect(made.control.text == Array("Small".utf8))
        made.control.value = 3
        made.syncPopup(with: sizes())
        #expect(made.control.text == Array("Large".utf8))
        // A shorter menu pulls the value in.
        let short = Menu(menuID: 141, title: "Short")
        short.append(classic: "Only")
        made.syncPopup(with: short)
        #expect(made.control.value == 1 && made.control.maximum == 1 && made.control.text == Array("Only".utf8))
        made.setPopupMenu(address: 0, menu: nil)
        #expect(made.control.maximum == 0 && made.control.value == 0 && made.control.text.isEmpty)
        #expect(made.popupMenuID == 140)
    }

    @Test func aChoiceIsTheValue() {
        let made = button()
        let menu = sizes()
        made.setPopupMenu(address: 0x1000, menu: menu)
        #expect(made.choosePopupItem(MenuSelection(menuID: 140, itemIndex: 2), from: menu))
        #expect(made.control.value == 2 && made.control.text == Array("Medium".utf8))
        #expect(!made.choosePopupItem(.none, from: menu) && made.control.value == 2)
        #expect(!made.choosePopupItem(MenuSelection(menuID: 140, itemIndex: 9), from: menu) && made.control.value == 2)
        // Another kind of control takes no choice.
        let plain = ControlModel(address: 2, window: 1, control: Control(kind: .button, bounds: .zero))
        let range = plain.control.maximum
        plain.syncPopup(with: menu)
        #expect(!plain.choosePopupItem(MenuSelection(menuID: 140, itemIndex: 2), from: menu))
        #expect(plain.control.maximum == range && plain.control.value == 0 && plain.control.text.isEmpty)
    }

    @Test func theMenuOpensAtTheButton() {
        #expect(button().popupCorner(origin: Point(v: 100, h: 50)) == Point(v: 110, h: 70))
    }

    @Test func theDataTags() {
        #expect(ControlDataTag.shape(of: ControlDataTag.popupMenu, for: .popUpMenu) == .pointer)
        #expect(ControlDataTag.shape(of: ControlDataTag.popupOwnedMenu, for: .popUpMenu) == .pointer)
        #expect(ControlDataTag.shape(of: ControlDataTag.popupMenuID, for: .popUpMenu) == .fixed(size: 2))
        #expect(ControlDataTag.shape(of: ControlDataTag.popupExtraHeight, for: .popUpMenu) == .fixed(size: 2))
        #expect(ControlDataTag.shape(of: ControlDataTag.popupCheckCurrent, for: .popUpMenu) == .fixed(size: 1))
        #expect(ControlDataTag.shape(of: ControlDataTag.popupMenu, for: .button) == .unsupported)
        #expect(ControlDataTag.hasTags(.popUpMenu) && !ControlDataTag.hasTags(.checkBox))
    }
}
