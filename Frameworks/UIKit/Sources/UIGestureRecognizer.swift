import Foundation
import CoreGraphics

@objc @implementation
extension UIGestureRecognizer {
    @nonobjc final let record = RecognizerRecord()

    /// Makes a recognizer with no target.
    ///
    /// QUIRK: this, like reading a recognizer from an archive, calls the initializer below on the object's own class, so
    /// that a program's class may set itself up there alone; observed on Mac Catalyst 27.0 with subclasses that note
    /// their calls, pinned by runGestureArchivingTests.
    @objc convenience override init() { self.init(target: nil, action: nil) }

    /// Makes a recognizer that sends the action to the target as the gesture goes on.
    @objc(initWithTarget:action:) init(target: Any?, action: Selector?) {
        super.init()
        if let target, let action { addTarget(target, action: action) }
    }

    /// Makes a recognizer from an archive, under the keys the system writes
    /// (recorded by archiving recognizers on Mac Catalyst 27.0): a recognizer
    /// is enabled, cancels and delays as by default, and takes every kind of
    /// touch, unless the archive says otherwise.
    @objc(initWithCoder:) convenience init?(coder: NSCoder) {
        self.init(target: nil, action: nil)
        record.enabled = !coder.decodeBool(forKey: RecognizerArchiveKey.disabled)
        if coder.containsValue(forKey: RecognizerArchiveKey.cancels) { record.cancelsTouches = coder.decodeBool(forKey: RecognizerArchiveKey.cancels) }
        if coder.containsValue(forKey: RecognizerArchiveKey.delaysBegan) { record.delaysBegan = coder.decodeBool(forKey: RecognizerArchiveKey.delaysBegan) }
        if coder.containsValue(forKey: RecognizerArchiveKey.delaysEnded) { record.delaysEnded = coder.decodeBool(forKey: RecognizerArchiveKey.delaysEnded) }
        if coder.containsValue(forKey: RecognizerArchiveKey.touchTypes) {
            record.touchTypes = TouchTypeMask.types(coder.decodeInteger(forKey: RecognizerArchiveKey.touchTypes))
        }
        if let presses = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: RecognizerArchiveKey.pressTypes) as? [NSNumber] { record.pressTypes = presses }
        if coder.containsValue(forKey: RecognizerArchiveKey.exclusiveType) {
            record.exclusiveType = coder.decodeBool(forKey: RecognizerArchiveKey.exclusiveType)
        }
    }

    /// Adds a target and an action; the target is not retained. Adding the same pair twice does nothing.
    @objc(addTarget:action:) func addTarget(_ target: Any, action: Selector) {
        guard let object = target as? NSObject else { return }
        if record.targets.contains(where: { $0.object === object && $0.action == action }) { return }
        record.targets.append(RecognizerTarget(object: object, action: action))
    }

    /// Takes out the pair; a nil target matches any, and a nil action matches any of the target's.
    @objc(removeTarget:action:) func removeTarget(_ target: Any?, action: Selector?) {
        record.targets.removeAll { entry in
            let sameTarget = target == nil || entry.object === (target as? NSObject)
            return sameTarget && (action == nil || entry.action == action)
        }
    }

    /// The recognizer's state, view, targets and other values, as `RecognizerDescriptions.swift` writes them.
    @objc(_compatDescription) private func compatDescription() -> String { describedInFull }

    /// The state; setting it is how a subclass moves the state machine, and a step the machine does not
    /// have is ignored. Leaving possible asks the view's, then the delegate's, `gestureRecognizerShouldBegin:`
    /// and waits for every recognizer this one must wait for to fail.
    @objc var state: UIGestureRecognizer.State {
        get { record.state }
        set { transition(to: newValue) }
    }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UIGestureRecognizerDelegate)?

    /// Whether the recognizer takes part. Turning it off cancels a gesture that has begun and fails one that has not.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { record.enabled }
        set {
            guard newValue != record.enabled else { return }
            record.enabled = newValue
            if !newValue { interrupt() }
        }
    }

    /// The view the recognizer is attached to.
    @objc var view: UIView? { record.view }

    /// The name, free for the app to use.
    @objc var name: String? {
        get { record.name }
        set { record.name = newValue }
    }

    /// Whether a recognized gesture cancels the view's touches; true by default.
    @objc var cancelsTouchesInView: Bool {
        get { record.cancelsTouches }
        set { record.cancelsTouches = newValue }
    }

    /// Whether the view waits to see the start of a touch until this recognizer has failed; false by default.
    @objc var delaysTouchesBegan: Bool {
        get { record.delaysBegan }
        set { record.delaysBegan = newValue }
    }

    /// Whether the view waits to see the end of a touch while this recognizer may still recognize; true by default.
    @objc var delaysTouchesEnded: Bool {
        get { record.delaysEnded }
        set { record.delaysEnded = newValue }
    }

    /// The kinds of touch taken.
    @objc var allowedTouchTypes: [NSNumber] {
        get { record.touchTypes }
        set { record.touchTypes = newValue }
    }

    /// The kinds of press taken; none at first.
    @objc var allowedPressTypes: [NSNumber] {
        get { record.pressTypes }
        set { record.pressTypes = newValue }
    }

    /// Whether only touches of the first touch's kind are taken.
    ///
    /// QUIRK: at first a hover recognizer takes any mix of kinds, and every other recognizer one; observed on Mac
    /// Catalyst 27.0, pinned by runHoverDeliveryTests.
    @objc var requiresExclusiveTouchType: Bool {
        get { record.exclusiveType ?? !(self is UIHoverGestureRecognizer) }
        set { record.exclusiveType = newValue }
    }

    /// The modifier keys of the last event seen.
    @objc var modifierFlags: UIKeyModifierFlags { record.lastModifiers }

    /// The pointer buttons of the last event seen.
    @objc var buttonMask: UIEvent.ButtonMask { record.lastButtons }

    /// How many touches are being tracked.
    @objc var numberOfTouches: UInt { UInt(record.touches.count) }

    /// The middle of the tracked touches, in a view's coordinates, or the window's if nil. With none left, the middle they last had.
    @objc(locationInView:) func location(in view: UIView?) -> CGPoint {
        guard !record.touches.isEmpty else { return place(record.lastCentroid, in: view) }
        let points = record.touches.map { $0.location(in: view) }
        return CGPoint(x: points.map(\.x).reduce(0, +) / CGFloat(points.count),
                       y: points.map(\.y).reduce(0, +) / CGFloat(points.count))
    }

    /// One tracked touch's location; the origin for an index that is not a touch.
    @objc(locationOfTouch:inView:) func location(ofTouch touchIndex: UInt, in view: UIView?) -> CGPoint {
        guard Int(touchIndex) < record.touches.count else { return .zero }
        return record.touches[Int(touchIndex)].location(in: view)
    }

    /// Makes this recognizer wait for the other to fail.
    @objc(requireGestureRecognizerToFail:) func require(toFail other: UIGestureRecognizer) {
        guard other !== self, !record.requirements.contains(where: { $0.value === other }) else { return }
        record.requirements.append(WeakRecognizer(other))
        other.record.dependents.append(WeakRecognizer(self))
    }

    // MARK: For subclasses

    /// No requirement of its own.
    @objc(shouldRequireFailureOfGestureRecognizer:) func shouldRequireFailure(of otherGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    /// No requirement of its own.
    @objc(shouldBeRequiredToFailByGestureRecognizer:) func shouldBeRequiredToFail(by otherGestureRecognizer: UIGestureRecognizer) -> Bool { false }

    /// Every event is welcome unless a subclass says otherwise.
    @objc(shouldReceiveEvent:) func shouldReceive(_ event: UIEvent) -> Bool { true }

    /// Stops following the press.
    @objc(ignorePress:forEvent:) func ignore(_ button: UIPress, for event: UIPressesEvent) {
        record.ignoredPresses.insert(ObjectIdentifier(button))
        record.presses.removeAll { $0 === button }
    }

    /// A plain recognizer follows no presses; subclasses override these.
    @objc(pressesBegan:withEvent:) func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent) {}
    @objc(pressesChanged:withEvent:) func pressesChanged(_ presses: Set<UIPress>, with event: UIPressesEvent) {}
    @objc(pressesEnded:withEvent:) func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent) {}
    @objc(pressesCancelled:withEvent:) func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent) {}

    /// A plain recognizer has no use for better estimates; subclasses override this.
    @objc(touchesEstimatedPropertiesUpdated:) func touchesEstimatedPropertiesUpdated(_ touches: Set<UITouch>) {}

    /// Time means nothing to a plain recognizer.
    @objc(_compatTimeAdvancedTo:) func _compatTimeAdvanced(to time: TimeInterval) {}
}

