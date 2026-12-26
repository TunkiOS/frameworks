// A pop-up button's menu: the control's value is the chosen item's number,
// from 1 to the menu's count, and its button shows that item's text.

import GraphiteCore
import GraphiteControls
import GraphiteMenus

public extension ControlModel {

    /// The menu ID that makes a pop-up button wait for its menu, to be given
    /// later with SetControlData.
    static let delayedPopupMenuID: Int16 = -12345

    /// kControlMenuPart: the part of a pop-up button a click is in.
    static let menuPart: Int16 = 2

    /// Whether the control's value is chosen from a menu: a pop-up button,
    /// or a group box with one for its title.
    var isPopupButton: Bool {
        if case .popUpGroupBox = control.kind { return true }
        return control.kind == .popUpMenu
    }

    /// Gives a pop-up button its menu, by the MenuRef's address and its
    /// ID; 0 and nil take it away.
    func setPopupMenu(address: UInt, menu: Menu?) {
        popupMenu = address
        if let menu { popupMenuID = menu.menuID }
        syncPopup(with: menu)
    }

    /// Brings a pop-up button up to date with its menu: the values run
    /// from 1 to the item count (0 to 0 with no items), the value is kept
    /// inside them, and the button shows the chosen item's text.
    func syncPopup(with menu: Menu?) {
        guard isPopupButton else { return }
        let count = Int32(clamping: menu?.count ?? 0)
        control.minimum = count > 0 ? 1 : 0
        control.maximum = count
        control.value = Swift.min(Swift.max(control.value, control.minimum), control.maximum)
        if let menu, control.value >= 1 {
            control.text = menu[Int(control.value) - 1].text.bytes
        } else {
            control.text = []
        }
    }

    /// Takes a choice from the pop-up's menu as the value. Answers whether
    /// an item was chosen.
    @discardableResult
    func choosePopupItem(_ selection: MenuSelection, from menu: Menu) -> Bool {
        guard isPopupButton, !selection.isNone, (1 ... menu.count).contains(Int(selection.itemIndex)) else { return false }
        control.value = Int32(selection.itemIndex)
        syncPopup(with: menu)
        return true
    }

    /// Where a pop-up button's menu opens, for a window whose content
    /// starts at `origin`: the chosen item's corner at the button's.
    func popupCorner(origin: Point) -> Point {
        var button = control.bounds
        if case .popUpGroupBox = control.kind { button = Control.popUpGroupButton(in: control.bounds) }
        return Point(v: button.top &+ origin.v, h: button.left &+ origin.h)
    }
}

public extension ControlDataTag {
    /// kControlPopupButtonMenuRefTag: a pop-up button's menu, a MenuRef.
    static let popupMenu: UInt32 = 0x6D68_616E
    /// kControlPopupButtonOwnedMenuRefTag: the same, which the control
    /// then owns.
    static let popupOwnedMenu: UInt32 = 0x6F6D_7266
    /// kControlPopupButtonMenuIDTag: the menu's ID, an SInt16.
    static let popupMenuID: UInt32 = 0x6D6E_6964
    /// kControlPopupButtonExtraHeightTag: extra height for the menu's
    /// items, an SInt16.
    static let popupExtraHeight: UInt32 = 0x6578_6874
    /// kControlPopupButtonCheckCurrentTag: whether the chosen item is
    /// checked in the open menu, a Boolean.
    static let popupCheckCurrent: UInt32 = 0x6368_636B
    /// kControlPushButtonIconAlignmentTag: where a push button's icon
    /// lies, an SInt16.
    static let pushButtonIconAlignment: UInt32 = 0x6370_6961
}
