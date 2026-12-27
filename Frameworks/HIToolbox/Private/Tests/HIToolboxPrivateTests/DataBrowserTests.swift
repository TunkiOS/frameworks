// Data browsers against a program that says what its items are and keeps a
// list of what it is told. The orders of notices are those the Data Browser
// Programming Guide gives.

import GraphiteControls
import GraphiteCore
import GraphiteLists
@testable import HIToolboxPrivate
import Testing

/// Items under 10 are containers; the parent of 21 is 2.
private final class Program {
    var log: [String] = []
    var fills: [UInt: [UInt]] = [:]
    var changes: [String] = []
    var answers: [UInt: Bool] = [:]

    /// The browser keeps the program.
    func attach(to browser: DataBrowserModel) {
        browser.ask = { [self] item, property, data, isChange in
            if isChange {
                changes.append("\(item).\(property)=\(data.text ?? "")")
                return DataBrowserStatus.noError
            }
            if let answer = answers[property] {
                data.boolean = answer
                return DataBrowserStatus.noError
            }
            switch property {
            case DataBrowserProperty.isContainer: data.boolean = item < 10
            case DataBrowserProperty.parent: data.item = item / 10
            case DataBrowserProperty.isEditable: data.boolean = data.property == 1000
            case 1000: data.text = "Item \(item)"
            default: return DataBrowserStatus.propertyNotSupported
            }
            return DataBrowserStatus.noError
        }
        browser.compare = { one, other, _ in one < other }
        browser.notify = { [self, unowned browser] item, notice, _ in
            log.append("\(notice) \(item)")
            if notice == .containerOpened, let items = fills[item] { _ = browser.add(items, to: item) }
        }
    }

    func told() -> [String] {
        defer { log = [] }
        return log
    }
}

@Suite struct DataBrowserTests {

    private let bounds = Rect(left: 0, top: 0, right: 217, bottom: 134)

    private func make(_ style: DataBrowserModel.Style = .list) -> (DataBrowserModel, Program) {
        let browser = DataBrowserModel(style: style), program = Program()
        program.attach(to: browser)
        if style == .list {
            browser.columns.insert(BrowserColumn(id: 1000, type: DataBrowserDisplay.iconAndText, flags: 1), at: -1)
            browser.columns.insert(BrowserColumn(id: 1001, type: DataBrowserDisplay.text), at: -1)
        }
        return (browser, program)
    }

    @Test func addingTellsOfEachItem() {
        let (browser, program) = make()
        #expect(browser.add([31, 21, 41], to: 0) == 0)
        #expect(program.told() == ["itemAdded 31", "itemAdded 21", "itemAdded 41"])
        #expect(browser.items.rows == [31, 21, 41])
        #expect(browser.add([21, 51], to: 0) == DataBrowserStatus.itemNotAdded)
        #expect(browser.items.rows == [31, 21, 41, 51])
        #expect(browser.add([61], to: 99) == DataBrowserStatus.itemNotFound)
        // 21 isn't a container.
        #expect(browser.add([61], to: 21) == DataBrowserStatus.itemNotAdded)
    }

    @Test func itemsWithNoNumbersReplaceThoseThere() {
        let (browser, program) = make()
        _ = browser.add([31], to: 0)
        _ = program.told()
        #expect(browser.add(nil, count: 3, to: 0) == 0)
        #expect(program.told() == ["itemRemoved 31", "itemAdded 1", "itemAdded 2", "itemAdded 3"])
        #expect(browser.items.rows == [1, 2, 3])
    }

    @Test func addingToASortedList() {
        let (browser, program) = make()
        #expect(browser.setSortProperty(7) == DataBrowserStatus.propertyNotFound)
        #expect(browser.setSortProperty(1000) == 0)
        _ = program.told()
        _ = browser.add([31, 21], to: 0)
        #expect(browser.items.rows == [21, 31])
        #expect(program.told() == ["itemAdded 31", "itemAdded 21", "containerSorting 0", "containerSorted 0"])
        browser.setSortOrder(.decreasing)
        #expect(browser.items.rows == [31, 21])
        #expect(browser.columns[1000]?.order == .decreasing)
        // The program says these are in order already.
        _ = browser.remove(nil, from: 0)
        _ = program.told()
        _ = browser.add([41, 51], to: 0, inOrderOf: 1000)
        #expect(browser.items.rows == [41, 51])
        #expect(program.told() == ["itemAdded 41", "itemAdded 51"])
    }

