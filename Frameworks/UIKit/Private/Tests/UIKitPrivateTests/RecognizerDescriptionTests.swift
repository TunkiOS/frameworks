import Testing
@testable import UIKitPrivate

/// Lines read from the system's gesture recognizers on Mac Catalyst 27.0, with the addresses replaced.
struct RecognizerDescriptionTests {
    func recognizer(_ name: String = "UITapGestureRecognizer", _ change: (inout RecognizerDescription) -> Void = { _ in }) -> String {
        var made = RecognizerDescription(object: .init(name: name, address: 0xAB), number: 3, state: 0)
        change(&made)
        return made.line
    }

    @Test func newRecognizer() {
        #expect(recognizer() == "<UITapGestureRecognizer: 0xab; id = 3; state = Possible; view = (nil)>")
    }

    @Test func everyField() {
        let line = recognizer("Mine") {
            $0.label = "nm"
            $0.baseClass = "UIPanGestureRecognizer"
            $0.state = 2
            $0.isEnabled = false
            $0.cancelsTouches = false
            $0.delaysBegan = true
            $0.delaysEnded = false
            $0.view = .init(name: "UIView", address: 1)
            $0.targets = [("go:", .init(name: "Target", address: 2))]
            $0.details = [("direction", "right")]
        }
        #expect(line == "<Mine: 0xab (nm); id = 3; baseClass = UIPanGestureRecognizer; state = Changed; enabled = NO; "
            + "cancelsTouchesInView = NO; delaysTouchesBegan = YES; delaysTouchesEnded = NO; view = <UIView: 0x1>; "
            + "target= <(action=go:, target=<Target 0x2>)>; direction = right>")
    }

    @Test func listsOfTargetsAndRecognizers() {
        let line = recognizer {
            $0.targets = [("go:", .init(name: "Target", address: 2)), ("stop", .init(name: nil, address: 0))]
            $0.mustFail = ["<A>", "<B>"]
            $0.mustFailFor = ["<C>"]
        }
        #expect(line == """
        <UITapGestureRecognizer: 0xab; id = 3; state = Possible; view = (nil); targets= <(
            "(action=go:, target=<Target 0x2>)",
            "(action=stop, target=<(null) 0x0>)"
        )>; must-fail = {
                <A>,
                <B>
            }; must-fail-for = {
                <C>
            }>
        """)
    }

    @Test func fieldsOfClasses() {
        func text(_ fields: [(name: String, value: String)]) -> String { fields.map { "\($0.name) = \($0.value)" }.joined(separator: "; ") }
        #expect(text(RecognizerDescription.counts(taps: 2, touches: 3)) == "numberOfTapsRequired = 2; numberOfTouchesRequired = 3")
        #expect(text(RecognizerDescription.counts(taps: 1, touches: 1)) == "" && text(RecognizerDescription.counts(taps: 0, touches: 1)) == "numberOfTapsRequired = 0")
        #expect(text(RecognizerDescription.counts(taps: nil, touches: 2)) == "numberOfTouchesRequired = 2")
        let durations: [(Double, String)] = [(0.5, "0.5"), (0.25, "0.25"), (1, " 1"), (12.5, "12.5"), (0.1234567891, "0.123457"), (100, "100"), (1e-7, "1e-07")]
        for (seconds, expected) in durations { #expect(text(RecognizerDescription.duration(seconds)) == "minimumPressDuration = \(expected)") }
        #expect(RecognizerDescription.duration(0).isEmpty && RecognizerDescription.directions(0).isEmpty)
        #expect(text(RecognizerDescription.directions(15)) == "direction = right,left,up,down")
        #expect(text(RecognizerDescription.directions(9)) == "direction = right,down")
    }

    @Test func states() {
        #expect((0...6).map(RecognizerDescription.name(ofState:)) == ["Possible", "Began", "Changed", "Ended", "Cancelled", "Failed", "6"])
    }
}
