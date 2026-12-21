#if os(macOS)
import Foundation
import AppKitPrivate

private func point(_ p: NSPoint) -> (x: Double, y: Double) { (Double(p.x), Double(p.y)) }

/// The button an event is about: 0 primary, 1 secondary, the event's number for the others.
private func button(of event: NSEvent) -> Int {
    switch event.type {
    case .leftMouseDown, .leftMouseUp, .leftMouseDragged: return 0
    case .rightMouseDown, .rightMouseUp, .rightMouseDragged: return 1
    default: return event.buttonNumber
    }
}

@objc @implementation
extension NSGestureRecognizer {
    private var recognizerState = NSGestureRecognizer.State.possible
    private var recognizerEnabled = true
    private weak var attachedView: NSView?
    private var delaysPrimary = false
    private var delaysSecondary = false
    private var delaysOther = false
    private var delaysKeys = false
    private var delaysMagnify = false
    private var delaysRotate = false
    private var touchTypes = NSTouch.TouchTypeMask.direct
    /// Where the last event happened, in the window's coordinates.
    private var lastLocation = NSPoint.zero
    private var pressure = NSPressureConfiguration(pressureBehavior: .primaryDefault)
    private var cancellable = false
    private var debugName: String?
    /// The modifier keys of the last event a built-in recognizer followed.
    private var flags = NSEvent.ModifierFlags()

    /// Makes a recognizer with no target or action.
    @objc override convenience init() { self.init(target: nil, action: nil) }

    /// Makes a recognizer that sends the action to the target.
    @objc(initWithTarget:action:) init(target: Any?, action: Selector?) {
        super.init()
        self.target = target as AnyObject?
        self.action = action
    }

