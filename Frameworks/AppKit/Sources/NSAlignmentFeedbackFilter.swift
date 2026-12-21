#if os(macOS)
import Foundation

/// How close, in points along an axis, the aligned position must be to where the drag would
/// otherwise have gone for the snap to be felt.
/// QUIRK: 5 points gives a token and 6 none (observed on macOS 27.0.1); pinned by ViewAdditionTests.
private let snapDistance: CGFloat = 5

/// A snap into alignment, kept until it is played.
private final class AlignmentToken: NSObject, NSAlignmentFeedbackToken {}

@objc @implementation
extension NSAlignmentFeedbackFilter {
    /// The time of the last event the filter was given.
    @nonobjc private final var lastEventTime: TimeInterval = 0

    /// Mouse down, up and drag, modifier changes and pressure: the events of a drag.
    /// QUIRK: the mask is 0x11046 (observed on macOS 27.0.1); pinned by ViewAdditionTests.
    @objc class var inputEventMask: NSEvent.EventTypeMask { NSEvent.EventTypeMask(rawValue: 0x11046) }

    @objc(updateWithEvent:) func update(with event: NSEvent) {
        lastEventTime = event.timestamp
    }

    @objc(updateWithPanRecognizer:) func update(withPanRecognizer panRecognizer: NSPanGestureRecognizer) {
        lastEventTime = ProcessInfo.processInfo.systemUptime
    }

    @objc(alignmentFeedbackTokenForMovementInView:previousPoint:alignedPoint:defaultPoint:)
    func alignmentFeedbackTokenForMovement(in view: NSView?, previousPoint: NSPoint, alignedPoint: NSPoint, defaultPoint: NSPoint) -> (any NSAlignmentFeedbackToken)? {
        guard abs(alignedPoint.x - defaultPoint.x) <= snapDistance, abs(alignedPoint.y - defaultPoint.y) <= snapDistance else { return nil }
        return AlignmentToken()
    }

    @objc(alignmentFeedbackTokenForHorizontalMovementInView:previousX:alignedX:defaultX:)
    func alignmentFeedbackTokenForHorizontalMovement(in view: NSView?, previousX: CGFloat, alignedX: CGFloat, defaultX: CGFloat) -> (any NSAlignmentFeedbackToken)? {
        abs(alignedX - defaultX) <= snapDistance ? AlignmentToken() : nil
    }

    @objc(alignmentFeedbackTokenForVerticalMovementInView:previousY:alignedY:defaultY:)
    func alignmentFeedbackTokenForVerticalMovement(in view: NSView?, previousY: CGFloat, alignedY: CGFloat, defaultY: CGFloat) -> (any NSAlignmentFeedbackToken)? {
        abs(alignedY - defaultY) <= snapDistance ? AlignmentToken() : nil
    }

    /// Plays the alignment pattern once, however many snaps there were.
    @objc(performFeedback:performanceTime:) func performFeedback(_ alignmentFeedbackTokens: [any NSAlignmentFeedbackToken], performanceTime: NSHapticFeedbackManager.PerformanceTime) {
        guard !alignmentFeedbackTokens.isEmpty else { return }
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: performanceTime)
    }
}
#endif
