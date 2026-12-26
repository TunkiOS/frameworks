import GraphiteCore
import GraphiteControls
import Testing
@testable import HIToolboxPrivate

// What HISearchField.h says of a search field and its data tags, and
// HITextViews.h of when text is accepted.

@Suite struct SearchFieldTests {

    private func model(_ kind: ControlKind) -> ControlModel {
        ControlModel(address: 1, window: 1, control: Control(kind: kind, bounds: Rect(top: 10, left: 20, bottom: 30, right: 180)))
    }

    private func shape(_ tag: UInt32) -> ControlDataTag.Shape { ControlDataTag.shape(of: tag, for: .searchField) }

    @Test func kindPartsAndTags() {
        let field = model(.searchField)
        field.control.searchField = SearchField(attributes: .cancel)
        #expect(field.kindCode == 0x7372_6664 && field.isSearchField && ControlDataTag.hasTags(.searchField))
        #expect(field.rect(ofPart: 30) == field.control.searchCancelBounds && field.rect(ofPart: 31) == nil)
        #expect(field.rect(ofPart: 5) == field.control.editBox && field.rect(ofPart: 1) == nil)
        #expect(shape(ControlDataTag.cfString) == .pointer && shape(ControlDataTag.text) == .bytes)
        #expect(shape(EditTextTag.selection) == .fixed(size: 4) && shape(ControlDataTag.fontStyle) == .fixed(size: 24))
        #expect(shape(EditTextTag.password) == .unsupported && shape(EditTextTag.singleLine) == .unsupported)
        #expect(shape(ComboBoxTag.list) == .unsupported)
        #expect(field.searchMenuCorner(origin: Point(v: 100, h: 200)) == Point(v: 130, h: 220))
    }

    @Test func events() {
        #expect(TextFieldEvent.clicked(part: 30) == TextFieldEvent.cancelClicked)
        #expect(TextFieldEvent.clicked(part: 31) == TextFieldEvent.searchClicked)
        #expect(TextFieldEvent.clicked(part: 5) == nil && TextFieldEvent.clicked(part: 0) == nil)
    }

    @Test func returnAndEnterAcceptText() {
        for kind in [ControlKind.searchField, .comboBox] {
            let field = model(kind)
            #expect(field.acceptsText(on: 0x0D) && field.acceptsText(on: 0x03) && !field.acceptsText(on: 0x61))
        }
        #expect(!model(.editText(isPassword: false)).acceptsText(on: 0x0D))
        let disabled = model(.searchField)
        disabled.control.disable()
        #expect(!disabled.acceptsText(on: 0x0D))
    }

    @Test func changedTextIsNotAcceptedYet() {
        let field = model(.searchField)
        field.noteAcceptedText()
        #expect(!field.hasUnacceptedText)
        field.control.text = Array("tea".utf8)
        #expect(field.hasUnacceptedText)
        field.noteAcceptedText()
        #expect(!field.hasUnacceptedText)
        let classic = model(.editText(isPassword: false))
        classic.control.text = Array("tea".utf8)
        #expect(!classic.hasUnacceptedText)
    }
}