    /// Reads the target, action, delegate and settings a nib gives.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        target = coder.decodeObject(forKey: "NSGestureRecognizer.target") as AnyObject?
        if let name = coder.decodeObject(forKey: "NSGestureRecognizer.action") as? String { action = NSSelectorFromString(name) }
        delegate = coder.decodeObject(forKey: "NSGestureRecognizer.delegate") as? NSGestureRecognizerDelegate
        if coder.containsValue(forKey: "NSGestureRecognizer.enabled") { recognizerEnabled = coder.decodeBool(forKey: "NSGestureRecognizer.enabled") }
        if coder.containsValue(forKey: "NSGestureRecognizer.allowedTouchTypes") {
            touchTypes = NSTouch.TouchTypeMask(rawValue: UInt(coder.decodeInteger(forKey: "NSGestureRecognizer.allowedTouchTypes")))
        }
    }

    /// Writes the target, action, delegate and settings under the keys a nib uses.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encodeConditionalObject(target, forKey: "NSGestureRecognizer.target")
        if let action { coder.encode(NSStringFromSelector(action), forKey: "NSGestureRecognizer.action") }
        coder.encodeConditionalObject(delegate, forKey: "NSGestureRecognizer.delegate")
        coder.encode(recognizerEnabled, forKey: "NSGestureRecognizer.enabled")
        coder.encode(Int(touchTypes.rawValue), forKey: "NSGestureRecognizer.allowedTouchTypes")
    }

    @objc weak var target: AnyObject?
    @objc var action: Selector?
    @objc weak var delegate: (any NSGestureRecognizerDelegate)?

    /// Setting the state sends the action for began, changed, ended and cancelled. A gesture the delegate does not let begin fails instead.
    @objc var state: NSGestureRecognizer.State {
        get { recognizerState }
        set {
            var next = newValue
            if recognizerState == .possible, next == .began || next == .ended,
               let delegate, delegate.responds(to: #selector(NSGestureRecognizerDelegate.gestureRecognizerShouldBegin(_:))),
               !delegate.gestureRecognizerShouldBegin!(self) {
                next = .failed
            }
            recognizerState = next
            switch next {
            case .began, .changed, .ended, .cancelled: sendAction()
            default: break
            }
        }
    }

    /// Turning a recognizer off cancels a gesture in progress and returns it to possible.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { recognizerEnabled }
        set {
            recognizerEnabled = newValue
            guard !newValue else { return }
            if recognizerState == .began || recognizerState == .changed { state = .cancelled }
            if recognizerState != .possible { reset() }
        }
    }

    @objc var view: NSView? { attachedView }

    @objc var delaysPrimaryMouseButtonEvents: Bool { get { delaysPrimary } set { delaysPrimary = newValue } }
    @objc var delaysSecondaryMouseButtonEvents: Bool { get { delaysSecondary } set { delaysSecondary = newValue } }
    @objc var delaysOtherMouseButtonEvents: Bool { get { delaysOther } set { delaysOther = newValue } }
    @objc var delaysKeyEvents: Bool { get { delaysKeys } set { delaysKeys = newValue } }
    @objc var delaysMagnificationEvents: Bool { get { delaysMagnify } set { delaysMagnify = newValue } }
    @objc var delaysRotationEvents: Bool { get { delaysRotate } set { delaysRotate = newValue } }

    @objc var pressureConfiguration: NSPressureConfiguration {
        get { pressure }
        set { pressure = newValue }
    }

    @objc(cancellableByScrollGesture) var isCancellableByScrollGesture: Bool {
        @objc(isCancellableByScrollGesture) get { cancellable }
        set { cancellable = newValue }
    }

    /// Not archived.
    @objc var name: String? {
        get { debugName }
        set { debugName = newValue.map { String($0) } }
    }

    /// QUIRK: only the built-in recognizers note the keys, as they take in an event; a direct
    /// subclass of NSGestureRecognizer keeps none (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @objc var modifierFlags: NSEvent.ModifierFlags { flags }

    /// Where the last event was, in the view's coordinates; nil asks for the window's.
    @objc(locationInView:) func location(in view: NSView?) -> NSPoint {
        guard let view else { return lastLocation }
        return view.convert(lastLocation, from: nil)
    }


    /// Joins or leaves a view.
    @nonobjc final func attach(to view: NSView?) { attachedView = view }

    /// Offers an event: the delegate may turn it away, then the recognizer's method for the event's kind runs, and a finished gesture goes back to possible.
    @nonobjc final func offer(_ event: NSEvent) {
        guard recognizerEnabled else { return }
        if recognizerState == .possible, let delegate,
           delegate.responds(to: #selector(NSGestureRecognizerDelegate.gestureRecognizer(_:shouldAttemptToRecognizeWith:))),
           !delegate.gestureRecognizer!(self, shouldAttemptToRecognizeWith: event) { return }
        switch event.type {
        case .leftMouseDown, .leftMouseUp, .leftMouseDragged, .rightMouseDown, .rightMouseUp, .rightMouseDragged,
             .otherMouseDown, .otherMouseUp, .otherMouseDragged, .magnify, .rotate, .pressure, .tabletPoint:
            lastLocation = event.locationInWindow
        default: break
        }
        switch event.type {
        case .leftMouseDown: mouseDown(with: event)
        case .rightMouseDown: rightMouseDown(with: event)
        case .otherMouseDown: otherMouseDown(with: event)
        case .leftMouseUp: mouseUp(with: event)
        case .rightMouseUp: rightMouseUp(with: event)
        case .otherMouseUp: otherMouseUp(with: event)
        case .leftMouseDragged: mouseDragged(with: event)
        case .rightMouseDragged: rightMouseDragged(with: event)
        case .otherMouseDragged: otherMouseDragged(with: event)
        case .keyDown: keyDown(with: event)
        case .keyUp: keyUp(with: event)
        case .flagsChanged: flagsChanged(with: event)
        case .tabletPoint: tabletPoint(with: event)
        case .magnify: magnify(with: event)
        case .rotate: rotate(with: event)
        case .pressure: pressureChange(with: event)
        default: break
        }
    }

    /// The built-in recognizers' following of the event, which the event methods of the base class run.
    @nonobjc final func trackBuiltIn(_ event: NSEvent) {
        switch self {
        case let click as NSClickGestureRecognizer: click.track(event)
        case let pan as NSPanGestureRecognizer: pan.track(event)
        case let press as NSPressGestureRecognizer: press.track(event)
        case let magnify as NSMagnificationGestureRecognizer: if event.type == .magnify { magnify.track(event) }
        case let rotate as NSRotationGestureRecognizer: if event.type == .rotate { rotate.track(event) }
        default: return
        }
        flags = event.modifierFlags
    }

    /// A gesture that ended, was cancelled or failed goes back to possible.
    @nonobjc final func settle() {
        switch recognizerState {
        case .ended, .cancelled, .failed: reset()
        default: break
        }
    }

    /// Whether the recognizer holds back the view's events of this kind until it fails.
    @nonobjc final func delays(_ event: NSEvent) -> Bool {
        switch event.type {
        case .leftMouseDown, .leftMouseUp, .leftMouseDragged: return delaysPrimary
        case .rightMouseDown, .rightMouseUp, .rightMouseDragged: return delaysSecondary
        case .otherMouseDown, .otherMouseUp, .otherMouseDragged: return delaysOther
        case .keyDown, .keyUp, .flagsChanged: return delaysKeys
        case .magnify: return delaysMagnify
        case .rotate: return delaysRotate
        default: return false
        }
    }

    @nonobjc private final func sendAction() {
        guard let action, let target, target.responds(to: action) else { return }
        _ = target.perform(action, with: self)
    }
}

