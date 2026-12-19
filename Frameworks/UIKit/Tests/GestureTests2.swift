import Foundation
import UIKit

// Pinch, rotation, swipe and screen edge pan recognizers, the rest of the pan's reading methods, and
// taps with several fingers. Defaults are the ones the system's UIKit reports (read on Mac Catalyst).

/// Records the state and a value of the recognizer at each action.
final class ValueSink: NSObject {
    var states: [String] = []
    var values: [CGFloat] = []
    var read: (UIGestureRecognizer) -> CGFloat = { _ in 0 }
    @objc func fired(_ recognizer: UIGestureRecognizer) {
        states.append(name(recognizer.state))
        values.append(read(recognizer))
    }
    func clear() { states = []; values = [] }
}

func near(_ a: CGFloat, _ b: CGFloat, _ tolerance: CGFloat = 1e-9) -> Bool { abs(a - b) <= tolerance }

func runGestureTests2() {
    runDefaultTests()
    runPinchTests()
    runRotationTests()
    runSwipeTests()
    runEdgePanTests()
    runPanReadingTests()
    runMultiTouchTapTests()
}

func runDefaultTests() {
    let pinch = UIPinchGestureRecognizer()
    check(pinch.scale == 1 && pinch.velocity == 0 && pinch.state == .possible, "pinch defaults")
    let rotation = UIRotationGestureRecognizer()
    check(rotation.rotation == 0 && rotation.velocity == 0, "rotation defaults")
    let swipe = UISwipeGestureRecognizer()
    check(swipe.direction == .right && swipe.numberOfTouchesRequired == 1, "swipe defaults")
    let edge = UIScreenEdgePanGestureRecognizer()
    check(edge.edges.isEmpty && edge.minimumNumberOfTouches == 1 && edge.maximumNumberOfTouches == 1, "edge pan defaults")
    check((edge as UIGestureRecognizer) is UIPanGestureRecognizer, "an edge pan is a pan")
    let pan = UIPanGestureRecognizer()
    check(pan.minimumNumberOfTouches == 1 && pan.maximumNumberOfTouches == UInt(UInt32.max), "pan finger counts")
    check(pan.velocity(in: nil) == .zero && pan.translation(in: nil) == .zero, "a new pan has gone nowhere")
    pan.setTranslation(CGPoint(x: 5, y: 6), in: nil)
    check(pan.translation(in: nil) == .zero, "setting the translation with no finger down changes nothing")
    pan.minimumNumberOfTouches = 0
    pan.maximumNumberOfTouches = 0
    check(pan.minimumNumberOfTouches == 0 && pan.maximumNumberOfTouches == 0, "pan counts are kept as given")
    let tap = UITapGestureRecognizer()
    tap.numberOfTapsRequired = 0
    tap.numberOfTouchesRequired = 0
    check(tap.numberOfTapsRequired == 0 && tap.numberOfTouchesRequired == 0, "tap counts are kept as given")
    check(UIRectEdge.all.rawValue == 15 && UIRectEdge.top.rawValue == 1 && UIRectEdge.left.rawValue == 2
        && UIRectEdge.bottom.rawValue == 4 && UIRectEdge.right.rawValue == 8, "rect edge values")
    check(UISwipeGestureRecognizer.Direction.right.rawValue == 1 && UISwipeGestureRecognizer.Direction.left.rawValue == 2
        && UISwipeGestureRecognizer.Direction.up.rawValue == 4 && UISwipeGestureRecognizer.Direction.down.rawValue == 8, "swipe direction values")
}

