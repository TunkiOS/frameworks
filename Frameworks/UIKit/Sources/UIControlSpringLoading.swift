import Foundation
import CoreGraphics
import UIKitPrivate

// Spring loading of buttons and segmented controls: a drag held over one works it as a tap would.
//
// QUIRK: turning it on adds one spring-loaded interaction, however often it is set, and turning it off takes the interaction
// away. A disabled control's interaction still lets a drag go on, and a segmented control's puts the segment's index in the
// context's target item. Observed on Mac Catalyst 27.0 through the interactions of both and their behavior, pinned by
// runControlSpringLoadingTests in Tests/ControlSpringLoadingTests.swift. What activation does could not be observed; here it
// does what a tap does, so nothing on a disabled control.

@objc(UISpringLoading) @implementation
extension UIButton {
    @objc(isSpringLoaded) final func springLoadedGetter() -> Bool { buttonRecord.springLoading != nil }
    /// Whether a drag held over the button presses it.
    @objc(springLoaded) var isSpringLoaded: Bool {
        get { buttonRecord.springLoading != nil }
        set {
            guard newValue != isSpringLoaded else { return }
            if let interaction = buttonRecord.springLoading { removeInteraction(interaction) }
            buttonRecord.springLoading = nil
            guard newValue else { return }
            let made = UISpringLoadedInteraction { interaction, _ in
                guard let button = interaction.view as? UIButton, button.isEnabled else { return }
                button.sendTracked(ControlEventMask.touchUpInside, event: nil)
            }
            buttonRecord.springLoading = made
            addInteraction(made)
        }
    }
}

@objc(UISpringLoading) @implementation
extension UISegmentedControl {
    @objc(isSpringLoaded) final func springLoadedGetter() -> Bool { segmentRecord.springLoading != nil }
    /// Whether a drag held over a segment selects it.
    @objc(springLoaded) var isSpringLoaded: Bool {
        get { segmentRecord.springLoading != nil }
        set {
            guard newValue != isSpringLoaded else { return }
            if let interaction = segmentRecord.springLoading { removeInteraction(interaction) }
            segmentRecord.springLoading = nil
            guard newValue else { return }
            let made = UISpringLoadedInteraction(interactionBehavior: SegmentSpringLoading(), interactionEffect: nil) { interaction, context in
                guard let control = interaction.view as? UISegmentedControl, let index = (context.targetItem as? NSNumber)?.intValue else { return }
                control.choose(index)
            }
            segmentRecord.springLoading = made
            addInteraction(made)
        }
    }
}

/// Lets a drag go on over one segment at a time.
final class SegmentSpringLoading: NSObject, UISpringLoadedInteractionBehavior {
    private var held: Int?

    func shouldAllow(_ interaction: UISpringLoadedInteraction, with context: any UISpringLoadedInteractionContext) -> Bool {
        guard let control = interaction.view as? UISegmentedControl, let index = control.segment(at: context.location(in: control)),
              held == nil || held == index else { return false }
        held = index
        context.targetItem = NSNumber(value: index)
        return true
    }

    func interactionDidFinish(_ interaction: UISpringLoadedInteraction) { held = nil }
}