@objc(NSTouchBar) @implementation
extension NSGestureRecognizer {
    @objc var allowedTouchTypes: NSTouch.TouchTypeMask {
        get { touchTypes }
        set { touchTypes = newValue }
    }
}

@objc(NSSubclassUse) @implementation
extension NSGestureRecognizer {
    /// Back to possible, without sending the action.
    @objc func reset() { recognizerState = .possible }

    /// QUIRK: any recognizer can prevent another, except that a click recognizer cannot prevent
    /// one that needs more clicks (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @objc(canPreventGestureRecognizer:) func canPrevent(_ preventedGestureRecognizer: NSGestureRecognizer) -> Bool {
        guard let mine = self as? NSClickGestureRecognizer, let theirs = preventedGestureRecognizer as? NSClickGestureRecognizer else { return true }
        return mine.numberOfClicksRequired >= theirs.numberOfClicksRequired
    }

    /// Any recognizer can be prevented, except a click recognizer by one that needs fewer clicks.
    @objc(canBePreventedByGestureRecognizer:) func canBePrevented(by preventingGestureRecognizer: NSGestureRecognizer) -> Bool {
        guard let mine = self as? NSClickGestureRecognizer, let theirs = preventingGestureRecognizer as? NSClickGestureRecognizer else { return true }
        return theirs.numberOfClicksRequired >= mine.numberOfClicksRequired
    }

    @objc(shouldRequireFailureOfGestureRecognizer:) func shouldRequireFailure(of otherGestureRecognizer: NSGestureRecognizer) -> Bool { false }

    @objc(shouldBeRequiredToFailByGestureRecognizer:) func shouldBeRequiredToFail(by otherGestureRecognizer: NSGestureRecognizer) -> Bool { false }

    @objc(mouseDown:) func mouseDown(with event: NSEvent) { trackBuiltIn(event) }
    @objc(rightMouseDown:) func rightMouseDown(with event: NSEvent) { trackBuiltIn(event) }
    @objc(otherMouseDown:) func otherMouseDown(with event: NSEvent) { trackBuiltIn(event) }
    @objc(mouseUp:) func mouseUp(with event: NSEvent) { trackBuiltIn(event) }
    @objc(rightMouseUp:) func rightMouseUp(with event: NSEvent) { trackBuiltIn(event) }
    @objc(otherMouseUp:) func otherMouseUp(with event: NSEvent) { trackBuiltIn(event) }
    @objc(mouseDragged:) func mouseDragged(with event: NSEvent) { trackBuiltIn(event) }
    @objc(rightMouseDragged:) func rightMouseDragged(with event: NSEvent) { trackBuiltIn(event) }
    @objc(otherMouseDragged:) func otherMouseDragged(with event: NSEvent) { trackBuiltIn(event) }

    /// A cancelled mouse gesture cancels one in progress, and fails one not yet begun.
    @objc(mouseCancelled:) func mouseCancelled(with event: NSEvent) {
        switch state {
        case .began, .changed: state = .cancelled
        case .possible: state = .failed
        default: break
        }
    }

    @objc(keyDown:) func keyDown(with event: NSEvent) {}
    @objc(keyUp:) func keyUp(with event: NSEvent) {}
    @objc(flagsChanged:) func flagsChanged(with event: NSEvent) {}
    @objc(tabletPoint:) func tabletPoint(with event: NSEvent) {}
    @objc(magnifyWithEvent:) func magnify(with event: NSEvent) { trackBuiltIn(event) }
    @objc(rotateWithEvent:) func rotate(with event: NSEvent) { trackBuiltIn(event) }
    @objc(pressureChangeWithEvent:) func pressureChange(with event: NSEvent) {}
    @objc(touchesBeganWithEvent:) func touchesBegan(with event: NSEvent) {}
    @objc(touchesMovedWithEvent:) func touchesMoved(with event: NSEvent) {}
    @objc(touchesEndedWithEvent:) func touchesEnded(with event: NSEvent) {}
    @objc(touchesCancelledWithEvent:) func touchesCancelled(with event: NSEvent) {}
}

