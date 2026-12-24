import Foundation

// Haptic feedback. There is no haptic engine behind this UIKit, so the
// generators play nothing, as on a device that has none; a generator made
// for a view is still added to it as an interaction.

@objc @implementation
extension UIFeedbackGenerator {
    /// Makes a generator tied to no view.
    override init() {
        super.init()
    }

    /// Nothing to get ready.
    @objc func prepare() {}

    @nonobjc final let feedbackRecord = FeedbackRecord()

    /// The view the generator was added to, held weakly; read and set through
    /// view (UnretainedReferences.m).
    /// QUIRK: setting it only records the view; the view's interactions are
    /// left alone. Observed on Mac Catalyst 27.0 by calling the private
    /// setView: on the system's UIKit and reading the view's interactions;
    /// pinned by testSetters (runPropertyAttributeTests).
    @objc(_compatFeedbackView) private var compatFeedbackView: UIView? {
        get { feedbackRecord.view }
        set { feedbackRecord.view = newValue }
    }

    /// Nothing happens before a move; called by willMoveToView:
    /// (UnretainedReferences.m).
    @objc(_compatWillMoveToView:) private func compatWillMove(to view: UIView?) {}

    /// Remembers the view; called by didMoveToView: (UnretainedReferences.m).
    @objc(_compatDidMoveToView:) private func compatDidMove(to view: UIView?) {
        feedbackRecord.view = view
    }
}

@objc @implementation
extension UIImpactFeedbackGenerator {
    /// Makes a generator of a style; with no haptic engine, the style
    /// changes nothing.
    @objc(initWithStyle:) init(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        super.init()
    }

    /// Plays nothing: there is no haptic engine.
    @objc func impactOccurred() {}
    /// Plays nothing.
    @objc(impactOccurredAtLocation:) func impactOccurred(at location: CGPoint) {}
    /// Plays nothing.
    @objc(impactOccurredWithIntensity:) func impactOccurred(intensity: CGFloat) {}
    /// Plays nothing.
    @objc(impactOccurredWithIntensity:atLocation:) func impactOccurred(intensity: CGFloat, at location: CGPoint) {}
}

@objc @implementation
extension UINotificationFeedbackGenerator {
    /// Plays nothing: there is no haptic engine.
    @objc(notificationOccurred:) func notificationOccurred(_ notificationType: UINotificationFeedbackGenerator.FeedbackType) {}
    /// Plays nothing.
    @objc(notificationOccurred:atLocation:) func notificationOccurred(_ notificationType: UINotificationFeedbackGenerator.FeedbackType,
                                                                       at location: CGPoint) {}
}

@objc @implementation
extension UISelectionFeedbackGenerator {
    /// Plays nothing: there is no haptic engine.
    @objc func selectionChanged() {}
    /// Plays nothing.
    @objc(selectionChangedAtLocation:) func selectionChanged(at location: CGPoint) {}
}

@objc @implementation
extension UICanvasFeedbackGenerator {
    /// Plays nothing: there is no haptic engine.
    @objc(alignmentOccurredAtLocation:) func alignmentOccurred(at location: CGPoint) {}
    /// Plays nothing.
    @objc(pathCompletedAtLocation:) func pathCompleted(at location: CGPoint) {}
}

/// A generator's view, held weakly.
final class FeedbackRecord {
    weak var view: UIView?
}
