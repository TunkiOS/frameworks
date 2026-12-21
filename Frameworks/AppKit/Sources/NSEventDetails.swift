#if os(macOS)
import Foundation

// Events made here come from the factories and from Core Graphics events; none
// of them is a tablet, touch or pressure event, so those details read as zero
// or empty. (The system raises when a touch or pressure detail is asked of an
// event of another kind; here the answer is empty instead.)

/// How many points of scrolling make a whole swipe.
private let swipeLength: CGFloat = 100

@objc(NSEventDetails) @implementation
extension NSEvent {
    @objc var eventRef: UnsafeRawPointer? { nil }
    @objc var absoluteX: Int { 0 }
    @objc var absoluteY: Int { 0 }
    @objc var absoluteZ: Int { 0 }
    @objc var buttonMask: NSEvent.ButtonMask { [] }
    @objc var tilt: NSPoint { .zero }
    @objc var tangentialPressure: Float { 0 }
    /// QUIRK: three zeros, as the system answers for an event that is not from a tablet (observed
    /// on macOS 27.0.1); pinned by EventDetailTests.
    @objc var vendorDefined: Any { [0, 0, 0] as NSArray }
    @objc var vendorID: UInt { 0 }
    @objc var tabletID: UInt { 0 }
    @objc var pointingDeviceID: UInt { 0 }
    @objc var systemTabletID: UInt { 0 }
    @objc var vendorPointingDeviceType: UInt { 0 }
    @objc var pointingDeviceSerialNumber: UInt { 0 }
    @objc var uniqueID: UInt64 { 0 }
    @objc var capabilityMask: UInt { 0 }
    @objc var pointingDeviceType: NSEvent.PointingDeviceType { .unknown }
    @objc(enteringProximity) var isEnteringProximity: Bool { @objc(isEnteringProximity) get { false } }

    @objc(touchesMatchingPhase:inView:) func touches(matching phase: NSTouch.Phase, in view: NSView?) -> Set<NSTouch> {
        allTouches().filter { !$0.phase.intersection(phase).isEmpty }
    }

    @objc(touchesForView:) func touches(for view: NSView) -> Set<NSTouch> {
        allTouches()
    }

    @objc(coalescedTouchesForTouch:) func coalescedTouches(for touch: NSTouch) -> [NSTouch] { [touch] }

    @objc var stage: Int { 0 }
    @objc var stageTransition: CGFloat { 0 }
    @objc var associatedEventsMask: NSEvent.EventTypeMask { [] }
    @objc var pressureBehavior: NSEvent.PressureBehavior { .unknown }

    /// QUIRK: yes, as the system answers (observed on macOS 27.0.1); pinned by EventDetailTests.
    @objc(touchSwipeNavigationEnabled) class var isTouchSwipeNavigationEnabled: Bool { @objc(isTouchSwipeNavigationEnabled) get { true } }

    /// Reads the scroll events that follow a scroll event that began a gesture, giving the handler
    /// the distance scrolled so far as a fraction of a swipe, kept between the two thresholds, until
    /// the gesture ends, is cancelled or the handler stops it.
    @objc(trackSwipeEventWithOptions:dampenAmountThresholdMin:max:usingHandler:)
    func trackSwipeEvent(options: NSEvent.SwipeTrackingOptions = [], dampenAmountThresholdMin minDampenThreshold: CGFloat, max maxDampenThreshold: CGFloat,
                         usingHandler trackingHandler: @escaping (CGFloat, NSEvent.Phase, Bool, UnsafeMutablePointer<ObjCBool>) -> Void) {
        guard type == .scrollWheel, phase.contains(.began) else { return }
        var total = scrollingDeltaX
        var stop: ObjCBool = false
        func amount() -> CGFloat {
            var value = total / swipeLength
            if options.contains(.clampGestureAmount) { value = Swift.max(-1, Swift.min(1, value)) }
            return Swift.max(minDampenThreshold, Swift.min(maxDampenThreshold, value))
        }
        trackingHandler(amount(), .began, false, &stop)
        while !stop.boolValue,
              let next = NSApplication.shared.nextEvent(matching: .scrollWheel, until: .distantFuture, inMode: RunLoop.Mode("NSEventTrackingRunLoopMode"), dequeue: true) {
            total += next.scrollingDeltaX
            if next.phase.contains(.ended) || next.phase.contains(.cancelled) {
                trackingHandler(amount(), next.phase.contains(.ended) ? .ended : .cancelled, true, &stop)
                return
            }
            trackingHandler(amount(), .changed, false, &stop)
        }
    }

    /// An entered, exited or cursor-update event with its numbers and data; nil for other kinds.
    @objc(enterExitEventWithType:location:modifierFlags:timestamp:windowNumber:context:eventNumber:trackingNumber:userData:)
    class func enterExitEvent(with type: NSEvent.EventType, location: NSPoint, modifierFlags flags: NSEvent.ModifierFlags, timestamp time: TimeInterval,
                              windowNumber wNum: Int, context unusedPassNil: NSGraphicsContext?, eventNumber eNum: Int, trackingNumber tNum: Int,
                              userData data: UnsafeMutableRawPointer?) -> NSEvent? {
        guard [.mouseEntered, .mouseExited, .cursorUpdate].contains(type) else { return nil }
        let event = StoredEvent()
        event.kind = type; event.point = location; event.flags = flags; event.time = time
        event.number = wNum; event.sequence = eNum; event.trackNumber = tNum; event.user = data
        return event
    }
}
#endif
