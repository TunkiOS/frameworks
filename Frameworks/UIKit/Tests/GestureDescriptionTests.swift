import Foundation
import UIKit

// What gesture recognizers print for themselves, recorded from the system's UIKit on Mac Catalyst 27.0, with P for an
// address and N for a recognizer's number, which counts the recognizers made.

private func described(_ recognizer: UIGestureRecognizer) -> String {
    recognizer.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression)
        .replacingOccurrences(of: "; id = [0-9]+;", with: "; id = N;", options: .regularExpression)
}

@MainActor private func expect(_ recognizer: UIGestureRecognizer, _ text: String, _ what: String) {
    let found = described(recognizer)
    check(found == text, "QUIRK: \(what) is described as \(text) (here: \(found))")
}

private final class Listener: NSObject {
    @objc func go(_ recognizer: UIGestureRecognizer) {}
    @objc func stop() {}
}

@objc(DescribedPan) private final class DescribedPan: UIPanGestureRecognizer {}

@MainActor func runGestureDescriptionTests() {
    let listener = Listener(), target = NSStringFromClass(Listener.self), go = #selector(Listener.go(_:)), stop = #selector(Listener.stop)
    let tap = UITapGestureRecognizer(target: listener, action: go)
    let rest = "; target= <(action=go:, target=<\(target) P>)>"
    expect(tap, "<UITapGestureRecognizer: P; id = N; state = Possible; view = (nil)\(rest)>", "a tap recognizer")
    expect(UIPanGestureRecognizer(), "<UIPanGestureRecognizer: P; id = N; state = Possible; view = (nil)>", "one with no target")
    tap.numberOfTapsRequired = 2
    tap.numberOfTouchesRequired = 3
    tap.buttonMaskRequired = .secondary
    expect(tap, "<UITapGestureRecognizer: P; id = N; state = Possible; view = (nil)\(rest); numberOfTapsRequired = 2; numberOfTouchesRequired = 3; buttonMaskRequired = 2>",
           "a tap of more")
    let press = UILongPressGestureRecognizer()
    expect(press, "<UILongPressGestureRecognizer: P; id = N; state = Possible; view = (nil); numberOfTapsRequired = 0; minimumPressDuration = 0.5>", "a long press")
    press.minimumPressDuration = 2
    press.numberOfTapsRequired = 1
    press.numberOfTouchesRequired = 2
    expect(press, "<UILongPressGestureRecognizer: P; id = N; state = Possible; view = (nil); numberOfTouchesRequired = 2; minimumPressDuration =  2>", "a longer one")
    let swipe = UISwipeGestureRecognizer()
    expect(swipe, "<UISwipeGestureRecognizer: P; id = N; state = Possible; view = (nil); direction = right>", "a swipe")
    swipe.direction = [.left, .down]
    swipe.numberOfTouchesRequired = 2
    expect(swipe, "<UISwipeGestureRecognizer: P; id = N; state = Possible; view = (nil); numberOfTouchesRequired = 2; direction = left,down>", "a swipe two ways")
    expect(UIScreenEdgePanGestureRecognizer(), "<UIScreenEdgePanGestureRecognizer: P; id = N; state = Possible; delaysTouchesBegan = YES; view = (nil)>", "an edge pan")

    let view = UIView(), own = DescribedPan(target: listener, action: go)
    own.addTarget(listener, action: stop)
    own.name = "nm"
    own.isEnabled = false
    own.cancelsTouchesInView = false
    own.delaysTouchesBegan = true
    own.delaysTouchesEnded = false
    view.addGestureRecognizer(own)
    expect(own, """
    <DescribedPan: P (nm); id = N; baseClass = UIPanGestureRecognizer; state = Possible; enabled = NO; cancelsTouchesInView = NO; \
    delaysTouchesBegan = YES; delaysTouchesEnded = NO; view = <UIView: P>; targets= <(
        "(action=go:, target=<\(target) P>)",
        "(action=stop, target=<\(target) P>)"
    )>>
    """, "a program's recognizer with everything set")

    let first = UIPinchGestureRecognizer(), second = UIRotationGestureRecognizer()
    second.require(toFail: first)
    expect(second, """
    <UIRotationGestureRecognizer: P; id = N; state = Possible; view = (nil); must-fail = {
            <UIPinchGestureRecognizer: P; id = N; state = Possible; view = (nil)>
        }>
    """, "one that waits for another")
    expect(first, """
    <UIPinchGestureRecognizer: P; id = N; state = Possible; view = (nil); must-fail-for = {
            <UIRotationGestureRecognizer: P; id = N; state = Possible; view = (nil)>
        }>
    """, "one that another waits for")
    func number(_ recognizer: UIGestureRecognizer) -> Int? {
        recognizer.description.range(of: "(?<=; id = )[0-9]+", options: .regularExpression).flatMap { Int(recognizer.description[$0]) }
    }
    check(number(second) == number(first).map { $0 + 1 }, "recognizers are numbered as they are made")

    let scroll = UIScrollView()
    scroll.maximumZoomScale = 3
    for recognizer in [scroll.panGestureRecognizer, scroll.pinchGestureRecognizer].compactMap({ $0 }) {
        check(!recognizer.delaysTouchesEnded && !recognizer.delaysTouchesBegan && recognizer.cancelsTouchesInView,
              "QUIRK: a scroll view's \(type(of: recognizer)) does not hold back the end of a touch")
        check(described(recognizer).hasPrefix("<\(NSStringFromClass(type(of: recognizer))): P; id = N; state = Possible; delaysTouchesEnded = NO; view = <UIScrollView: P>"),
              "and names no other class, being UIKit's own: \(described(recognizer))")
    }
}