@objc @implementation
extension NSClickGestureRecognizer {
    private var mask: UInt = 1
    private var touches = 1
    @nonobjc private let trackerBox = TrackerBox(GestureTracking.Click(clicksRequired: 1))
    @nonobjc private final var tracker: GestureTracking.Click {
        get { trackerBox.value }
        set { trackerBox.value = newValue }
    }

    @objc var buttonMask: UInt { get { mask } set { mask = newValue } }
    @objc var numberOfClicksRequired: Int {
        get { tracker.clicksRequired }
        set { tracker.clicksRequired = max(1, newValue) }
    }
    @objc var numberOfTouchesRequired: Int { get { touches } set { touches = newValue } }

    @objc public override func reset() {
        tracker.reset()
        super.reset()
    }

    /// Follows a mouse event of the gesture.
    @nonobjc final func track(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown: down(event)
        case .leftMouseDragged, .rightMouseDragged, .otherMouseDragged: dragged(event)
        case .leftMouseUp, .rightMouseUp, .otherMouseUp: up(event)
        default: break
        }
    }

    @nonobjc private final func down(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        tracker.down(at: point(event.locationInWindow), clickCount: event.clickCount)
        if tracker.phase == .failed { state = .failed }
    }

    @nonobjc private final func dragged(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        tracker.dragged(to: point(event.locationInWindow))
        if tracker.phase == .failed { state = .failed }
    }

    @nonobjc private final func up(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        var inside = true
        if let view { inside = view.bounds.contains(view.convert(event.locationInWindow, from: nil)) }
        tracker.up(at: point(event.locationInWindow), clickCount: event.clickCount, inside: inside)
        switch tracker.phase {
        case .ended: state = .ended
        case .failed: state = .failed
        default: break
        }
    }
}

@objc @implementation
extension NSPanGestureRecognizer {
    private var mask: UInt = 1
    private var minimumTouches = 1
    private var maximumTouches = Int.max
    @nonobjc private let trackerBox = TrackerBox(GestureTracking.Pan())
    @nonobjc private final var tracker: GestureTracking.Pan {
        get { trackerBox.value }
        set { trackerBox.value = newValue }
    }

