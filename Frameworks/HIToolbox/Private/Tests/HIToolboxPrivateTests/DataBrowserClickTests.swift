// What the mouse and the keys do in a data browser, as the Data Browser
// Programming Guide and Reference describe them, and what is drawn.

import GraphiteControls
import GraphiteCore
import Graphite2D
import GraphiteLists
import GraphiteText
@testable import HIToolboxPrivate
import Testing

/// Items 1 to 3, the second a container of 21 and 22, with a check box each.
private final class Program {
    var log: [String] = []
    var boxes: [UInt: Int32] = [:]
    var isEditable = true

    func attach(to browser: DataBrowserModel) {
        browser.ask = { [self] item, property, data, isChange in
            switch property {
            case DataBrowserProperty.isContainer: data.boolean = item == 2
            case DataBrowserProperty.isEditable: data.boolean = isEditable
            case 1000 where isChange: log.append("\(item)=\(data.text ?? "")")
            case 1000: data.text = "Item \(item)"
            case 1001 where isChange: boxes[item] = data.value
            case 1001: data.value = boxes[item] ?? 0
            default: return DataBrowserStatus.propertyNotSupported
            }
            return DataBrowserStatus.noError
        }
        browser.compare = { one, other, _ in one < other }
        browser.notify = { [self, unowned browser] item, notice, _ in
            switch notice {
            case .containerOpened where item == 2: _ = browser.add([21, 22], to: 2)
            case .itemDoubleClicked, .userToggledContainer, .userStateChanged, .editStarted, .editStopped: log.append("\(notice) \(item)")
            default: break
            }
        }
    }
}

@Suite struct DataBrowserClickTests {

    // The list is from 1 to 185 across and from 18 to 118 down.
    private let bounds = Rect(left: 0, top: 0, right: 201, bottom: 134)
    private let sortable: UInt32 = 1 << 18, movable: UInt32 = 1 << 17

    private func make(_ style: DataBrowserModel.Style = .list) -> (DataBrowserModel, Program) {
        let browser = DataBrowserModel(style: style), program = Program()
        program.attach(to: browser)
        if style == .list {
            var name = BrowserColumn(id: 1000, type: DataBrowserDisplay.text, flags: 1 | sortable | movable)
            name.minimumWidth = 40
            name.maximumWidth = 120
            var box = BrowserColumn(id: 1001, type: DataBrowserDisplay.checkBox, flags: 1)
            box.minimumWidth = 60
            box.maximumWidth = 60
            browser.columns.insert(name, at: -1)
            browser.columns.insert(box, at: -1)
            browser.columns.setWidth(100, of: 1000)
            browser.disclosureColumn = 1000
        }
        _ = browser.add([1, 2, 3], to: 0)
        return (browser, program)
    }

    private func at(_ h: Int16, _ v: Int16) -> Point { Point(v: v, h: h) }

    @Test func whatIsWhere() {
        let (browser, _) = make()
        #expect(browser.hit(at: at(30, 5), in: bounds) == .header(1000))
        #expect(browser.hit(at: at(100, 5), in: bounds) == .columnEdge(1000))
        // A column of one width isn't dragged by its end.
        #expect(browser.hit(at: at(160, 5), in: bounds) == .header(1001))
        #expect(browser.hit(at: at(60, 20), in: bounds) == .cell(item: 1, property: 1000))
        #expect(browser.hit(at: at(120, 42), in: bounds) == .cell(item: 2, property: 1001))
        #expect(browser.hit(at: at(10, 51), in: bounds) == .triangle(2))
        #expect(browser.hit(at: at(10, 29), in: bounds) == .cell(item: 1, property: 1000))
        #expect(browser.hit(at: at(60, 100), in: bounds) == .space)
        #expect(browser.hit(at: at(170, 20), in: bounds) == .space)
        #expect(browser.hit(at: at(195, 50), in: bounds) == .nothing)
        browser.highlightStyle = 1
        #expect(browser.hit(at: at(170, 20), in: bounds) == .cell(item: 1, property: 0))
    }