/// The members the SDK declares in its `UIGestureRecognizerProtected` category, apart from the state, whose
/// setter is with its getter above.
@objc(UIGestureRecognizerProtected) @implementation
extension UIGestureRecognizer {
    /// Nothing to put back: a subclass clears what it keeps.
    @objc func reset() {}
    /// Any recognizer may be prevented by this one.
    @objc(canPreventGestureRecognizer:) func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { true }
    /// This recognizer may be prevented by any other.
    @objc(canBePreventedByGestureRecognizer:) func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { true }

    /// Stops following the touch: later messages for it do not reach this recognizer.
    @objc(ignoreTouch:forEvent:) func ignore(_ touch: UITouch, for event: UIEvent) {
        record.ignored.insert(ObjectIdentifier(touch))
        record.touches.removeAll { $0 === touch }
    }

    /// A plain recognizer follows nothing; subclasses override these.
    @objc(touchesBegan:withEvent:) func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {}
    @objc(touchesMoved:withEvent:) func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {}
    @objc(touchesEnded:withEvent:) func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {}
    @objc(touchesCancelled:withEvent:) func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {}
}

extension UIGestureRecognizer {
    /// Moves the state machine by one step, if the step exists.
    @nonobjc func transition(to new: UIGestureRecognizer.State) {
        switch (record.state, new) {
        case (.possible, .began), (.possible, .ended):
            guard record.enabled else { return }
            let viewAllows = record.view?.gestureRecognizerShouldBegin(self) ?? true
            if !viewAllows || !(delegate?.gestureRecognizerShouldBegin?(self) ?? true) {
                record.pending = nil
                commit(.failed)
                return
            }
            if GestureEngine.isBlocked(self) {
                record.pending = new
                return
            }
            commit(new)
        case (.possible, .failed):
            record.pending = nil
            commit(.failed)
        case (.began, .changed), (.began, .ended), (.began, .cancelled),
             (.changed, .changed), (.changed, .ended), (.changed, .cancelled):
            commit(new)
        default:
            break
        }
    }

