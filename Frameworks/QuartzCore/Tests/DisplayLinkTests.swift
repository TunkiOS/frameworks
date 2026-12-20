import Foundation
import ObjectiveC
import QuartzCore

/// What a display link calls.
private final class Counter: NSObject {
    var calls = 0
    var times: [CFTimeInterval] = []
    var targets: [CFTimeInterval] = []
    @objc func step(_ link: CADisplayLink) {
        calls += 1
        times.append(link.timestamp)
        targets.append(link.targetTimestamp)
    }
}

private func spin(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

/// A link calls its target each frame while added and not paused, at the display's rate or a slower one.
func runDisplayLinkTests() {
    // The class under test is this framework's, not the system's.
    check(String(cString: class_getImageName(CADisplayLink.self) ?? UnsafePointer(bitPattern: 1)!).contains("framework-tests"),
          "the link class is the one built here")

    let target = Counter()
    let link = CADisplayLink(target: target, selector: #selector(Counter.step(_:)))
    check(!link.isPaused && link.preferredFramesPerSecond == 0 && link.frameInterval == 1, "link defaults")
    check(abs(link.duration - 1.0 / 60) < 1e-9, "the display runs at 60 a second")
    spin(0.1)
    check(target.calls == 0, "nothing is called before the link is added")

    link.add(to: .main, forMode: .common)
    spin(0.5)
    check(target.calls >= 20 && target.calls <= 36, "about 30 calls in half a second, got \(target.calls)")
    check(zip(target.times, target.times.dropFirst()).allSatisfy { $0 < $1 }, "timestamps move forward")
    check(zip(target.times, target.targets).allSatisfy { abs($1 - $0 - 1.0 / 60) < 1e-9 }, "the target is a frame on")

    link.isPaused = true
    spin(0.05)
    let held = target.calls
    spin(0.2)
    check(target.calls == held, "a paused link makes no calls")
    link.isPaused = false
    spin(0.2)
    check(target.calls > held, "and makes them again when resumed")

    link.preferredFramesPerSecond = 10
    check(abs(link.duration - 0.1) < 1e-9 && link.frameInterval == 6, "a slower rate sets the duration and the frame interval")
    let before = target.calls
    spin(0.55)
    check(target.calls - before >= 3 && target.calls - before <= 7, "about 5 calls at 10 a second, got \(target.calls - before)")

    link.preferredFramesPerSecond = 240
    check(abs(link.duration - 1.0 / 60) < 1e-9, "the display's rate is the most")

    link.preferredFrameRateRange = CAFrameRateRange(minimum: 20, maximum: 40, preferred: 30)
    check(link.preferredFramesPerSecond == 30, "the preferred rate of a range sets the rate")
    link.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 20, preferred: 0)
    check(link.preferredFramesPerSecond == 20, "else its maximum")
    link.frameInterval = 3
    check(link.preferredFramesPerSecond == 20, "an interval of 3 is 20 a second")

    link.invalidate()
    let ended = target.calls
    spin(0.2)
    check(target.calls == ended, "an invalidated link makes no calls")
}
