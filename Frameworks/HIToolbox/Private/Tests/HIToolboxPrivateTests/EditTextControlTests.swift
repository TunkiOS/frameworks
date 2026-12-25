import Testing
import GraphiteCore
import Graphite2D
import GraphiteControls
@testable import HIToolboxPrivate

// Edit text controls as the Control Manager's data tags and key handling
// see them: the tags of HITextViews.h, locking, the single line, and the
// focus of a window.
@Suite struct EditTextControlTests {

    private let area = Rect(top: 0, left: 0, bottom: 40, right: 200)

    private func field(_ text: String = "", password: Bool = false, address: UInt = 1, window: UInt = 1) -> ControlModel {
        let control = Control(kind: .editText(isPassword: password), bounds: Rect(top: 5, left: 5, bottom: 25, right: 195))
        control.text = Array(text.utf8)
        return ControlModel(address: address, window: window, control: control)
    }

    private func port() -> Port { Port(pixels: PixelBuffer(bounds: area, format: .argb32)) }

    @Test func tagsFollowTheKind() {
        let plain = ControlKind.editText(isPassword: false), password = ControlKind.editText(isPassword: true)
        #expect(ControlDataTag.hasTags(plain))
        #expect(ControlDataTag.shape(of: ControlDataTag.text, for: plain) == .bytes)
        #expect(ControlDataTag.shape(of: ControlDataTag.cfString, for: plain) == .pointer)
        #expect(ControlDataTag.shape(of: EditTextTag.selection, for: plain) == .fixed(size: 4))
        #expect(ControlDataTag.shape(of: EditTextTag.locked, for: plain) == .fixed(size: 1))
        #expect(ControlDataTag.shape(of: EditTextTag.password, for: plain) == .unsupported)
        #expect(ControlDataTag.shape(of: EditTextTag.password, for: password) == .bytes)
        #expect(ControlDataTag.shape(of: EditTextTag.passwordCFString, for: password) == .pointer)
        #expect(ControlDataTag.shape(of: ControlDataTag.content, for: plain) == .unsupported)
        #expect(ControlDataTag.shape(of: EditTextTag.selection, for: .staticText) == .unsupported)
    }

    @Test func theKindAndFeatures() {
        let made = field()
        #expect(made.kindCode == 0x6574_7874)
        made.isUnicodeText = true
        #expect(made.kindCode == 0x6575_7478)
        #expect(made.rect(ofPart: 5) == made.control.bounds && made.rect(ofPart: 10) == nil)
        // Focus, data access and focus on a click.
        #expect(made.features & (1 << 2 | 1 << 6 | 1 << 8) == 1 << 2 | 1 << 6 | 1 << 8)
    }

    @Test func aPasswordIsReadOnlyThroughItsOwnTags() {
        let made = field("abc", password: true)
        #expect(made.characters(for: ControlDataTag.text) == [0xA5, 0xA5, 0xA5])
        #expect(made.characters(for: EditTextTag.password) == Array("abc".utf8))
        #expect(field("abc").characters(for: ControlDataTag.text) == Array("abc".utf8))
    }

    @Test func theSelectionIsTwoShorts() {
        let made = field("hello")
        func record(_ start: Int16, _ end: Int16) -> [UInt8] { [start, end].withUnsafeBytes { Array($0) } }
        #expect(made.editTextData(for: EditTextTag.selection) == record(5, 5))
        #expect(made.setEditTextData(record(1, 3), for: EditTextTag.selection))
        #expect(made.editTextData(for: EditTextTag.selection) == record(1, 3))
        made.setEditTextData(record(0, 32767), for: EditTextTag.selection)
        #expect(made.control.selection == 0 ..< 5)
        // Out of order, or negative.
        made.setEditTextData(record(4, -1), for: EditTextTag.selection)
        #expect(made.control.selection == 0 ..< 4)
        #expect(!made.setEditTextData(record(0, 0), for: EditTextTag.locked))
        #expect(made.editTextData(for: EditTextTag.characterCount) == withUnsafeBytes(of: UInt32(5)) { Array($0) })
        #expect(!made.canSet(EditTextTag.characterCount) && made.canSet(EditTextTag.selection))
    }

    @Test func keysAreTypedUnlessTheControlCannotTakeThem() {
        let made = field("ab"), port = port()
        #expect(made.typeKey(0x63, in: port) == 5)
        #expect(made.control.text == Array("abc".utf8))
        #expect(made.typeKey(0x09, in: port) == 0)
        made.settings[EditTextTag.locked] = [1]
        #expect(made.typeKey(0x64, in: port) == 0)
        #expect(made.typeKey(0x08, in: port) == 0)
        #expect(made.typeKey(0x1C, in: port) == 5)
        #expect(made.control.text == Array("abc".utf8) && made.control.selection == 2 ..< 2)
        made.settings[EditTextTag.locked] = [0]
        made.settings[EditTextTag.singleLine] = [1]
        #expect(made.typeKey(0x0D, in: port) == 0)
        made.settings[EditTextTag.singleLine] = nil
        #expect(made.typeKey(0x0D, in: port) == 5)
        made.control.hide()
        #expect(made.typeKey(0x61, in: port) == 0)
    }

    @Test func draggingAndDoubleClickingSelect() {
        let made = field("one two"), port = port()
        made.selectText(from: Point(v: 10, h: 190), to: Point(v: 10, h: 0), in: port)
        #expect(made.control.selection == 0 ..< 7)
        made.selectWord(at: Point(v: 10, h: 6), in: port)
        #expect(made.control.selection == 0 ..< 3)
    }

    @Test func aWindowHasOneFocus() throws {
        let registry = ControlRegistry(), window: UInt = 9
        _ = try registry.makeRoot(window: window, address: 0x100)
        let first = field(address: 0x200, window: window), second = field(address: 0x300, window: window)
        registry.add(first)
        registry.add(second)
        #expect(registry.focus(of: window) == nil)
        try registry.list(of: window).setFocus(first.control, part: .editText)
        try registry.list(of: window).setFocus(second.control, part: .editText)
        #expect(registry.focus(of: window) === second)
        registry.remove(second)
        #expect(registry.focus(of: window) == nil)
    }
}
