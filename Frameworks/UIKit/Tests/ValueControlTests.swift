import Foundation
import UIKit

// UISwitch, UISlider, UIStepper, UIProgressView and UIActivityIndicatorView.
// Sizes and limits marked "observed" were read from the system's UIKit on
// Mac Catalyst 27.0 through the same calls.

final class ChangeCounter: NSObject {
    var count = 0
    @objc func changed(_ sender: Any) { count += 1 }
}

/// A window with one control, and a sink for its value changed events.
func hostControl(_ control: UIControl) -> (UIWindow, ChangeCounter) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    window.addSubview(control)
    window.makeKeyAndVisible()
    let sink = ChangeCounter()
    control.addTarget(sink, action: #selector(ChangeCounter.changed(_:)), for: .valueChanged)
    return (window, sink)
}

func runValueControlTests() {
    runSwitchTests()
    runSliderTests()
    runStepperTests()
    runProgressTests()
    runActivityIndicatorTests()
}

func runSwitchTests() {
    let toggle = UISwitch(frame: CGRect(x: 10, y: 10, width: 300, height: 300))
    // Observed: a switch is 63 by 28 whatever its frame; its intrinsic size is 61 by 28.
    check(toggle.frame == CGRect(x: 10, y: 10, width: 63, height: 28), "the switch's own size: \(toggle.frame)")
    toggle.frame = CGRect(x: 5, y: 5, width: 1, height: 1)
    check(toggle.frame.size == CGSize(width: 63, height: 28), "a new frame keeps the size")
    check(toggle.sizeThatFits(.zero) == CGSize(width: 63, height: 28) && toggle.intrinsicContentSize == CGSize(width: 61, height: 28), "sizes")
    check(!toggle.isOn && toggle.style == .sliding && toggle.preferredStyle == .automatic && toggle.title == nil, "defaults")
    toggle.isOn = true
    check(toggle.isOn && !toggle.isSelected && toggle.state == .normal, "on is not selected")
    toggle.setOn(false, animated: true)

    let (window, sink) = hostControl(toggle)
    let finger = Finger(window, 20, 20, at: 1)
    finger.up(at: 1.1)
    check(toggle.isOn && sink.count == 1, "a tap turns it on and sends value changed")
    let away = Finger(window, 20, 20, at: 2)
    away.move(300, 250, at: 2.1)
    away.up(at: 2.2)
    check(toggle.isOn && sink.count == 1, "a touch lifted outside changes nothing")
    toggle.isOn = false
    check(sink.count == 1, "setting it sends nothing")
}