    /// Takes the new state, sends the action if the state is one that reports, and lets the engine react.
    @nonobjc func commit(_ new: UIGestureRecognizer.State) {
        let old = record.state
        record.state = new
        switch new {
        case .began, .changed, .ended, .cancelled:
            for target in record.targets {
                guard let object = target.object else { continue }
                let takesSender = NSStringFromSelector(target.action).contains(":")
                if takesSender { _ = object.perform(target.action, with: self) } else { _ = object.perform(target.action) }
            }
        default:
            break
        }
        GestureEngine.stateChanged(self, from: old)
    }

    /// Turning off: cancel a gesture in progress, fail one that has not begun.
    @nonobjc func interrupt() {
        record.pending = nil
        switch record.state {
        case .began, .changed: commit(.cancelled)
        case .possible where record.inPlay: commit(.failed)
        default: break
        }
        GestureEngine.finish()
    }

    @nonobjc func place(_ point: CGPoint, in view: UIView?) -> CGPoint {
        guard let view, let window = record.view?.window else { return point }
        return window.convert(point, to: view)
    }

    /// Whether the state is one where a gesture has been recognized.
    @nonobjc var isRecognized: Bool { record.state == .began || record.state == .changed || record.state == .ended }
}

/// A recognizer held without keeping it alive.
final class WeakRecognizer {
    weak var value: UIGestureRecognizer?
    init(_ value: UIGestureRecognizer) { self.value = value }
}

