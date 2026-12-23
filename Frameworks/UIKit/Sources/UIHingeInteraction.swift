import Foundation

@available(iOS 27.1, macCatalyst 27.1, tvOS 27.1, visionOS 27.1, *)
@objc @implementation
extension UIHinge {
    @nonobjc final let hingeStatus: UIHinge.Status
    @nonobjc final let hingeAngle: CGFloat

    /// A hinge of the values.
    @objc(initWithCompatStatus:angle:) init(compatStatus status: UIHinge.Status, angle: CGFloat) {
        hingeStatus = status
        hingeAngle = angle
        super.init()
    }

    /// How far open the device is.
    @objc var status: UIHinge.Status { hingeStatus }
    /// The angle between the halves.
    @objc var angle: CGFloat { hingeAngle }

    /// A hinge does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Hinges are equal when their status and angle are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIHinge else { return false }
        return other.hingeStatus == hingeStatus && other.hingeAngle == hingeAngle
    }

    /// The same for equal hinges.
    @objc public override var hash: Int { hingeStatus.rawValue }
}

@available(iOS 27.1, macCatalyst 27.1, tvOS 27.1, visionOS 27.1, *)
@objc @implementation
extension UIHingeInteraction.Update {
    @nonobjc final let updateHinge: UIHinge?

    /// An update of the hinge.
    @objc(initWithCompatHinge:) init(compatHinge hinge: UIHinge?) {
        updateHinge = hinge?.copy() as? UIHinge
        super.init()
    }

    /// The hinge now.
    @objc var hinge: UIHinge? { updateHinge }

    /// An update does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@available(iOS 27.1, macCatalyst 27.1, tvOS 27.1, visionOS 27.1, *)
@objc @implementation
extension UIHingeInteraction {
    @nonobjc final weak var interactionView: UIView?
    @nonobjc final var interactionEnabled = true
    @nonobjc final let handler: (UIHingeInteraction, UIHingeInteraction.Update) -> Void

    /// An interaction that calls the handler with each change.
    @objc(initWithUpdateHandler:) init(updateHandler: @escaping (UIHingeInteraction, UIHingeInteraction.Update) -> Void) {
        handler = updateHandler
        super.init()
    }

    /// Whether the handler is called.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { interactionEnabled }
        set { interactionEnabled = newValue }
    }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// Nothing to undo when the view changes.
    @objc(willMoveToView:) func willMove(to view: UIView?) {}

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
    }

    /// Calls the handler with the hinge.
    @objc(_compatHingeDidChange:) func _compatHingeDidChange(_ hinge: UIHinge?) {
        guard interactionEnabled, interactionView != nil else { return }
        handler(self, UIHingeInteraction.Update(compatHinge: hinge))
    }
}
