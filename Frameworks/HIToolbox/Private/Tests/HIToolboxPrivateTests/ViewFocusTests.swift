import GraphiteCore
import GraphiteControls
import Testing
@testable import HIToolboxPrivate

@Suite struct ViewFocusTests {

    @Test func optionsThatCantBeTogetherAreRefused() {
        #expect([0, 1, 2, 4, 5, 6].allSatisfy { ViewFocusOptions($0) != nil })
        #expect(ViewFocusOptions(3) == nil && ViewFocusOptions(7) == nil && ViewFocusOptions(8) == nil)
        #expect(ViewFocusOptions(5)?.contains(.withoutWrapping) == true && ViewFocusOptions(1)?.contains(.withoutWrapping) == false)
    }

    @Test func aFocusedPartShowsWhileItsControlIsUsable() throws {
        let registry = ControlRegistry()
        _ = try registry.makeRoot(window: 1, address: 10)
        let field = ControlModel(address: 11, window: 1, control: Control(kind: .editText(isPassword: false), bounds: .zero))
        registry.add(field)
        #expect(!field.showsFocus(part: 0))
        try registry.list(of: 1).setViewFocus(field.control, part: .editText)
        #expect(field.showsFocus(part: 0) && field.showsFocus(part: ControlPart.editText.rawValue) && !field.showsFocus(part: 3))
        field.control.disable()
        #expect(!field.showsFocus(part: 0))
        field.control.enable()
        registry.root(of: 1)?.control.deactivate()
        #expect(!field.showsFocus(part: 0))
    }
}
