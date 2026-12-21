import Foundation
import QuartzCorePrivate

/// What a link holds while it is added to a run loop.
private final class LinkRun {
    var target: AnyObject?
    var selector: Selector?
    var timer: Timer?
    var runLoop: RunLoop?
    var mode: RunLoop.Mode?
    var clock = FrameClock()
    var paused = false
}

@objc @implementation
extension CADisplayLink {
    @nonobjc private let run = LinkRun()

    /// Makes a link that calls a selector of a target each frame.
    @objc(displayLinkWithTarget:selector:) class func displayLink(target: Any, selector sel: Selector) -> CADisplayLink {
        let link = CADisplayLink()
        link.run.target = target as AnyObject
        link.run.selector = sel
        return link
    }

    /// Sets what the link calls.
    @nonobjc final func configure(target: Any, selector sel: Selector) {
        run.target = target as AnyObject
        run.selector = sel
    }

    /// Starts the calls on a run loop.
    @objc(addToRunLoop:forMode:) func add(to runLoop: RunLoop, forMode mode: RunLoop.Mode) {
        guard run.timer == nil else { return }
        run.runLoop = runLoop
        run.mode = mode
        schedule()
    }

    /// Stops the calls.
    @objc(removeFromRunLoop:forMode:) func remove(from runLoop: RunLoop, forMode mode: RunLoop.Mode) {
        invalidate()
    }

    /// Stops the calls for good.
    @objc func invalidate() {
        run.timer?.invalidate()
        run.timer = nil
        run.target = nil
        run.runLoop = nil
        run.mode = nil
    }

    /// Makes the timer that calls for each frame, at the rate now asked for.
    @nonobjc private final func schedule() {
        guard let runLoop = run.runLoop, let mode = run.mode, run.target != nil else { return }
        run.timer?.invalidate()
        // The timer holds the link, as the run loop does on Darwin, until it is invalidated.
        let timer = Timer(timeInterval: run.clock.duration, repeats: true) { _ in self.fire() }
        runLoop.add(timer, forMode: mode)
        run.timer = timer
    }

    /// One frame: the times, then the target's call.
    @nonobjc private final func fire() {
        guard !run.paused, let target = run.target, let selector = run.selector else { return }
        run.clock.record(frameAt: CACurrentMediaTime())
        _ = target.perform(selector, with: self)
    }

    /// When the last frame was called for.
    @objc var timestamp: CFTimeInterval { run.clock.timestamp }
    /// The time between frames.
    @objc var duration: CFTimeInterval { run.clock.duration }
    /// When the next frame is due.
    @objc var targetTimestamp: CFTimeInterval { run.clock.targetTimestamp }

    /// Whether the calls are held back.
    @objc(paused) var isPaused: Bool {
        @objc(isPaused) get { run.paused }
        @objc(setPaused:) set { run.paused = newValue }
    }

    /// The display frames between calls.
    @objc var frameInterval: Int {
        get { run.clock.frameInterval }
        set { run.clock.frameInterval = newValue; schedule() }
    }

    /// The calls a second wanted.
    @objc var preferredFramesPerSecond: Int {
        get { run.clock.preferredFramesPerSecond }
        set {
            guard newValue != run.clock.preferredFramesPerSecond else { return }
            run.clock.preferredFramesPerSecond = max(newValue, 0)
            schedule()
        }
    }

    /// The range of rates wanted.
    @objc var preferredFrameRateRange: CAFrameRateRange {
        get {
            let rate = Float(run.clock.preferredFramesPerSecond)
            return CAFrameRateRange(minimum: 0, maximum: rate, __preferred: rate)
        }
        set {
            preferredFramesPerSecond = FrameClock.framesPerSecond(
                minimum: newValue.minimum, maximum: newValue.maximum, preferred: newValue.__preferred)
        }
    }
}

extension CADisplayLink {
    /// Makes a link that calls a selector of a target each frame.
    public convenience init(target: Any, selector sel: Selector) {
        self.init()
        configure(target: target, selector: sel)
    }
}
