import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteMenus
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// What HIComboBox.h says of a combo box, its data tags and its list.

@Suite struct ComboBoxTests {

    private let box: ControlModel = {
        let made = ControlModel(address: 1, window: 1,
                                control: Control(kind: .comboBox, bounds: Rect(top: 10, left: 20, bottom: 30, right: 140)))
        made.control.comboBoxList = ComboBoxList(["Red", "Green"], attributes: [.completes, .sizesList])
        return made
    }()

    private func shape(_ tag: UInt32) -> ControlDataTag.Shape { ControlDataTag.shape(of: tag, for: .comboBox) }

    @Test func kindPartsAndTags() {
        #expect(box.kindCode == 0x6362_6278 && box.isComboBox && ControlDataTag.hasTags(.comboBox))
        #expect(box.rect(ofPart: 28) == box.control.comboBoxButton)
        #expect(box.rect(ofPart: 5) == Rect(top: 10, left: 20, bottom: 30, right: box.control.comboBoxButton.left))
        #expect(box.rect(ofPart: 1) == nil)
        #expect(shape(ComboBoxTag.list) == .pointer && shape(ComboBoxTag.visibleItems) == .fixed(size: 4))
        #expect(shape(ControlDataTag.cfString) == .pointer && shape(ControlDataTag.text) == .bytes)
        #expect(shape(ControlDataTag.fontStyle) == .fixed(size: 24) && shape(EditTextTag.selection) == .fixed(size: 4))
        #expect(shape(EditTextTag.password) == .unsupported)
        #expect(ControlDataTag.shape(of: ComboBoxTag.list, for: .editText(isPassword: false)) == .unsupported)
    }

    @Test func aSizeOfItsOwnEndsTheAutomaticOne() {
        #expect(!box.setComboBoxData([1], for: ControlDataTag.content))
        #expect(box.control.comboBoxList.attributes == [.completes, .sizesList])
        #expect(box.setComboBoxData([5, 0, 0, 0], for: ComboBoxTag.visibleItems))
        #expect(box.control.comboBoxList.attributes == .completes && box.settings[ComboBoxTag.visibleItems] == [5, 0, 0, 0])
    }

    @Test func otherItemsKeepTheAttributes() {
        box.control.comboBoxList.change(set: .sorts, clear: [])
        box.setComboBoxItems(["b", "a"])
        #expect(box.control.comboBoxList.items == ["a", "b"] && box.control.comboBoxList.attributes == [.completes, .sizesList, .sorts])
    }

    @Test func theListIsAMenuBelow() throws {
        let menu = try #require(box.comboBoxMenu())
        #expect(menu.count == 2 && menu[1].text.bytes == Array("Green".utf8))
        #expect(box.comboBoxMenuCorner(origin: Point(v: 100, h: 200)) == Point(v: 130, h: 220))
        #expect(box.chooseComboBoxItem(.none) == nil && box.control.text.isEmpty)
        #expect(box.chooseComboBoxItem(MenuSelection(menuID: -1, itemIndex: 2)) == 1 && box.control.text == Array("Green".utf8))
        box.setComboBoxItems([])
        #expect(box.comboBoxMenu() == nil)
    }

    @Test func typing() {
        let port = Port(pixels: PixelBuffer(bounds: Rect(top: 0, left: 0, bottom: 40, right: 160), format: .argb32))
        #expect(box.takesKeys && box.typeKey(UInt8(ascii: "g"), in: port) == 5)
        #expect(box.control.text == Array("green".utf8) && box.control.selection == 1 ..< 5)
        #expect(box.typeKey(0x0D, in: port) == 0)
    }
}