    @Test func aContainerThatIsNotToBeSorted() {
        let (browser, program) = make()
        _ = browser.setSortProperty(1000)
        program.answers[DataBrowserProperty.isSortable] = false
        _ = browser.add([31, 21], to: 0)
        #expect(browser.items.rows == [31, 21])
    }

    @Test func removing() {
        let (browser, program) = make()
        _ = browser.add([31, 21, 41], to: 0)
        _ = browser.select([21], .assign)
        _ = program.told()
        #expect(browser.remove([21, 99], from: 0) == DataBrowserStatus.itemNotFound)
        #expect(program.told() == ["itemDeselected 21", "itemRemoved 21", "selectionSetChanged 0"])
        #expect(browser.remove(nil, from: 0) == 0)
        #expect(browser.items.rows.isEmpty)
    }

    @Test func openingAndClosing() {
        let (browser, program) = make()
        program.fills[2] = [21, 22]
        _ = browser.add([1, 2], to: 0)
        _ = program.told()
        #expect(browser.toggle(2) == 0)
        #expect(program.told() == ["userToggledContainer 2", "containerOpened 2", "itemAdded 21", "itemAdded 22"])
        #expect(browser.items.rows == [1, 2, 21, 22])
        #expect(browser.state(of: 2) == 2)
        #expect(browser.open(21) == DataBrowserStatus.propertyNotSupported)
        #expect(browser.open(2) == 0)
        #expect(program.told().isEmpty)
        #expect(browser.close(2) == 0)
        #expect(program.told() == ["containerClosing 2", "itemRemoved 21", "itemRemoved 22", "containerClosed 2"])
        program.answers[DataBrowserProperty.isOpenable] = false
        #expect(browser.open(2) == DataBrowserStatus.propertyNotSupported)
    }

    @Test func whichItemsAreWhere() {
        let (browser, program) = make()
        program.fills[2] = [21, 22]
        _ = browser.add([1, 2], to: 0)
        _ = browser.open(2)
        _ = browser.select([22, 1], .assign)
        #expect(browser.items(in: 0, deep: false, state: 0) == [1, 2])
        #expect(browser.items(in: 0, deep: true, state: .max) == [1, 2, 21, 22])
        #expect(browser.items(in: 0, deep: true, state: 1) == [1, 22])
        #expect(browser.items(in: 0, deep: false, state: 2) == [2])
        #expect(browser.items(in: 99, deep: false, state: 0) == nil)
    }

    @Test func aTargetInAList() {
        let (browser, program) = make()
        program.fills[2] = [21, 22]
        _ = browser.add([31], to: 0)
        _ = program.told()
        #expect(browser.setTarget(2) == 0)
        #expect(program.told() == ["itemRemoved 31", "containerOpened 2", "itemAdded 21", "itemAdded 22", "targetChanged 2"])
        #expect(browser.target == 2)
        #expect(browser.items(in: 0, deep: false, state: 0) == [21, 22])
        // An item that isn't a container is shown in its own.
        #expect(browser.setTarget(22) == 0)
        #expect(browser.target == 2)
        #expect(browser.items.selection == [22])
    }

    @Test func aTargetNeedsAProgram() {
        #expect(DataBrowserModel().setTarget(3) == DataBrowserStatus.notConfigured)
    }

