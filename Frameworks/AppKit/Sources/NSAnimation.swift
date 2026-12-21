#if os(macOS)
import Foundation
import AppKitPrivate

/// An animation that waits for another to reach a progress mark, to start or stop.
private final class AnimationLink {
    weak var animation: NSAnimation?
    let mark: Float
    let starts: Bool
    init(_ animation: NSAnimation, mark: Float, starts: Bool) {
        self.animation = animation
        self.mark = mark
        self.starts = starts
    }
}

/// What a running nonblocking animation needs between steps.
private final class AnimationClock: NSObject {
    weak var owner: NSAnimation?
    @objc func step(_ timer: Timer) {
        guard let owner else { timer.invalidate(); return }
        owner.advance()
    }
}

private func curve(_ value: NSAnimation.Curve) -> AnimationTiming.Curve {
    AnimationTiming.Curve(rawValue: Int(value.rawValue)) ?? .easeInOut
}

@objc @implementation
extension NSAnimation {
    private var runDuration: TimeInterval = 1
    private var runCurve = NSAnimation.Curve.easeInOut
    private var runBlocking = NSAnimation.BlockingMode.blocking
    private var runRate: Float = 0
    private var runProgress: Float = 0
    private var running = false
    private var marks: [Float] = []
    private var timer: Timer?
    private var clock: AnimationClock?
    /// When the current run would have started had it begun at progress 0, in seconds since the reference date.
    private var startStamp: TimeInterval = 0
    /// Animations that start or stop when this one reaches their marks.
    @nonobjc private var dependents: [AnimationLink] = []
    /// The animations this one starts and stops with.
    private weak var startsWith: NSAnimation?
    private weak var stopsWith: NSAnimation?

    /// Makes an animation of one second along the ease in-out curve.
    @objc override convenience init() { self.init(duration: 1, animationCurve: .easeInOut) }

    /// Makes an animation of the duration along the curve.
    @objc(initWithDuration:animationCurve:) init(duration: TimeInterval, animationCurve: NSAnimation.Curve) {
        super.init()
        runDuration = max(0, duration)
        runCurve = animationCurve
    }

