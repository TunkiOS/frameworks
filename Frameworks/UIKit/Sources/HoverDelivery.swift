import Foundation
import CoreGraphics
import UIKitPrivate

/// Follows the pointer, or a pen above the screen, over the views with hover recognizers.
@MainActor
enum HoverDelivery {
    private static var tracking = HoverTracking<ObjectIdentifier>()
    private static var known: [ObjectIdentifier: WeakRecognizer] = [:]

    /// Tells the hover recognizers of the views the pointer is over, from the one in front up, that it came, moved
    /// or left. A recognizer asks its delegate about the event as the pointer comes over its view.
    static func deliver(_ event: UIEvent, in window: UIWindow) {
        guard let pointer = event.values.touches.first else { return }
        var over: [UIHoverGestureRecognizer] = []
        var current = pointer.phase == .regionExited ? nil : window.hitTest(pointer.windowLocation, with: event)
        if pointer.type == .indirectPointer {
            PointerDelivery.deliver(pointer, modifiers: event.modifierFlags, over: current)
            ToolTips.deliver(pointer, at: event.timestamp, over: current, in: window)
        }
        while let view = current {
            for case let hover as UIHoverGestureRecognizer in view.record.gestures where hover.isEnabled
                && hover.record.touchTypes.contains(where: { $0.intValue == pointer.type.rawValue })
                && (tracking.active.contains(ObjectIdentifier(hover)) || GestureEngine.accepts(event, hover)) {
                over.append(hover)
            }
            current = view.superview
        }
        for hover in over { known[ObjectIdentifier(hover)] = WeakRecognizer(hover) }
        let change = tracking.update(over: over.map { ObjectIdentifier($0) })
        for id in change.left {
            (known.removeValue(forKey: id)?.value as? UIHoverGestureRecognizer)?._compatHoverEnded()
        }
        for id in change.stayed + change.entered {
            guard let hover = known[id]?.value as? UIHoverGestureRecognizer, let view = hover.view else { continue }
            hover.record.lastModifiers = event.modifierFlags
            hover.record.lastButtons = event.buttonMask
            hover.pen = pointer.type == .pencil ? pointer : nil
            hover.penHeight = event.values.hoverDistance
            hover._compatHover(atLocation: view.convert(pointer.windowLocation, from: nil))
        }
        GestureEngine.finish()
    }
}