    @Test func aTargetInColumns() {
        let (browser, program) = make(.columns)
        // 1 holds 12, which is made a container that holds 121.
        program.fills = [1: [12, 13], 12: [121]]
        browser.ask = { item, property, data, _ in
            switch property {
            case DataBrowserProperty.isContainer: data.boolean = item == 1 || item == 12
            case DataBrowserProperty.parent: data.item = item / 10
            default: return DataBrowserStatus.propertyNotSupported
            }
            return DataBrowserStatus.noError
        }
        #expect(browser.setTarget(12) == 0)
        #expect(program.told() == ["containerOpened 1", "itemAdded 12", "itemAdded 13", "containerOpened 12", "itemAdded 121",
                                   "targetChanged 12"])
        #expect(browser.path == [1, 12])
        #expect(browser.show([1]) == 0)
        #expect(browser.path == [1])
        #expect(browser.items.rows == [12, 13])
        #expect(browser.show([1, 99]) == DataBrowserStatus.itemNotFound)
        #expect(browser.show([]) == DataBrowserStatus.parameter)
    }

    @Test func selecting() {
        let (browser, program) = make()
        _ = browser.add([11, 21, 31], to: 0)
        _ = program.told()
        #expect(browser.select([31, 11], .assign) == 0)
        #expect(program.told() == ["itemSelected 11", "itemSelected 31", "selectionSetChanged 0"])
        #expect(browser.select([11], .assign) == 0)
        #expect(program.told() == ["itemDeselected 31", "selectionSetChanged 0"])
        #expect(browser.select([11], .assign) == 0)
        #expect(program.told().isEmpty)
        #expect(browser.select([5], .add) == DataBrowserStatus.itemNotFound)
        program.answers[DataBrowserProperty.isSelectable] = false
        #expect(browser.select([21], .add) == 0)
        #expect(browser.items.selection == [11])
    }

    @Test func whetherItemsAreActive() {
        let (browser, program) = make()
        #expect(browser.isActive(21))
        program.answers[DataBrowserProperty.isActive] = false
        #expect(!browser.isActive(21))
        program.answers = [:]
        browser.asksWhetherActive = false
        #expect(!browser.isActive(21))
    }

    @Test func partsOfItems() throws {
        let (browser, _) = make()
        _ = browser.add([11, 21], to: 0)
        // The list starts below the frame and the header.
        #expect(try browser.bounds(of: 0, 21, 1001, in: bounds).get() == Rect(left: 101, top: 40, right: 201, bottom: 62))
        let icon = try browser.bounds(of: DataBrowserDisplay.icon, 11, 1000, in: bounds).get()
        let text = try browser.bounds(of: DataBrowserDisplay.text, 11, 1000, in: bounds).get()
        #expect(icon.right <= text.left)
        func failure(_ part: UInt32, _ item: UInt, _ property: UInt) -> Int32? {
            guard case .failure(let error) = browser.bounds(of: part, item, property, in: bounds) else { return nil }
            return error.status
        }
        #expect(failure(0, 99, 1000) == DataBrowserStatus.itemNotFound)
        #expect(failure(0, 11, 5) == DataBrowserStatus.propertyNotFound)
        #expect(failure(DataBrowserDisplay.icon, 11, 1001) == DataBrowserStatus.invalidPart)
        #expect(failure(0x6469_7363, 11, 1000) == DataBrowserStatus.invalidPart)
        browser.disclosureColumn = 1000
        #expect(failure(0x6469_7363, 11, 1000) == nil)
    }

    @Test func partsOfItemsInColumns() throws {
        let (browser, program) = make(.columns)
        program.fills = [1: [11, 12]]
        _ = browser.setTarget(1)
        let place = try browser.bounds(of: 0, 12, DataBrowserProperty.identity, in: bounds).get()
        #expect(place == Rect(left: 1, top: 23, right: 101, bottom: 45))
    }

    @Test func scrolling() {
        let (browser, _) = make()
        _ = browser.add(Array(100 ..< 120), to: 0)
        // 20 rows of 22, seen 100 at a time.
        browser.setScroll(top: 1000, left: 50, in: bounds)
        #expect(browser.scrollPosition == (340, 0))
        guard case .failure(let hidden) = browser.bounds(of: 0, 100, 1000, in: bounds) else {
            Issue.record("An item out of sight has bounds")
            return
        }
        #expect(hidden.status == DataBrowserStatus.itemNotFound)
        #expect(throws: Never.self) { try browser.bounds(of: 0, 119, 1000, in: bounds).get() }
        #expect(browser.reveal(100, 1000, centered: false, selecting: false, in: bounds) == 0)
        #expect(browser.scrollPosition == (0, 0))
        #expect(browser.items.selection.isEmpty)
        #expect(browser.reveal(110, 0, centered: true, selecting: true, in: bounds) == 0)
        #expect(browser.scrollPosition == (181, 0))
        #expect(browser.items.selection == [110])
        #expect(browser.reveal(1, 0, centered: false, selecting: true, in: bounds) == DataBrowserStatus.itemNotFound)
        #expect(browser.reveal(110, 5, centered: false, selecting: true, in: bounds) == DataBrowserStatus.propertyNotFound)
        _ = browser.remove(nil, from: 0)
        #expect(browser.scrollPosition == (0, 0))
    }

    @Test func fittingColumns() {
        let (browser, _) = make()
        browser.fitColumns(in: bounds)
        #expect(browser.columns.totalWidth == 200)
        browser.hasHorizontalBar = false
        browser.columns[1000]?.maximumWidth = 150
        browser.hasVerticalBar = false
        browser.fitColumns(in: Rect(left: 0, top: 0, right: 302, bottom: 100))
        #expect(browser.columns.width(of: 1000) == 150)
        #expect(browser.columns.width(of: 1001) == 150)
    }

    @Test func editing() {
        let (browser, program) = make()
        _ = browser.add([11, 21], to: 0)
        _ = program.told()
        #expect(browser.beginEdit(11, 1001) == DataBrowserStatus.propertyNotSupported)
        #expect(browser.beginEdit(11, 5) == DataBrowserStatus.propertyNotFound)
        #expect(!browser.setEditText("x"))
        #expect(browser.beginEdit(11, 1000) == 0)
        #expect(browser.edit?.text == "Item 11")
        #expect(browser.setEditText("New"))
        #expect(browser.beginEdit(0, 0) == 0)
        #expect(program.changes == ["11.1000=New"])
        #expect(program.told() == ["editStarted 11", "editStopped 11"])
        _ = browser.beginEdit(21, 1000)
        _ = browser.remove([21], from: 0)
        #expect(browser.edit == nil)
        #expect(program.changes.count == 1)
    }

    @Test func editingCommands() {
        let (browser, _) = make()
        _ = browser.add([11], to: 0)
        typealias Command = DataBrowserModel.EditCommand
        #expect(!browser.canPerform(Command.paste.rawValue, hasClipboardText: true))
        _ = browser.beginEdit(11, 1000)
        #expect(browser.edit?.selectedText == "Item 11")
        #expect(browser.canPerform(Command.cut.rawValue, hasClipboardText: false))
        #expect(!browser.canPerform(Command.paste.rawValue, hasClipboardText: false))
        #expect(!browser.canPerform(0x756E_646F, hasClipboardText: true))   // 'undo'
        browser.perform(.paste, clipboardText: "One")
        browser.perform(.paste, clipboardText: "Two")
        #expect(browser.edit?.text == "OneTwo")
        #expect(!browser.canPerform(Command.copy.rawValue, hasClipboardText: true))
        browser.perform(.selectAll)
        #expect(browser.edit?.selection == 0 ..< 6)
        browser.perform(.clear)
        #expect(browser.edit?.text == "")
        #expect(!browser.canPerform(Command.selectAll.rawValue, hasClipboardText: true))
    }

    @Test func theFrame() {
        let control = ControlModel(address: 1, window: 0, control: Control(kind: .dataBrowser, bounds: bounds))
        #expect(control.dataBrowserData(for: DataBrowserTag.frame) == [1])
        #expect(control.setDataBrowserData([0], for: DataBrowserTag.frame))
        #expect(control.dataBrowser?.hasFrame == false)
        #expect(!control.setDataBrowserData([0], for: EditTextTag.keyFilter))
        #expect(ControlDataTag.shape(of: EditTextTag.keyFilter, for: .dataBrowser) == .fixed(size: MemoryLayout<UInt>.size))
        #expect(ControlDataTag.shape(of: EditTextTag.locked, for: .dataBrowser) == .unsupported)
    }

    @Test func removingColumns() {
        let (browser, _) = make()
        _ = browser.setSortProperty(1000)
        browser.disclosureColumn = 1000
        #expect(browser.removeColumn(1000) == 0)
        #expect(browser.sortProperty == 0)
        #expect(browser.disclosureColumn == 0)
        #expect(browser.removeColumn(1000) == DataBrowserStatus.propertyNotFound)
        browser.setStyle(.columns)
        #expect(browser.columns.all.isEmpty)
    }

    @Test func whatTheUserArranged() {
        let (browser, _) = make()
        browser.columns.move(1001, to: 0)
        browser.columns.setWidth(77, of: 1000)
        _ = browser.setSortProperty(1001)
        browser.setSortOrder(.decreasing)
        let kept = browser.arrangement
        let (other, _) = make()
        #expect(other.restore(kept))
        #expect(other.columns.all.map(\.id) == [1001, 1000])
        #expect(other.columns.width(of: 1000) == 77)
        #expect(other.sortProperty == 1001)
        #expect(other.sortOrder == .decreasing)
        #expect(other.arrangement == kept)
        #expect(!other.restore("no"))
        #expect(!other.restore("0,1:2"))
        #expect(other.restore("55,99:10:1"))
        #expect(other.sortProperty == 0)
    }

    @Test func onlyADataBrowserHasOne() {
        let browser = ControlModel(address: 1, window: 0, control: Control(kind: .dataBrowser, bounds: bounds))
        #expect(browser.kindCode == 0x6461_7462)
        #expect(browser.dataBrowser != nil)
        #expect(browser.dataBrowser === browser.dataBrowser)
        #expect(ControlModel(address: 2, window: 0, control: Control(kind: .button, bounds: bounds)).dataBrowser == nil)
    }
}