func runSliderTests() {
    let slider = UISlider()
    // Observed: 100 by 34 with no frame; 0 in 0 to 1; continuous.
    check(slider.frame == CGRect(x: 0, y: 0, width: 100, height: 34), "a slider's frame: \(slider.frame)")
    check(slider.value == 0 && slider.minimumValue == 0 && slider.maximumValue == 1 && slider.isContinuous, "defaults")
    slider.value = 5
    check(slider.value == 1, "a value above the maximum takes it")
    slider.maximumValue = 10
    slider.value = 5
    slider.minimumValue = 7
    check(slider.value == 7, "a raised minimum lifts the value")
    slider.minimumValue = 0
    slider.maximumValue = 3
    check(slider.value == 3, "a lowered maximum lowers the value")
    slider.minimumValue = 20
    check(slider.minimumValue == 20 && slider.maximumValue == 20 && slider.value == 20, "a minimum above the maximum takes the maximum along")
    slider.maximumValue = -5
    check(slider.minimumValue == -5 && slider.value == -5, "and the other way round")
    slider.minimumValue = 0
    slider.maximumValue = 10
    slider.value = .nan
    check(slider.value == 10, "NaN takes the maximum")

    // Observed geometry for a 200 by 34 slider.
    let wide = UISlider(frame: CGRect(x: 0, y: 0, width: 200, height: 34))
    let track = wide.trackRect(forBounds: wide.bounds)
    check(track == CGRect(x: 0, y: 14, width: 200, height: 6), "the track: \(track)")
    check(wide.thumbRect(forBounds: wide.bounds, trackRect: track, value: 0.5) == CGRect(x: 82, y: 5, width: 37, height: 24), "the thumb in the middle")
    check(wide.thumbRect(forBounds: wide.bounds, trackRect: track, value: 0) == CGRect(x: 0, y: 5, width: 37, height: 24), "the thumb at the start")
    check(wide.thumbRect(forBounds: wide.bounds, trackRect: track, value: 1) == CGRect(x: 163, y: 5, width: 37, height: 24), "the thumb at the end")
    check(wide.minimumValueImageRect(forBounds: wide.bounds) == .zero && wide.maximumValueImageRect(forBounds: wide.bounds) == .zero, "no value images, no room")
    check(wide.sizeThatFits(.zero) == CGSize(width: 37, height: 34) && wide.intrinsicContentSize == CGSize(width: -1, height: 34), "sizes")

    let image = UIImage()
    wide.setThumbImage(image, for: .normal)
    check(wide.thumbImage(for: .highlighted) === image && wide.currentThumbImage === image, "a state falls back to the normal image")
    check(wide.minimumTrackImage(for: .normal) == nil && wide.thumbTintColor == nil, "nothing else set")
    wide.setThumbImage(nil, for: .normal)

    // Dragging the thumb.
    let (window, sink) = hostControl(wide)
    let finger = Finger(window, 18, 17, at: 1)
    check(wide.isTracking, "a touch on the thumb starts a drag")
    finger.move(99.5, 17, at: 1.1)
    check(abs(wide.value - 0.5) < 0.001 && sink.count == 1, "the thumb follows: \(wide.value)")
    finger.move(500, 17, at: 1.2)
    check(wide.value == 1 && sink.count == 2, "it stops at the end")
    finger.up(at: 1.3)
    check(sink.count == 2, "lifting sends nothing more")

    wide.isContinuous = false
    wide.value = 0
    let slow = Finger(window, 18, 17, at: 2)
    slow.move(99.5, 17, at: 2.1)
    check(sink.count == 2, "not continuous: nothing while dragging")
    slow.up(at: 2.2)
    check(sink.count == 3, "value changed once the drag ends")

    let miss = Finger(window, 190, 17, at: 3)
    check(!wide.isTracking, "a touch away from the thumb does not drag")
    miss.up(at: 3.1)
}