func runPinchTests() {
    let (window, view) = makeWindow()
    let sink = ValueSink()
    let pinch = UIPinchGestureRecognizer(target: sink, action: #selector(ValueSink.fired(_:)))
    sink.read = { ($0 as! UIPinchGestureRecognizer).scale }
    view.addGestureRecognizer(pinch)
    let a = Finger(window, 100, 100, at: 0)
    check(pinch.numberOfTouches == 1 && sink.states.isEmpty, "one finger is not a pinch")
    let b = Finger(window, 150, 100, at: 0)
    b.move(151, 100, at: 0.1)
    check(sink.states.isEmpty && pinch.state == .possible, "a gap that barely changed does not begin")
    b.move(200, 100, at: 1)
    check(sink.states == ["began"] && near(sink.values[0], 2), "twice the gap is a scale of two")
    check(view.log.contains("cancelled"), "the view's touches are cancelled once it began")
    b.move(250, 100, at: 2)
    check(sink.states == ["began", "changed"] && near(pinch.scale, 3) && near(pinch.velocity, 1), "scale and velocity follow")
    pinch.scale = 1
    b.move(400, 100, at: 3)
    check(near(pinch.scale, 2), "setting the scale makes the current gap count as that factor")
    check(near(pinch.location(in: nil).x, 250) && near(pinch.location(in: nil).y, 100), "the location is the middle of the fingers")
    let c = Finger(window, 20, 20, at: 3.1)
    check(pinch.numberOfTouches == 2, "a third finger is not followed")
    c.up(at: 3.2)
    b.up(at: 3.3)
    check(sink.states == ["began", "changed", "changed", "ended"], "lifting a finger ends the pinch")
    check(pinch.numberOfTouches == 1, "one finger is still down")
    a.up(at: 3.4)
    check(pinch.state == .possible && pinch.scale == 1 && pinch.velocity == 0, "afterwards the pinch is reset")

    // Pulling together, and cancelling.
    sink.clear()
    let d = Finger(window, 50, 50, at: 10)
    let e = Finger(window, 250, 50, at: 10)
    e.move(150, 50, at: 11)
    check(near(pinch.scale, 0.5) && sink.states == ["began"], "half the gap is a scale of one half")
    e.cancel(at: 11.5)
    check(sink.states == ["began", "cancelled"], "a cancelled touch cancels the pinch")
    d.cancel(at: 11.6)

    // Fingers that never moved apart, or nothing but a lift, fail without action.
    sink.clear()
    let f = Finger(window, 50, 50, at: 20)
    let g = Finger(window, 80, 50, at: 20)
    g.up(at: 20.1)
    f.up(at: 20.2)
    check(sink.states.isEmpty && pinch.state == .possible, "lifting before moving makes no pinch")

    // Two fingers on the very same spot have no gap to scale from.
    let h = Finger(window, 70, 70, at: 30)
    let i = Finger(window, 70, 70, at: 30)
    i.move(90, 70, at: 31)
    check(sink.states.isEmpty, "no gap, no pinch")
    h.up(at: 31.1)
    i.up(at: 31.2)
}

func runRotationTests() {
    let (window, view) = makeWindow()
    let sink = ValueSink()
    let rotation = UIRotationGestureRecognizer(target: sink, action: #selector(ValueSink.fired(_:)))
    sink.read = { ($0 as! UIRotationGestureRecognizer).rotation }
    view.addGestureRecognizer(rotation)
    let a = Finger(window, 100, 100, at: 0)
    let b = Finger(window, 150, 100, at: 0)
    b.move(150, 101, at: 0.1)
    check(sink.states.isEmpty, "a turn of a degree or so does not begin")
    b.move(100, 150, at: 1)
    check(sink.states == ["began"] && near(sink.values[0], .pi / 2), "a quarter turn clockwise on screen is positive")
    b.move(50, 100, at: 2)
    check(sink.states.last == "changed" && near(rotation.rotation, .pi) && near(rotation.velocity, .pi / 2), "a half turn, at half a turn a second")
    b.move(100, 50, at: 3)
    check(near(rotation.rotation, 3 * .pi / 2), "the angle keeps counting past a half turn")
    rotation.rotation = 0
    b.move(150, 100, at: 4)
    check(near(rotation.rotation, .pi / 2), "setting the rotation starts the count again from there")
    b.up(at: 4.5)
    check(sink.states.last == "ended", "lifting a finger ends it")
    a.up(at: 4.6)
    check(rotation.state == .possible && rotation.rotation == 0, "afterwards it is reset")

    // The other way round.
    sink.clear()
    let c = Finger(window, 100, 100, at: 10)
    let d = Finger(window, 150, 100, at: 10)
    d.move(100, 50, at: 11)
    check(near(rotation.rotation, -.pi / 2), "counterclockwise is negative")
    d.cancel(at: 11.1)
    check(sink.states == ["began", "cancelled"], "cancelled")
    c.cancel(at: 11.2)

    // No turn at all, then lifted.
    sink.clear()
    let e = Finger(window, 100, 100, at: 20)
    let f = Finger(window, 150, 100, at: 20)
    f.up(at: 20.1)
    e.up(at: 20.2)
    check(sink.states.isEmpty && rotation.state == .possible, "no turn, no rotation")
}

func runSwipeTests() {
    let (window, view) = makeWindow()
    let sink = Sink()
    let swipe = UISwipeGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    view.addGestureRecognizer(swipe)
    var finger = Finger(window, 50, 100, at: 0)
    finger.move(80, 100, at: 0.1)
    check(sink.log.isEmpty, "not far enough yet")
    finger.move(110, 105, at: 0.2)
    check(sink.log == ["ended"], "a swipe right is discrete: it is recognized as soon as it has gone far enough")
    check(view.log.contains("cancelled"), "the view's touch is cancelled")
    finger.up(at: 0.3)
    check(swipe.state == .possible, "ready again")

    sink.log = []
    finger = Finger(window, 200, 100, at: 1)
    finger.move(100, 100, at: 1.1)
    finger.up(at: 1.2)
    check(sink.log.isEmpty, "left is not a direction that counts")
    swipe.direction = [.left, .up]
    finger = Finger(window, 200, 200, at: 2)
    finger.move(100, 190, at: 2.1)
    check(sink.log == ["ended"], "left counts once it is asked for")
    finger.up(at: 2.2)
    sink.log = []
    finger = Finger(window, 200, 200, at: 3)
    finger.move(205, 120, at: 3.1)
    check(sink.log == ["ended"], "so does up")
    finger.up(at: 3.2)
    sink.log = []
    finger = Finger(window, 100, 100, at: 4)
    finger.move(160, 160, at: 4.1)
    finger.move(160, 260, at: 4.2)
    finger.up(at: 4.3)
    check(sink.log.isEmpty, "down is not asked for")
    swipe.direction = .down
    finger = Finger(window, 100, 100, at: 5)
    finger.move(140, 190, at: 5.1)
    check(sink.log == ["ended"], "down, a little slanted")
    finger.up(at: 5.2)

    // A slant of more than half a right angle is no swipe in either direction.
    sink.log = []
    swipe.direction = [.right, .down]
    finger = Finger(window, 100, 100, at: 6)
    finger.move(150, 150, at: 6.1)
    check(sink.log == ["ended"], "exactly diagonal counts for both directions")
    finger.up(at: 6.2)
    sink.log = []
    swipe.direction = .right
    finger = Finger(window, 100, 100, at: 7)
    finger.move(160, 200, at: 7.1)
    finger.up(at: 7.2)
    check(sink.log.isEmpty, "mostly down is not right")
    swipe.direction = []
    finger = Finger(window, 100, 100, at: 8)
    finger.move(200, 100, at: 8.1)
    finger.up(at: 8.2)
    check(sink.log.isEmpty, "no directions, no swipe")

    // Two fingers.
    swipe.direction = .right
    swipe.numberOfTouchesRequired = 2
    check(swipe.numberOfTouchesRequired == 2, "the finger count reads back")
    finger = Finger(window, 50, 100, at: 10)
    finger.move(200, 100, at: 10.1)
    finger.up(at: 10.2)
    check(sink.log.isEmpty, "one finger is not a two-finger swipe")
    let first = Finger(window, 50, 100, at: 11)
    let second = Finger(window, 50, 140, at: 11)
    first.move(120, 100, at: 11.1)
    check(sink.log.isEmpty, "the middle of the fingers has not gone far enough")
    second.move(120, 140, at: 11.2)
    check(sink.log == ["ended"], "two fingers swiping together")
    first.up(at: 11.3)
    second.up(at: 11.4)
    sink.log = []
    let p = Finger(window, 50, 100, at: 12)
    let q = Finger(window, 50, 140, at: 12)
    let r = Finger(window, 50, 180, at: 12)
    p.move(250, 100, at: 12.1)
    check(sink.log.isEmpty && swipe.state == .failed, "a third finger fails it")
    p.up(at: 12.2)
    q.up(at: 12.3)
    r.up(at: 12.4)
}

func runEdgePanTests() {
    let (window, view) = makeWindow()
    let sink = ValueSink()
    let edge = UIScreenEdgePanGestureRecognizer(target: sink, action: #selector(ValueSink.fired(_:)))
    sink.read = { ($0 as! UIScreenEdgePanGestureRecognizer).translation(in: nil).x }
    view.addGestureRecognizer(edge)
    var finger = Finger(window, 5, 100, at: 0)
    finger.move(60, 100, at: 0.1)
    check(sink.states.isEmpty, "with no edges chosen nothing is recognized")
    finger.up(at: 0.2)

    edge.edges = .left
    check(edge.edges == .left, "the edges read back")
    finger = Finger(window, 100, 100, at: 1)
    finger.move(160, 100, at: 1.1)
    finger.up(at: 1.2)
    check(sink.states.isEmpty, "a pan that starts away from the edge fails")

    finger = Finger(window, 10, 100, at: 2)
    finger.move(14, 100, at: 2.1)
    check(sink.states.isEmpty, "it begins as a pan does, after a few points")
    finger.move(40, 100, at: 2.2)
    check(sink.states == ["began"] && near(sink.values[0], 30), "a pan from the left edge")
    finger.move(90, 100, at: 2.3)
    finger.up(at: 2.4)
    check(sink.states == ["began", "changed", "ended"] && near(sink.values[1], 80), "it goes on and ends")

    sink.clear()
    edge.edges = .right
    finger = Finger(window, 295, 100, at: 3)
    finger.move(250, 100, at: 3.1)
    check(sink.states == ["began"] && near(sink.values[0], -45), "from the right edge")
    finger.up(at: 3.2)
    sink.clear()
    finger = Finger(window, 5, 100, at: 4)
    finger.move(60, 100, at: 4.1)
    finger.up(at: 4.2)
    check(sink.states.isEmpty, "the left edge is not chosen")

    edge.edges = [.top, .bottom]
    finger = Finger(window, 150, 295, at: 5)
    finger.move(150, 240, at: 5.1)
    check(sink.states == ["began"], "the bottom edge")
    finger.up(at: 5.2)
    sink.clear()
    finger = Finger(window, 150, 3, at: 6)
    finger.move(150, 60, at: 6.1)
    check(sink.states == ["began"], "the top edge")
    finger.up(at: 6.2)

    // One finger at most, until the app says otherwise.
    sink.clear()
    edge.edges = .left
    finger = Finger(window, 5, 100, at: 7)
    let second = Finger(window, 100, 100, at: 7.1)
    finger.move(60, 100, at: 7.2)
    check(sink.states.isEmpty, "a second finger fails it")
    finger.up(at: 7.3)
    second.up(at: 7.4)
    edge.maximumNumberOfTouches = 2
    check(edge.maximumNumberOfTouches == 2, "the maximum can be raised")
}

func runPanReadingTests() {
    let (window, view) = makeWindow()
    let sink = ValueSink()
    let pan = UIPanGestureRecognizer(target: sink, action: #selector(ValueSink.fired(_:)))
    sink.read = { ($0 as! UIPanGestureRecognizer).translation(in: nil).x }
    view.addGestureRecognizer(pan)
    var finger = Finger(window, 100, 100, at: 0)
    finger.move(105, 100, at: 0.5)
    check(sink.states.isEmpty, "five points is not enough")
    finger.move(130, 100, at: 1)
    check(sink.states == ["began"] && near(sink.values[0], 30), "translation from where the fingers were")
    check(pan.velocity(in: nil) == .zero, "no velocity yet at the first report")
    finger.move(150, 110, at: 2)
    check(near(pan.translation(in: nil).x, 50) && near(pan.translation(in: nil).y, 10), "translation follows")
    check(near(pan.velocity(in: nil).x, 20) && near(pan.velocity(in: nil).y, 10), "velocity in points a second")
    pan.setTranslation(.zero, in: nil)
    check(pan.translation(in: nil) == .zero, "set to zero")
    finger.move(160, 110, at: 3)
    check(near(pan.translation(in: nil).x, 10) && near(pan.translation(in: nil).y, 0), "later movement is counted from the new zero")
    pan.setTranslation(CGPoint(x: 100, y: 100), in: nil)
    check(near(pan.translation(in: nil).x, 100) && near(pan.translation(in: nil).y, 100), "or from any value")
    finger.up(at: 3.1)
    check(sink.states.last == "ended", "ended")
    check(pan.state == .possible, "reset afterwards")

    // A view's own coordinates: a view scaled up by two sees half the distance.
    let inner = TouchLog(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    inner.transform = CGAffineTransform(scaleX: 2, y: 2)
    window.addSubview(inner)
    let innerPan = UIPanGestureRecognizer()
    inner.addGestureRecognizer(innerPan)
    finger = Finger(window, 50, 50, at: 10)
    finger.move(90, 50, at: 10.1)
    check(near(innerPan.translation(in: inner).x, 20), "translation in a scaled view")
    check(near(innerPan.translation(in: nil).x, 40), "and in the window")
    innerPan.setTranslation(CGPoint(x: 5, y: 0), in: inner)
    check(near(innerPan.translation(in: nil).x, 10), "setting it in a view's coordinates")
    finger.up(at: 10.2)
    inner.removeFromSuperview()

    // Finger counts.
    sink.clear()
    let two = UIPanGestureRecognizer(target: sink, action: #selector(ValueSink.fired(_:)))
    two.minimumNumberOfTouches = 2
    sink.read = { ($0 as! UIPanGestureRecognizer).translation(in: nil).x }
    view.removeGestureRecognizer(pan)
    view.addGestureRecognizer(two)
    finger = Finger(window, 100, 100, at: 20)
    finger.move(150, 100, at: 20.1)
    check(sink.states.isEmpty, "one finger is too few")
    let other = Finger(window, 100, 150, at: 20.2)
    finger.move(200, 100, at: 20.3)
    check(sink.states == ["began"], "two fingers pan")
    other.up(at: 20.4)
    finger.up(at: 20.5)
    view.removeGestureRecognizer(two)

    let one = UIPanGestureRecognizer(target: sink, action: #selector(ValueSink.fired(_:)))
    one.maximumNumberOfTouches = 1
    view.addGestureRecognizer(one)
    sink.clear()
    finger = Finger(window, 100, 100, at: 30)
    let extra = Finger(window, 100, 150, at: 30.1)
    finger.move(160, 100, at: 30.2)
    check(sink.states.isEmpty, "a second finger fails a pan limited to one")
    extra.up(at: 30.3)
    finger.up(at: 30.4)
    view.removeGestureRecognizer(one)
}

func runMultiTouchTapTests() {
    let (window, view) = makeWindow()
    let sink = Sink()
    let tap = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    tap.numberOfTouchesRequired = 2
    tap.numberOfTapsRequired = 2
    view.addGestureRecognizer(tap)
    func twoFingerTap(at time: TimeInterval) {
        let a = Finger(window, 100, 100, at: time)
        let b = Finger(window, 140, 100, at: time + 0.01)
        a.up(at: time + 0.05)
        b.up(at: time + 0.06)
    }
    twoFingerTap(at: 0)
    check(sink.log.isEmpty && tap.state == .possible, "one two-finger tap is not two")
    twoFingerTap(at: 0.2)
    check(sink.log == ["ended"], "two taps with two fingers")
    sink.log = []
    let a = Finger(window, 100, 100, at: 1)
    a.up(at: 1.05)
    let b = Finger(window, 100, 100, at: 1.1)
    let c = Finger(window, 140, 100, at: 1.1)
    b.up(at: 1.15)
    c.up(at: 1.16)
    check(sink.log.isEmpty, "a tap with one finger does not count toward taps with two")
    let d = Finger(window, 100, 100, at: 2)
    let e = Finger(window, 140, 100, at: 2)
    let f = Finger(window, 180, 100, at: 2)
    f.up(at: 2.05)
    e.up(at: 2.06)
    d.up(at: 2.07)
    check(sink.log.isEmpty, "three fingers are too many for a two-finger tap")
}