    @Test func headers() {
        let (browser, program) = make()
        browser.clickHeader(1000)
        #expect(browser.sortProperty == 1000 && browser.sortOrder == .increasing)
        browser.clickHeader(1000)
        #expect(browser.sortOrder == .decreasing && browser.items.rows == [3, 2, 1])
        browser.clickHeader(1001)
        #expect(browser.sortProperty == 1000)
        #expect(program.log == ["userStateChanged 0", "userStateChanged 0"])
        browser.resize(1000, to: 500)
        #expect(browser.columns.width(of: 1000) == 120)
        browser.dragHeader(1001, to: 1000)
        #expect(browser.columns.all.map(\.id) == [1000, 1001])
        browser.dragHeader(1000, to: 1001)
        #expect(browser.columns.all.map(\.id) == [1001, 1000])
    }

    @Test func clicksOnItems() {
        let (browser, _) = make()
        browser.selectionFlags = []
        browser.click(1, shift: false, command: false)
        #expect(browser.startsEditing(1, 1000) && !browser.startsEditing(2, 1000))
        browser.click(3, shift: true, command: false)
        #expect(browser.items.selection == [1, 2, 3])
        browser.click(nil, shift: false, command: false)
        #expect(browser.items.selection.isEmpty)
    }

    @Test func secondClicks() {
        let (browser, _) = make()
        #expect(!browser.isSecondClick(on: 1, at: 10, within: 0.5))
        #expect(browser.isSecondClick(on: 1, at: 10.4, within: 0.5))
        #expect(!browser.isSecondClick(on: 1, at: 10.6, within: 0.5))
        #expect(!browser.isSecondClick(on: 2, at: 10.7, within: 0.5))
        #expect(!browser.isSecondClick(on: 2, at: 11.5, within: 0.5))
    }

    @Test func checkBoxes() {
        let (browser, program) = make()
        #expect(browser.clickCheckBox(3, 1001) && program.boxes[3] == 1)
        #expect(browser.clickCheckBox(3, 1001) && program.boxes[3] == 0)
        // With a third state, mixed is after on.
        browser.columns[1001]?.flags |= 1 << 8
        program.boxes[3] = 1
        #expect(browser.clickCheckBox(3, 1001) && program.boxes[3] == 2)
        #expect(!browser.clickCheckBox(3, 1000))
        program.isEditable = false
        #expect(!browser.clickCheckBox(3, 1001))
    }

    @Test func clicksInColumns() {
        let (browser, _) = make(.columns)
        browser.click(2, shift: false, command: false)
        #expect(browser.path == [0, 2] && browser.items.selection == [2])
        #expect(browser.hit(at: at(110, 20), in: bounds) == .cell(item: 21, property: DataBrowserProperty.identity))
        browser.click(3, shift: false, command: false)
        #expect(browser.path == [0] && browser.items.selection == [3])
    }

    @Test func keys() {
        let (browser, program) = make()
        #expect(browser.type(0x1F, shift: false, in: bounds) && browser.items.selection == [1])
        #expect(browser.type(0x1F, shift: true, in: bounds) && browser.items.selection == [1, 2])
        #expect(!browser.type(0x61, shift: false, in: bounds))
        // While text is edited the keys are its.
        #expect(browser.beginEdit(3, 1000) == 0)
        #expect(browser.type(0x1F, shift: false, in: bounds) && browser.type(0x08, shift: false, in: bounds))
        #expect(browser.type(0x34, shift: false, in: bounds) && browser.edit?.text == "Item 4")
        #expect(browser.type(0x0D, shift: false, in: bounds) && browser.edit == nil)
        #expect(program.log == ["editStarted 3", "3=Item 4", "editStopped 3"])
        // Escape hands the program nothing.
        program.log = []
        #expect(browser.beginEdit(1, 1000) == 0 && browser.type(0x1B, shift: false, in: bounds))
        #expect(program.log == ["editStarted 1", "editStopped 1"])
    }

    @Test func scrolling() {
        let (browser, _) = make()
        _ = browser.add(Array(100 ..< 120), to: 0)
        // Twenty-three rows of 22, and 100 pixels of them seen.
        #expect(browser.type(0x04, shift: false, in: bounds) && browser.scrollPosition.top == 406)
        #expect(browser.type(0x01, shift: false, in: bounds) && browser.scrollPosition.top == 0)
        #expect(browser.scroll(withBarPart: 21, value: 0, isVertical: true, in: bounds) && browser.scrollPosition.top == 22)
        #expect(browser.scroll(withBarPart: 23, value: 0, isVertical: true, in: bounds) && browser.scrollPosition.top == 100)
        #expect(browser.scroll(withBarPart: 129, value: 300, isVertical: true, in: bounds) && browser.scrollPosition.top == 300)
        #expect(!browser.scroll(withBarPart: 129, value: 300, isVertical: true, in: bounds))
    }