func runStepperTests() {
    let stepper = UIStepper(frame: CGRect(x: 3, y: 4, width: 10, height: 10))
    // Observed: 94 by 32 at any frame; 0 in 0 to 100, steps of 1, continuous and repeating, not wrapping.
    check(stepper.frame == CGRect(x: 3, y: 4, width: 94, height: 32), "a stepper's frame: \(stepper.frame)")
    check(stepper.value == 0 && stepper.minimumValue == 0 && stepper.maximumValue == 100 && stepper.stepValue == 1, "defaults")
    check(stepper.isContinuous && stepper.autorepeat && !stepper.wraps, "flags")
    stepper.value = 200
    check(stepper.value == 100, "the value is kept in range")
    stepper.value = .nan
    check(stepper.value == 100, "NaN takes the maximum")
    stepper.minimumValue = 200
    check(stepper.maximumValue == 200 && stepper.value == 200, "a minimum above the maximum raises it")
    let image = UIImage()
    stepper.setIncrementImage(image, for: .normal)
    check(stepper.incrementImage(for: .normal) === image && stepper.incrementImage(for: .highlighted) == nil, "images have no fallback")
    check(stepper.backgroundImage(for: .normal) == nil && stepper.dividerImage(forLeftSegmentState: .normal, rightSegmentState: .normal) == nil, "no images to start with")

    let counter = UIStepper(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
    counter.maximumValue = 10
    counter.stepValue = 4
    let (window, sink) = hostControl(counter)
    func tap(_ x: CGFloat, at time: TimeInterval) { let f = Finger(window, x, 16, at: time); f.up(at: time + 0.05) }
    tap(80, at: 1)
    check(counter.value == 4 && sink.count == 1, "the plus half steps up: \(counter.value)")
    tap(80, at: 2); tap(80, at: 3)
    check(counter.value == 10 && sink.count == 3, "a step past the maximum stops there")
    tap(80, at: 4)
    check(counter.value == 10 && sink.count == 3, "at the maximum the plus half does nothing")
    tap(10, at: 5)
    check(counter.value == 6 && sink.count == 4, "the minus half steps down")
    counter.wraps = true
    counter.value = 10
    tap(80, at: 6)
    check(counter.value == 0 && sink.count == 5, "wrapping goes round to the minimum")
    tap(10, at: 7)
    check(counter.value == 10, "and the other way to the maximum")
    counter.isContinuous = false
    counter.wraps = false
    counter.value = 0
    let held = Finger(window, 80, 16, at: 8)
    check(counter.value == 4 && sink.count == 6, "not continuous: the step happens, the action waits")
    held.up(at: 8.1)
    check(sink.count == 7, "and goes out when the touch lifts")
}

func runProgressTests() {
    let bar = UIProgressView(progressViewStyle: .default)
    // Observed: 160 wide, 4 high for the default style, 2.5 for the bar style.
    check(bar.frame == CGRect(x: 0, y: 0, width: 160, height: 4) && bar.progressViewStyle == .default, "a progress view's frame: \(bar.frame)")
    check(UIProgressView(progressViewStyle: .bar).frame.height == 2.5, "the bar style is thinner")
    bar.frame = CGRect(x: 0, y: 0, width: 100, height: 50)
    check(bar.frame == CGRect(x: 0, y: 0, width: 100, height: 4), "the height is the bar's own")
    check(bar.progress == 0, "empty to start with")
    bar.progress = 2
    check(bar.progress == 1, "kept at most 1")
    bar.setProgress(-1, animated: true)
    check(bar.progress == 0, "and at least 0")
    bar.progress = .nan
    check(bar.progress == 1, "NaN is full")
    bar.progress = 0.4
    let work = Progress(totalUnitCount: 10)
    work.completedUnitCount = 3
    bar.observedProgress = work
    check(bar.progress == 0.4 && bar.observedProgress === work, "setting a progress object changes nothing at once")
    work.completedUnitCount = 7
    check(abs(bar.progress - 0.7) < 0.0001, "a change of its fraction is followed")
    bar.observedProgress = nil
    work.completedUnitCount = 9
    check(abs(bar.progress - 0.7) < 0.0001, "and stops being followed")
}

func runActivityIndicatorTests() {
    let large = UIActivityIndicatorView(style: .large)
    // Observed: 37 points for large, 20 for medium; hidden while stopped.
    check(large.frame == CGRect(x: 0, y: 0, width: 37, height: 37) && large.style == .large, "a large indicator")
    check(large.isHidden && !large.isAnimating && large.hidesWhenStopped && large.color != nil, "stopped and hidden")
    large.startAnimating()
    check(large.isAnimating && !large.isHidden, "spinning shows it")
    large.stopAnimating()
    check(!large.isAnimating && large.isHidden, "stopping hides it")
    large.hidesWhenStopped = false
    check(!large.isHidden, "a stopped indicator that does not hide is shown")
    large.hidesWhenStopped = true
    check(large.isHidden, "and hidden again")
    large.style = .medium
    check(large.frame.size == CGSize(width: 37, height: 37) && large.intrinsicContentSize == CGSize(width: 20, height: 20), "a new style keeps the frame")
    let framed = UIActivityIndicatorView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    check(framed.frame.size == CGSize(width: 100, height: 100) && framed.style == .medium && framed.isHidden, "made at a frame: medium, hidden")
    framed.color = .red
    check(framed.color == .red, "a color")
    framed.color = nil
    check(framed.color != nil, "nil brings back the default")
}
