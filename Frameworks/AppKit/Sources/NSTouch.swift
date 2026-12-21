#if os(macOS)
import Foundation

// Events here come from the factories and Core Graphics, none of which carries
// touches, so a touch exists only as made by a subclass or a test; its details
// are fixed when it is made.

@objc @implementation
extension NSTouch {
    @nonobjc final var touchIdentity: any NSObjectProtocol & NSCopying = NSUUID()
    @nonobjc final var touchPhase: NSTouch.Phase = .began
    @nonobjc final var position = NSPoint.zero
    @nonobjc final var resting = false
    @nonobjc final var touchDevice: Any?
    @nonobjc final var size = NSSize.zero
    @nonobjc final var kind: NSTouch.TouchType = .indirect
    /// Where a direct touch is, and was at the event before, in window coordinates.
    @nonobjc final var windowLocation = NSPoint.zero
    @nonobjc final var previousWindowLocation = NSPoint.zero
    @nonobjc final weak var window: NSWindow?

    @objc var identity: any NSObjectProtocol & NSCopying { touchIdentity }
    @objc var phase: NSTouch.Phase { touchPhase }
    @objc var normalizedPosition: NSPoint { position }
    @objc(resting) var isResting: Bool { @objc(isResting) get { resting } }
    @objc var device: Any? { touchDevice }
    @objc var deviceSize: NSSize { size }

    /// A touch with the same details; touches do not change once made.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}

@objc(NSTouchBar) @implementation
extension NSTouch {
    @objc var type: NSTouch.TouchType { kind }

    /// An indirect touch has no place in a view, and reads as the origin.
    @objc(locationInView:) func location(in view: NSView?) -> NSPoint {
        guard kind == .direct else { return .zero }
        return view.map { $0.convert(windowLocation, from: nil) } ?? windowLocation
    }

    @objc(previousLocationInView:) func previousLocation(in view: NSView?) -> NSPoint {
        guard kind == .direct else { return .zero }
        return view.map { $0.convert(previousWindowLocation, from: nil) } ?? previousWindowLocation
    }
}
#endif