    @Test func bars() throws {
        let registry = ControlRegistry()
        func control(_ address: UInt, _ kind: ControlKind) -> ControlModel {
            let made = ControlModel(address: address, window: 9, control: Control(kind: kind, bounds: bounds))
            registry.add(made)
            return made
        }
        let box = control(1, .dataBrowser), vertical = control(2, .scrollBar), horizontal = control(3, .scrollBar)
        let browser = try #require(box.dataBrowser)
        for bar in [vertical, horizontal] { registry.embedBar(bar, in: box) }
        browser.verticalBar = 2
        browser.horizontalBar = 3
        _ = browser.add(Array(1 ... 23), to: 0)
        registry.placeBars(of: box)
        #expect(vertical.control.bounds == Rect(left: 185, top: 1, right: 200, bottom: 118))
        #expect(vertical.control.maximum == 406 && vertical.viewSize == 100)
        #expect(horizontal.control.bounds == Rect(left: 1, top: 118, right: 185, bottom: 133) && horizontal.control.maximum == 0)
        #expect(registry.dataBrowser(withBar: vertical) === box && registry.dataBrowser(withBar: box) == nil)
        // The browser answers for its bars.
        #expect(vertical.isInsideList && registry.find(at: at(190, 50), in: 9)?.model === box)
        browser.hasVerticalBar = false
        registry.placeBars(of: box)
        #expect(!vertical.control.isVisible && horizontal.control.bounds.right == 200)
    }

    @Test func dates() {
        func text(_ seconds: Int64, _ flags: UInt32 = 0) -> String { DataBrowserDisplay.text(ofDate: seconds, flags: flags) }
        #expect(text(0) == "1/1/1904, 12:00 AM")
        #expect(text(-1, 1 << 11) == "12/31/1903, 11:59:59 PM")
        // Midnight on January 1, 1970 and noon on February 29, 2000.
        #expect(text(2_082_844_800, 1 << 9) == "1/1/1970")
        #expect(text(3_034_670_400) == "2/29/2000, 12:00 PM")
        #expect(text(3_034_670_400, 1 << 10) == "12:00 PM")
    }

    @Test func textThatDoesNotFit() {
        func cut(_ flags: UInt32) -> [UInt8] { DataBrowserDisplay.cut(Array("abcdefgh".utf8), to: 5, flags: flags << 8) { $0.count } }
        #expect(cut(0) == Array("ab".utf8) + [0xC9] + Array("gh".utf8))
        #expect(cut(1) == [0xC9] + Array("efgh".utf8))
        #expect(cut(2) == Array("abcd".utf8) + [0xC9])
        #expect(cut(3) == Array("abcdefgh".utf8))
        #expect(DataBrowserDisplay.cut([1, 2], to: 5, flags: 0) { $0.count } == [1, 2])
    }

    @Test func drawing() throws {
        let (browser, _) = make()
        browser.columns.insert(BrowserColumn(id: 1002, type: DataBrowserDisplay.custom), at: 0)
        browser.columns[1002]?.minimumWidth = 20
        browser.columns.setWidth(20, of: 1002)
        _ = browser.select([2], .assign)
        browser.highlightStyle = 1
        let port = Port(pixels: PixelBuffer(bounds: bounds, format: .argb32)), clip = port.clipRegion
        var custom: [String] = []
        browser.draw(in: port, bounds: bounds, isActive: true, hasFocus: true, fonts: FontRegistry(),
                     hooks: DataBrowserHooks(drawCustom: { item, _, state, _ in custom.append("\(item) \(state)") }))
        #expect(custom == ["1 0", "2 1", "3 0"])
        #expect(port.clipRegion == clip)
        let pixels = try #require(port.pixels)
        // The whole of the selected row is filled, and not the one after.
        let row = pixels.color(at: at(183, 50))
        #expect(row != .white && pixels.color(at: at(183, 41)) == row && pixels.color(at: at(183, 63)) == .white)
        // Text is drawn in the first row, and nothing below the last.
        #expect((40 ..< 90).contains { h in (20 ..< 38).contains { pixels.color(at: at(h, $0)) != .white } })
        #expect(!(2 ..< 183).contains { pixels.color(at: at($0, 100)) != .white })
    }
}
