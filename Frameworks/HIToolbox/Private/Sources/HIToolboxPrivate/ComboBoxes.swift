// The combo box's calls and data tags over GraphiteControls' combo box. Items
// are numbered from 0. HIComboBox.h says what each call does.

import GraphiteCore
import GraphiteControls
import GraphiteMenus
import GraphiteText
import GraphiteViews

/// The data tags a combo box has beside those of its text.
public enum ComboBoxTag {
    /// kHIComboBoxListTag: the items, a CFArrayRef of strings.
    public static let list: UInt32 = 0x6362_6C73
    /// kHIComboBoxListPixelWidthTag: the list's width, a UInt32.
    public static let width: UInt32 = 0x6362_6C77
    /// kHIComboBoxListPixelHeightTag: the list's height, a UInt32.
    public static let height: UInt32 = 0x6362_6C68
    /// kHIComboBoxNumVisibleItemsTag: how many items the list shows, a UInt32.
    public static let visibleItems: UInt32 = 0x6362_6E69

    /// How a tag's data is kept: the list's here, and the text's as an edit
    /// text control's.
    static func shape(of tag: UInt32) -> ControlDataTag.Shape {
        switch tag {
        case list: return .pointer
        case width, height, visibleItems: return .fixed(size: 4)
        case EditTextTag.locked, EditTextTag.singleLine: return .unsupported
        default: return EditTextTag.shape(of: tag, isPassword: false)
        }
    }
}

public extension ControlModel {

    /// The menu ID of a combo box's list while it is shown; it is in no menu
    /// list.
    static let comboBoxMenuID: Int16 = -1

    var isComboBox: Bool { custom == nil && control.kind == .comboBox }

    /// The array of kHIComboBoxListTag: other items, with the same attributes.
    func setComboBoxItems(_ items: [String]) {
        control.comboBoxList = ComboBoxList(items, attributes: control.comboBoxList.attributes)
    }

    /// Takes the size of the list, which then isn't sized for its items.
    /// False for another tag or control.
    func setComboBoxData(_ bytes: [UInt8], for tag: UInt32) -> Bool {
        guard isComboBox, [ComboBoxTag.width, ComboBoxTag.height, ComboBoxTag.visibleItems].contains(tag) else { return false }
        settings[tag] = bytes
        control.comboBoxList.change(set: [], clear: .sizesList)
        return true
    }

    /// The list as a menu to choose from; nil for one with nothing in it.
    func comboBoxMenu() -> Menu? {
        guard isComboBox, !control.comboBoxList.items.isEmpty else { return nil }
        let menu = Menu(menuID: Self.comboBoxMenuID, title: PascalString())
        for item in control.comboBoxList.items {
            let bytes = item.flatMap { MacRoman.encode(String($0)) ?? [63] }
            menu.append(MenuItem(text: PascalString(bytes: bytes)))
        }
        return menu
    }

    /// Where the list opens, for a window whose content starts at `origin`:
    /// below the combo box, from its left.
    func comboBoxMenuCorner(origin: Point) -> Point {
        Point(v: control.bounds.bottom &+ origin.v, h: control.bounds.left &+ origin.h)
    }

    /// Takes a choice from the list as the text: the item's index, nil if
    /// none was chosen.
    func chooseComboBoxItem(_ selection: MenuSelection) -> Int? {
        guard isComboBox, !selection.isNone else { return nil }
        let index = Int(selection.itemIndex) - 1
        return control.chooseComboBoxItem(index) ? index : nil
    }
}
