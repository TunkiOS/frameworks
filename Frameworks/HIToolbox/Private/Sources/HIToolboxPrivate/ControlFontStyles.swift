// Control font styles as control data: which kinds have the tag, and a
// ControlFontStyleRec's bytes. What the fields mean, and drawing with
// them, are GraphiteControls'.

import GraphiteCore
import Graphite2D
import GraphiteControls

public extension ControlDataTag {
    /// kControlFontStyleTag: a control's font style, a ControlFontStyleRec.
    static let fontStyle: UInt32 = 0x666F_6E74

    /// Whether the headers give a kind the font style tag.
    static func hasFontStyle(_ kind: ControlKind?) -> Bool {
        switch kind {
        case .staticText, .editText, .comboBox, .searchField, .clock, .listBox, .tabs, .groupBox, .secondaryGroupBox, .checkGroupBox, .popUpGroupBox:
            return true
        default:
            return false
        }
    }
}

public extension ControlFontStyle {

    /// A ControlFontStyleRec's size: six SInt16s and two RGBColors.
    static let recordSize = 24

    /// The style a ControlFontStyleRec holds; nil for another size.
    init?(record: [UInt8]) {
        guard record.count == Self.recordSize else { return nil }
        func word(_ index: Int) -> UInt16 {
            record.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: index * 2, as: UInt16.self) }
        }
        func signed(_ index: Int) -> Int16 { Int16(bitPattern: word(index)) }
        self.init(flags: Flags(rawValue: word(0)), font: signed(1), size: signed(2), face: UInt8(truncatingIfNeeded: word(3)),
                  mode: signed(4), justification: signed(5),
                  foreColor: RGBColor(red: word(6), green: word(7), blue: word(8)),
                  backColor: RGBColor(red: word(9), green: word(10), blue: word(11)))
    }

    /// The style as a ControlFontStyleRec's bytes.
    var record: [UInt8] {
        let words = [flags.rawValue, UInt16(bitPattern: font), UInt16(bitPattern: size), UInt16(face), UInt16(bitPattern: mode),
                     UInt16(bitPattern: justification), foreColor.red, foreColor.green, foreColor.blue,
                     backColor.red, backColor.green, backColor.blue]
        return words.withUnsafeBytes { Array($0) }
    }
}

public extension ControlModel {

    /// The font style as GetControlData gives it; nil for another tag, or
    /// a kind without it.
    func fontStyleData(for tag: UInt32) -> [UInt8]? {
        tag == ControlDataTag.fontStyle && ControlDataTag.hasFontStyle(control.kind) ? control.fontStyle.record : nil
    }

    /// Takes a font style from SetControlData. False for another tag, or a
    /// kind without it.
    @discardableResult
    func setFontStyleData(_ bytes: [UInt8], for tag: UInt32) -> Bool {
        guard tag == ControlDataTag.fontStyle, ControlDataTag.hasFontStyle(control.kind),
              let style = ControlFontStyle(record: bytes) else { return false }
        control.fontStyle = style
        return true
    }
}
