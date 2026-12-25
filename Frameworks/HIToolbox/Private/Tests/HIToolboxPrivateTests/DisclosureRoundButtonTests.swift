import Testing
import GraphiteCore
import GraphiteControls
@testable import HIToolboxPrivate

// A disclosure button made to toggle itself turns over when a click ends
// in it; a round button keeps its content and its size. The kind codes
// are the SDK's.
@Suite struct DisclosureRoundButtonTests {

    private let bounds = Rect(top: 10, left: 10, bottom: 40, right: 40)

    private func made(_ kind: ControlKind) -> ControlModel {
        ControlModel(address: 1, window: 1, control: Control(kind: kind, bounds: bounds))
    }

    @Test func theKindCodes() {
        #expect(made(.disclosureButton).kindCode == 0x6469_7362)
        #expect(made(.roundButton(isLarge: false)).kindCode == 0x726E_6462)
        #expect(made(.roundButton(isLarge: true)).kindCode == 0x726E_6462)
    }

    @Test func aDisclosureButtonTurnsOverWhenItTogglesItself() {
        let button = made(.disclosureButton)
        button.control.maximum = 1
        let inside = Point(v: 20, h: 20)
        func click(endingAt end: Point) -> Int16 {
            let tracking = ControlTrack(model: button, start: inside)
            _ = tracking.start()
            return tracking.end(at: end)
        }
        // Left alone, a click answers the part and changes nothing.
        #expect(click(endingAt: inside) == 10 && button.control.value == 0)
        button.togglesItself = true
        #expect(click(endingAt: inside) == 10 && button.control.value == 1)
        #expect(click(endingAt: Point(v: 100, h: 100)) == 0 && button.control.value == 1)
        #expect(click(endingAt: inside) == 10 && button.control.value == 0)
    }

    @Test func aRoundButtonsTags() {
        for kind in [ControlKind.roundButton(isLarge: false), .roundButton(isLarge: true)] {
            #expect(ControlDataTag.shape(of: ControlDataTag.content, for: kind) == .fixed(size: ControlContent.size))
            #expect(ControlDataTag.shape(of: ControlDataTag.size, for: kind) == .fixed(size: 2))
            #expect(ControlDataTag.hasTags(kind))
        }
        #expect(ControlDataTag.shape(of: ControlDataTag.size, for: .disclosureButton) == .unsupported)
        #expect(!ControlDataTag.hasTags(.disclosureButton) && ControlDataTag.largeSize == 2)
    }
}
