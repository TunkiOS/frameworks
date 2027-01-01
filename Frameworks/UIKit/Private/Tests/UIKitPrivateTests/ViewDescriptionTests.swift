import Testing
@testable import UIKitPrivate

/// Lines read from the system's views and layout guides on Mac Catalyst 27.0, with the addresses replaced.
struct ViewDescriptionTests {
    let layer = "<CALayer: 0x1>"

    func view(_ change: (inout ViewDescription) -> Void = { _ in }) -> String {
        var made = ViewDescription(name: "UIView", address: 0xAB, frame: (1, 2, 3.5, 1 / 3.0), layer: layer)
        change(&made)
        return made.line
    }

    @Test func newView() {
        #expect(view() == "<UIView: 0xab; frame = (1 2; 3.5 0.333333); layer = <CALayer: 0x1>>")
        #expect(view { $0.frame = (0, 100_000_000, 1e20, 0.00001) } == "<UIView: 0xab; frame = (0 1e+08; 1e+20 1e-05); layer = <CALayer: 0x1>>")
    }

    @Test func everyField() {
        let line = view {
            $0.transform = [2, 0, 0, 2, 0, 0]
            $0.text = "abc"
            $0.clipsToBounds = true
            $0.alpha = 0.25
            $0.isHidden = true
            $0.isOpaque = false
            $0.autoresizing = 18
            $0.autoresizesSubviews = false
            $0.isUserInteractionEnabled = false
            $0.tintColor = "T"
            $0.tag = -3
            $0.gestureRecognizers = "G"
            $0.animations = [("x", "A"), ("y", "B")]
            $0.backgroundColor = "C"
            $0.details = [("image", "I")]
            $0.trailing = ["value: 0.500000"]
        }
        #expect(line == "<UIView: 0xab; frame = (1 2; 3.5 0.333333); transform = [2, 0, 0, 2, 0, 0]; text = 'a...c' (length = 3); "
            + "clipsToBounds = YES; alpha = 0.25; hidden = YES; opaque = NO; autoresize = W+H; autoresizesSubviews = NO; "
            + "userInteractionEnabled = NO; tintColor = T; tag = -3; gestureRecognizers = G; animations = { x=A; y=B; }; "
            + "backgroundColor = C; image = I; layer = <CALayer: 0x1>; value: 0.500000>")
    }

    @Test func transforms() {
        #expect(view { $0.transform = [0.54030230586813977, 0.8414709848078965, -0.8414709848078965, 0.54030230586813977, 0, 0] }
            .contains("; transform = [0.54030230586813977, 0.8414709848078965, -0.8414709848078965, 0.54030230586813977, 0, 0]; "))
        #expect(view { $0.transform = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1] }
            .contains("; transform3D = [1, 0, 0, 0; 0, 1, 0, 0; 0, 0, 2, 0; 0, 0, 0, 1]; "))
        #expect(view { $0.anchorPoint = (0, 0) }.contains("; anchorPoint = (0, 0); "))
    }

    @Test func autoresizing() {
        #expect(ViewDescription.names(ofAutoresizing: 63) == "LM+W+RM+TM+H+BM")
        #expect(ViewDescription.names(ofAutoresizing: 2) == "W")
        #expect(ViewDescription.names(ofAutoresizing: 32) == "BM")
    }

    @Test func layoutGuides() {
        #expect(LayoutGuideDescription.line(name: "UILayoutGuide", address: 0xAB, identifier: "", frame: (0, 0, 0, 0), owner: nil)
            == "<UILayoutGuide: 0xab - \"\", layoutFrame = {{0, 0}, {0, 0}}, owningView = (null)>")
        #expect(LayoutGuideDescription.line(name: "UILayoutGuide", address: 0xAB, identifier: "id", frame: (5, 5, 20.5, 20), owner: "V")
            == "<UILayoutGuide: 0xab - \"id\", layoutFrame = {{5, 5}, {20.5, 20}}, owningView = V>")
    }
}