    /// Reads the duration, curve, blocking mode, frame rate and marks from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if coder.containsValue(forKey: "NSAnimationDuration") { runDuration = coder.decodeDouble(forKey: "NSAnimationDuration") }
        runCurve = NSAnimation.Curve(rawValue: UInt(coder.decodeInteger(forKey: "NSAnimationCurve"))) ?? .easeInOut
        runBlocking = NSAnimation.BlockingMode(rawValue: UInt(coder.decodeInteger(forKey: "NSAnimationBlockingMode"))) ?? .blocking
        runRate = coder.decodeFloat(forKey: "NSAnimationFrameRate")
        runProgress = Float(AnimationTiming.clamped(Double(coder.decodeFloat(forKey: "NSAnimationProgress"))))
        marks = ((coder.decodeObject(forKey: "NSAnimationProgressMarks") as? [NSNumber]) ?? []).map(\.floatValue).sorted()
    }

    /// Writes the settings and progress to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(runDuration, forKey: "NSAnimationDuration")
        coder.encode(Int(runCurve.rawValue), forKey: "NSAnimationCurve")
        coder.encode(Int(runBlocking.rawValue), forKey: "NSAnimationBlockingMode")
        coder.encode(runRate, forKey: "NSAnimationFrameRate")
        coder.encode(runProgress, forKey: "NSAnimationProgress")
        coder.encode(marks.map { NSNumber(value: $0) } as NSArray, forKey: "NSAnimationProgressMarks")
    }

    /// A stopped animation with the same settings, progress, marks and delegate.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = NSAnimation(duration: runDuration, animationCurve: runCurve)
        copy.runBlocking = runBlocking
        copy.runRate = runRate
        copy.runProgress = runProgress
        copy.marks = marks
        copy.delegate = delegate
        return copy
    }

    @objc weak var delegate: (any NSAnimationDelegate)?

    @objc(animating) var isAnimating: Bool { @objc(isAnimating) get { running } }

    @objc var duration: TimeInterval {
        get { runDuration }
        set { runDuration = max(0, newValue) }
    }

    @objc var animationCurve: NSAnimation.Curve {
        get { runCurve }
        set { runCurve = newValue }
    }

    @objc var animationBlockingMode: NSAnimation.BlockingMode {
        get { runBlocking }
        set { runBlocking = newValue }
    }

    /// QUIRK: a negative frame rate reads back as zero; observed on macOS 27.0.1, pinned by AnimationTests.
    @objc var frameRate: Float {
        get { runRate }
        set { runRate = max(0, newValue) }
    }

    /// QUIRK: progress outside 0 to 1 is clamped; observed on macOS 27.0.1, pinned by AnimationTests.
    @objc var currentProgress: Float {
        get { runProgress }
        set {
            let old = runProgress
            runProgress = Float(AnimationTiming.clamped(Double(newValue)))
            let passed = AnimationTiming.marksPassed(marks.map(Double.init), from: Double(old), to: Double(runProgress))
            for mark in passed { reach(Float(mark)) }
        }
    }

    @objc var currentValue: Float {
        if let delegate, delegate.responds(to: #selector(NSAnimationDelegate.animation(_:valueForProgress:))) {
            return delegate.animation!(self, valueForProgress: runProgress)
        }
        return Float(AnimationTiming.value(curve: curve(runCurve), progress: Double(runProgress)))
    }

    @objc var progressMarks: [NSNumber] {
        get { marks.map { NSNumber(value: $0) } }
        set { marks = newValue.map(\.floatValue).sorted() }
    }

    /// QUIRK: marks are kept in order, and the same mark may be added twice; observed on macOS 27.0.1, pinned by AnimationTests.
    @objc(addProgressMark:) func addProgressMark(_ progressMark: Float) {
        marks = AnimationTiming.inserting(Double(progressMark), into: marks.map(Double.init)).map(Float.init)
    }

    /// Removes every mark at the value.
    @objc(removeProgressMark:) func removeProgressMark(_ progressMark: Float) { marks.removeAll { $0 == progressMark } }

    @objc var runLoopModesForAnimating: [RunLoop.Mode]? { nil }

    /// Starts this animation when the other one reaches the mark, which the other one gains.
    @objc(startWhenAnimation:reachesProgress:) func start(when animation: NSAnimation, reachesProgress startProgress: Float) {
        clearStart()
        animation.addProgressMark(startProgress)
        animation.dependents.append(AnimationLink(self, mark: startProgress, starts: true))
        startsWith = animation
    }

    /// Stops this animation when the other one reaches the mark, which the other one gains.
    @objc(stopWhenAnimation:reachesProgress:) func stop(when animation: NSAnimation, reachesProgress stopProgress: Float) {
        clearStop()
        animation.addProgressMark(stopProgress)
        animation.dependents.append(AnimationLink(self, mark: stopProgress, starts: false))
        stopsWith = animation
    }

    @objc(clearStartAnimation) func clearStart() {
        guard let other = startsWith else { return }
        for link in other.dependents where link.animation === self && link.starts { other.removeOneMark(link.mark) }
        other.dependents.removeAll { $0.animation === self && $0.starts }
        startsWith = nil
    }

    @objc(clearStopAnimation) func clearStop() {
        guard let other = stopsWith else { return }
        for link in other.dependents where link.animation === self && !link.starts { other.removeOneMark(link.mark) }
        other.dependents.removeAll { $0.animation === self && !$0.starts }
        stopsWith = nil
    }

    /// Runs from the current progress, or from the start if the last run reached the end.
    @objc(startAnimation) func start() {
        guard !running else { return }
        if let delegate, delegate.responds(to: #selector(NSAnimationDelegate.animationShouldStart(_:))),
           !delegate.animationShouldStart!(self) { return }
        if runProgress >= 1 { runProgress = 0 }
        running = true
        startStamp = Date.timeIntervalSinceReferenceDate - Double(runProgress) * runDuration
        let interval = AnimationTiming.frameInterval(frameRate: Double(runRate))
        if runBlocking == .blocking {
            while running {
                advance()
                if running { Thread.sleep(forTimeInterval: interval) }
            }
            return
        }
        let clock = AnimationClock()
        clock.owner = self
        self.clock = clock
        let timer = Timer(timeInterval: interval, target: clock, selector: #selector(AnimationClock.step(_:)), userInfo: nil, repeats: true)
        self.timer = timer
        for mode in runLoopModesForAnimating ?? [.default, RunLoop.Mode("NSModalPanelRunLoopMode"), RunLoop.Mode("NSEventTrackingRunLoopMode")] { RunLoop.current.add(timer, forMode: mode) }
    }

    /// Stops where it is, and tells the delegate.
    @objc(stopAnimation) func stop() {
        guard running else { return }
        finish()
        if let delegate, delegate.responds(to: #selector(NSAnimationDelegate.animationDidStop(_:))) { delegate.animationDidStop!(self) }
    }

    /// One step: the progress the clock says, and the end when it gets there.
    @nonobjc final func advance() {
        guard running else { return }
        let progress = AnimationTiming.progress(elapsed: Date.timeIntervalSinceReferenceDate - startStamp, duration: runDuration)
        currentProgress = Float(progress)
        guard running, runProgress >= 1 else { return }
        finish()
        if let delegate, delegate.responds(to: #selector(NSAnimationDelegate.animationDidEnd(_:))) { delegate.animationDidEnd!(self) }
    }

    @nonobjc private final func finish() {
        running = false
        timer?.invalidate()
        timer = nil
        clock = nil
    }

    @nonobjc private final func removeOneMark(_ mark: Float) {
        if let index = marks.firstIndex(of: mark) { marks.remove(at: index) }
    }

    /// A mark was passed: the delegate hears it, the notification goes out, and linked animations start or stop.
    @nonobjc private final func reach(_ mark: Float) {
        if let delegate, delegate.responds(to: #selector(NSAnimationDelegate.animation(_:didReachProgressMark:))) {
            delegate.animation!(self, didReachProgressMark: mark)
        }
        NotificationCenter.default.post(name: Notification.Name("NSAnimationProgressMarkNotification"), object: self,
                                        userInfo: ["NSAnimationProgressMark": NSNumber(value: mark)])
        for link in dependents where link.mark == mark {
            guard let animation = link.animation else { continue }
            if link.starts { animation.start() } else { animation.stop() }
        }
    }
}

/// A view animation's target and its frames at the start and end of the run.
private struct ViewAnimationPart {
    let target: AnyObject
    let start: NSRect
    let end: NSRect
    let effect: String?
}

private let targetKey = NSViewAnimation.Key(rawValue: "NSViewAnimationTargetKey")
private let startFrameKey = NSViewAnimation.Key(rawValue: "NSViewAnimationStartFrameKey")
private let endFrameKey = NSViewAnimation.Key(rawValue: "NSViewAnimationEndFrameKey")
private let effectKey = NSViewAnimation.Key(rawValue: "NSViewAnimationEffectKey")
private let fadeInEffect = "NSViewAnimationFadeInEffect"
private let fadeOutEffect = "NSViewAnimationFadeOutEffect"

@objc @implementation
extension NSViewAnimation {
    private var descriptions: [[NSViewAnimation.Key: Any]] = []
    @nonobjc private var parts: [ViewAnimationPart] = []

    /// Makes an animation of the described targets, half a second long and nonblocking.
    /// QUIRK: the duration is 0.5 and the blocking mode nonblocking; observed on macOS 27.0.1, pinned by AnimationTests.
    @objc(initWithViewAnimations:) convenience init(viewAnimations: [[NSViewAnimation.Key: Any]]) {
        self.init(duration: 0.5, animationCurve: .easeInOut)
        animationBlockingMode = .nonblocking
        descriptions = viewAnimations
    }

    @objc var viewAnimations: [[NSViewAnimation.Key: Any]] {
        get { descriptions }
        set { descriptions = newValue }
    }

    /// Takes the targets' starting frames, shows what fades in, and runs.
    @objc(startAnimation) public override func start() {
        if !isAnimating { prepareParts() }
        super.start()
    }

    /// Moves every target to its frame for the new progress, fading as asked; at the end, targets that faded out or shrank to nothing are hidden.
    @objc public override var currentProgress: Float {
        get { super.currentProgress }
        set {
            super.currentProgress = newValue
            if parts.isEmpty { prepareParts() }
            apply(value: CGFloat(currentValue), finished: super.currentProgress >= 1)
        }
    }

    @nonobjc private final func prepareParts() {
        parts = descriptions.compactMap { description in
            guard let target = description[targetKey] as AnyObject? else { return nil }
            let current = (target as? NSView)?.frame ?? (target as? NSWindow)?.frame ?? .zero
            let start = (description[startFrameKey] as? NSValue)?.rectValue ?? current
            let end = (description[endFrameKey] as? NSValue)?.rectValue ?? current
            let effect = (description[effectKey] as? String) ?? (description[effectKey] as? NSViewAnimation.EffectName)?.rawValue
            if effect == fadeInEffect {
                if let view = target as? NSView { view.alphaValue = 0; view.isHidden = false }
                if let window = target as? NSWindow { window.alphaValue = 0; window.orderFront(nil) }
            }
            return ViewAnimationPart(target: target, start: start, end: end, effect: effect)
        }
    }

    @nonobjc private final func apply(value: CGFloat, finished: Bool) {
        for part in parts {
            let frame = NSRect(x: part.start.minX + (part.end.minX - part.start.minX) * value,
                               y: part.start.minY + (part.end.minY - part.start.minY) * value,
                               width: part.start.width + (part.end.width - part.start.width) * value,
                               height: part.start.height + (part.end.height - part.start.height) * value)
            let fadeIn = part.effect == fadeInEffect
            let fadeOut = part.effect == fadeOutEffect
            if let view = part.target as? NSView {
                if frame != view.frame { view.frame = frame }
                if fadeIn { view.alphaValue = value }
                if fadeOut { view.alphaValue = 1 - value }
                if finished {
                    if fadeOut { view.isHidden = true; view.alphaValue = 1 }
                    if !fadeIn && !fadeOut && part.end.isEmpty { view.isHidden = true }
                }
            } else if let window = part.target as? NSWindow {
                if frame != window.frame { window.setFrame(frame, display: true) }
                if fadeIn { window.alphaValue = value }
                if fadeOut { window.alphaValue = 1 - value }
                if finished && fadeOut { window.orderOut(nil); window.alphaValue = 1 }
            }
        }
        if finished { parts = [] }
    }
}
#endif