    /// A pan holds back the view's primary button events until it fails.
    /// QUIRK: delaysPrimaryMouseButtonEvents is on for a new pan recognizer; observed on macOS 27.0.1, pinned by GestureTests.
    @objc(initWithTarget:action:) override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        delaysPrimaryMouseButtonEvents = true
    }

    /// Reads a pan recognizer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        delaysPrimaryMouseButtonEvents = true
    }

    @objc var buttonMask: UInt { get { mask } set { mask = newValue } }
    /// The same number as the minimum.
    @objc var numberOfTouchesRequired: Int { get { minimumTouches } set { minimumTouches = newValue } }
    @objc var minimumNumberOfTouches: Int { get { minimumTouches } set { minimumTouches = newValue } }
    /// QUIRK: no limit, Int.max, until set (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @objc var maximumNumberOfTouches: Int { get { maximumTouches } set { maximumTouches = newValue } }

    @objc(translationInView:) func translation(in view: NSView?) -> NSPoint {
        let t = tracker.translation
        return vector(NSPoint(x: t.x, y: t.y), to: view)
    }

    @objc(setTranslation:inView:) func setTranslation(_ translation: NSPoint, in view: NSView?) {
        let current = NSPoint(x: tracker.current.x, y: tracker.current.y)
        guard let view else {
            tracker.setTranslation((Double(translation.x), Double(translation.y)))
            return
        }
        let inView = view.convert(current, from: nil)
        let origin = view.convert(NSPoint(x: inView.x - translation.x, y: inView.y - translation.y), to: nil)
        tracker.setTranslation((Double(current.x - origin.x), Double(current.y - origin.y)))
    }

    @objc(velocityInView:) func velocity(in view: NSView?) -> NSPoint {
        let v = tracker.velocity
        return vector(NSPoint(x: v.x, y: v.y), to: view)
    }

    @objc public override func reset() {
        tracker.reset()
        super.reset()
    }

    /// Follows a mouse event of the gesture.
    @nonobjc final func track(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown: down(event)
        case .leftMouseDragged, .rightMouseDragged, .otherMouseDragged: dragged(event)
        case .leftMouseUp, .rightMouseUp, .otherMouseUp: up(event)
        default: break
        }
    }

    /// A vector in window coordinates as the view measures it.
    @nonobjc private final func vector(_ value: NSPoint, to view: NSView?) -> NSPoint {
        guard let view else { return value }
        let a = view.convert(NSPoint.zero, from: nil)
        let b = view.convert(value, from: nil)
        return NSPoint(x: b.x - a.x, y: b.y - a.y)
    }

    @nonobjc private final func down(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        tracker.down(at: point(event.locationInWindow), time: event.timestamp)
    }

    @nonobjc private final func dragged(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        let before = tracker.phase
        tracker.dragged(to: point(event.locationInWindow), time: event.timestamp)
        switch tracker.phase {
        case .began where before == .possible: state = .began
        case .changed: state = .changed
        default: break
        }
    }

    @nonobjc private final func up(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        tracker.up(at: point(event.locationInWindow), time: event.timestamp)
        state = tracker.phase == .ended ? .ended : .failed
    }
}

/// The timer of a press recognizer, which does not keep the recognizer.
private final class PressTimer: NSObject {
    weak var recognizer: NSPressGestureRecognizer?
    @objc func fire(_ timer: Timer) { recognizer?.held() }
}

@objc @implementation
extension NSPressGestureRecognizer {
    private var mask: UInt = 1
    private var touches = 1
    @nonobjc private let trackerBox = TrackerBox(GestureTracking.Press(minimumDuration: 0.25, allowableMovement: 5))
    @nonobjc private final var tracker: GestureTracking.Press {
        get { trackerBox.value }
        set { trackerBox.value = newValue }
    }
    private var timer: Timer?
    private var pressTimer: PressTimer?

    @objc var buttonMask: UInt { get { mask } set { mask = newValue } }
    /// QUIRK: a quarter of a second at first; observed on macOS 27.0.1, pinned by GestureTests.
    @objc var numberOfTouchesRequired: Int { get { touches } set { touches = newValue } }
    @objc var minimumPressDuration: TimeInterval {
        get { tracker.minimumDuration }
        set { tracker.minimumDuration = max(0, newValue) }
    }
    /// QUIRK: five points at first; observed on macOS 27.0.1, pinned by GestureTests.
    @objc var allowableMovement: CGFloat {
        get { CGFloat(tracker.allowableMovement) }
        set { tracker.allowableMovement = Double(newValue) }
    }

