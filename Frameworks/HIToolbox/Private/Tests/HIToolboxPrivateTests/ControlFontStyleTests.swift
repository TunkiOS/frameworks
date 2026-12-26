import Testing
import GraphiteCore
import Graphite2D
import GraphiteControls
@testable import HIToolboxPrivate

// Control font styles as control data. The record's layout and the kinds
// with the tag are the headers'; the variation that uses the window's font
// is documented.
@Suite struct ControlFontStyleTests {

    private func made(_ kind: ControlKind, procID: Int16? = nil) -> ControlModel {
        ControlModel(address: 1, window: 1, control: Control(kind: kind, bounds: Rect(top: 0, left: 0, bottom: 20, right: 90)), procID: procID)
    }

    @Test func aRecordReadsFieldByField() throws {
        let words: [Int16] = [0x4D, 4, 12, 3, 1, -1, 10, 11, 12, 13, 14, 15]
        let bytes = words.withUnsafeBytes { Array($0) }
        let style = try #require(ControlFontStyle(record: bytes))
        #expect(style.flags == [.font, .size, .foreColor, .justification])
        #expect(style.font == 4 && style.size == 12 && style.face == 3 && style.mode == 1 && style.justification == -1)
        #expect(style.foreColor == RGBColor(red: 10, green: 11, blue: 12) && style.backColor == RGBColor(red: 13, green: 14, blue: 15))
        #expect(style.record == bytes)
        #expect(ControlFontStyle(record: Array(bytes.dropLast())) == nil)
    }

    @Test(arguments: [ControlKind.staticText, .editText(isPassword: true), .clock(.hourMinute), .listBox(sizesItself: false),
                      .tabs(direction: 0, isSmall: false), .groupBox, .checkGroupBox(isSecondary: true), .popUpGroupBox(isSecondary: false)])
    func theTagSetsTheStyle(_ kind: ControlKind) {
        let control = made(kind), style = ControlFontStyle(flags: .size, size: 9).record
        #expect(ControlDataTag.shape(of: ControlDataTag.fontStyle, for: kind) == .fixed(size: 24))
        #expect(control.features & 1 << 6 != 0 && control.canSet(ControlDataTag.fontStyle) && control.canRead(ControlDataTag.fontStyle))
        #expect(control.setFontStyleData(style, for: ControlDataTag.fontStyle) && control.control.fontStyle.size == 9)
        #expect(control.fontStyleData(for: ControlDataTag.fontStyle) == style)
        #expect(!control.setFontStyleData(style, for: ControlDataTag.text) && control.fontStyleData(for: ControlDataTag.text) == nil)
    }

    @Test func otherKindsHaveNoTag() {
        #expect(ControlDataTag.shape(of: ControlDataTag.fontStyle, for: .scrollBar) == .unsupported)
        #expect(made(.checkBox).fontStyleData(for: ControlDataTag.fontStyle) == nil)
    }

    @Test func theVariationUsesTheWindowsFont() {
        #expect(made(.checkBox, procID: 9).control.usesOwnersFont)
        #expect(!made(.checkBox, procID: 1).control.usesOwnersFont && !made(.checkBox).control.usesOwnersFont)
    }
}