/// A target and action of a recognizer; the target is not retained.
final class RecognizerTarget {
    weak var object: NSObject?
    let action: Selector
    init(object: NSObject, action: Selector) { self.object = object; self.action = action }
}

/// A recognizer's mutable values, in an object of their own.
final class RecognizerRecord {
    var state: UIGestureRecognizer.State = .possible
    /// The state the recognizer reached while it had to wait for others to fail.
    var pending: UIGestureRecognizer.State?
    var targets: [RecognizerTarget] = []
    weak var view: UIView?
    var enabled = true
    var name: String?
    var cancelsTouches = true
    var delaysBegan = false
    var delaysEnded = true
    /// The touches being tracked, in the order they began.
    var touches: [UITouch] = []
    /// The presses being tracked, in the order they began.
    var presses: [UIPress] = []
    /// Whether a scroll is driving the recognizer.
    var scrolling = false
    /// Whether nothing drives the recognizer.
    var isIdle: Bool { touches.isEmpty && presses.isEmpty && !scrolling }
    var ignored: Set<ObjectIdentifier> = []
    var requirements: [WeakRecognizer] = []
    /// The recognizers that wait for this one to fail.
    var dependents: [WeakRecognizer] = []
    /// How many recognizers had been made with this one, which its description gives.
    let number = RecognizerCount.next()
    /// Whether the recognizer is part of a gesture that is going on.
    var inPlay = false
    /// Whether the recognizer, with no touch down, is waiting for the next one (a second tap).
    var waiting = false
    var lastCentroid = CGPoint.zero
    var touchTypes: [NSNumber] = TouchTypeMask.all
    var pressTypes: [NSNumber] = []
    /// Whether touches of one kind only are taken, when it was set.
    var exclusiveType: Bool?
    var ignoredPresses: Set<ObjectIdentifier> = []
    var lastModifiers: UIKeyModifierFlags = []
    var lastButtons: UIEvent.ButtonMask = []
}

/// Counts the recognizers made, on whichever threads make them.
enum RecognizerCount {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var made = 0

    static func next() -> Int {
        lock.withLock {
            made += 1
            return made
        }
    }
}

/// The keys of a recognizer's archive.
enum RecognizerArchiveKey {
    static let disabled = "UIGestureRecognizer.disabled"
    static let cancels = "UIGestureRecognizer.cancelsTouchesInView"
    static let delaysBegan = "UIGestureRecognizer.delaysTouchesBegan"
    static let delaysEnded = "UIGestureRecognizer.delaysTouchesEnded"
    static let touchTypes = "UIGestureRecognizer.allowedTouchTypes"
    static let pressTypes = "UIGestureRecognizer.allowedPressTypes"
    static let exclusiveType = "UIGestureRecognizer.requiresExclusiveTouchType"
}

/// Touch types as an archive keeps them: one bit for each type's number.
enum TouchTypeMask {
    /// Every kind of touch: direct, indirect, pen and pointer.
    static let all: [NSNumber] = (0...3).map { NSNumber(value: $0) }

    static func types(_ mask: Int) -> [NSNumber] {
        (0..<Int.bitWidth - 1).filter { mask & (1 << $0) != 0 }.map { NSNumber(value: $0) }
    }
}