    @objc public override func reset() {
        timer?.invalidate()
        timer = nil
        tracker.reset()
        super.reset()
    }

    /// Follows a mouse event of the gesture.
    @nonobjc final func track(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown: down(event)
        case .leftMouseDragged, .rightMouseDragged, .otherMouseDragged: dragged(event)
        case .leftMouseUp, .rightMouseUp, .otherMouseUp: up(event)
        default: break
        }
    }

    @nonobjc private final func down(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        tracker.down(at: point(event.locationInWindow), time: ProcessInfo.processInfo.systemUptime)
        let target = PressTimer()
        target.recognizer = self
        pressTimer = target
        let timer = Timer(timeInterval: tracker.minimumDuration, target: target, selector: #selector(PressTimer.fire(_:)), userInfo: nil, repeats: false)
        self.timer = timer
        RunLoop.current.add(timer, forMode: .common)
        RunLoop.current.add(timer, forMode: RunLoop.Mode("NSEventTrackingRunLoopMode"))
    }

    /// The minimum time has passed with the button down.
    @nonobjc final func held() {
        timer = nil
        tracker.held(until: ProcessInfo.processInfo.systemUptime + 0.001)
        if tracker.phase == .began { state = .began }
    }

    @nonobjc private final func dragged(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        tracker.dragged(to: point(event.locationInWindow))
        switch tracker.phase {
        case .changed: state = .changed
        case .failed: timer?.invalidate(); timer = nil; state = .failed
        default: break
        }
    }

    @nonobjc private final func up(_ event: NSEvent) {
        guard GestureTracking.accepts(button: button(of: event), mask: mask) else { return }
        timer?.invalidate()
        timer = nil
        tracker.up()
        state = tracker.phase == .ended ? .ended : .failed
    }
}

@objc @implementation
extension NSMagnificationGestureRecognizer {
    @nonobjc private let trackerBox = TrackerBox(GestureTracking.Accumulator())
    @nonobjc private final var tracker: GestureTracking.Accumulator {
        get { trackerBox.value }
        set { trackerBox.value = newValue }
    }

    @objc var magnification: CGFloat {
        get { CGFloat(tracker.total) }
        set { tracker.total = Double(newValue) }
    }

    @objc public override func reset() {
        tracker.reset()
        super.reset()
    }

    /// Adds the event's magnification; the event's phase says when the gesture ends.
    @nonobjc final func track(_ event: NSEvent) {
        tracker.add(Double(event.magnification), ending: event.phase.contains(.ended), cancelling: event.phase.contains(.cancelled))
        state = NSGestureRecognizer.State(rawValue: tracker.phase.rawValue) ?? .possible
    }
}

@objc @implementation
extension NSRotationGestureRecognizer {
    @nonobjc private let trackerBox = TrackerBox(GestureTracking.Accumulator())
    @nonobjc private final var tracker: GestureTracking.Accumulator {
        get { trackerBox.value }
        set { trackerBox.value = newValue }
    }

    /// In radians.
    @objc var rotation: CGFloat {
        get { CGFloat(tracker.total * .pi / 180) }
        set { tracker.total = Double(newValue) * 180 / .pi }
    }

    @objc var rotationInDegrees: CGFloat {
        get { CGFloat(tracker.total) }
        set { tracker.total = Double(newValue) }
    }


    @objc public override func reset() {
        tracker.reset()
        super.reset()
    }

    /// Adds the event's rotation, in degrees; the event's phase says when the gesture ends.
    @nonobjc final func track(_ event: NSEvent) {
        tracker.add(Double(event.rotation), ending: event.phase.contains(.ended), cancelling: event.phase.contains(.cancelled))
        state = NSGestureRecognizer.State(rawValue: tracker.phase.rawValue) ?? .possible
    }
}
/// Holds a recognizer's tracking state, whose size the class cannot store directly.
final class TrackerBox<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
}
#endif
