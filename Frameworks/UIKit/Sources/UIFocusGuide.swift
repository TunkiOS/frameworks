import Foundation

@objc @implementation
extension UIFocusGuide {
    @nonobjc final var guideEnabled = true
    @nonobjc final var preferred: [any UIFocusEnvironment] = []

    /// Whether the guide takes part in focus.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { guideEnabled }
        set { guideEnabled = newValue }
    }

    /// Where focus goes from the guide; nil empties it.
    @objc var preferredFocusEnvironments: [any UIFocusEnvironment]! {
        get { preferred }
        set { preferred = newValue ?? [] }
    }

    /// The first preferred environment when it is a view; setting it makes
    /// it the only one.
    @objc weak var preferredFocusedView: UIView? {
        get { preferred.first as? UIView }
        set { preferred = newValue.map { [$0] } ?? [] }
    }
}
