import Foundation

@objc @implementation
extension UIPencilInteraction {
    @nonobjc final weak var interactionView: UIView?
    @nonobjc final var interactionEnabled = true

    /// An interaction with no delegate.
    @objc override init() {
        super.init()
    }

    /// An interaction with the delegate.
    @objc(initWithDelegate:) convenience init(delegate: any UIPencilInteractionDelegate) {
        self.init()
        self.delegate = delegate
    }

    /// QUIRK: with no pencil paired, a tap switches to the eraser, a squeeze
    /// shows the contextual palette, drawing is not pencil-only and hover
    /// previews are on; observed through the UIPencilInteraction class
    /// properties on Mac Catalyst 27.0, pinned by runInteractionTests.
    @objc class var preferredTapAction: UIPencilPreferredAction { .switchEraser }
    /// The squeeze default, as above.
    @objc class var preferredSqueezeAction: UIPencilPreferredAction { .showContextualPalette }
    /// Drawing is not pencil-only.
    @objc class var prefersPencilOnlyDrawing: Bool { false }
    /// Hover previews are on.
    @objc class var prefersHoverToolPreview: Bool { true }

    /// The object told about taps and squeezes.
    @objc weak var delegate: (any UIPencilInteractionDelegate)?

    /// Whether the interaction hears the pencil.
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

    /// Tells the delegate of a tap, by the newer method if it has it.
    @objc(_compatTapAtTimestamp:hoverPose:) func _compatTap(atTimestamp timestamp: TimeInterval, hoverPose: UIPencilHoverPose?) {
        guard interactionEnabled, let delegate else { return }
        if delegate.responds(to: #selector(UIPencilInteractionDelegate.pencilInteraction(_:didReceiveTap:))) {
            delegate.pencilInteraction?(self, didReceiveTap: UIPencilInteraction.Tap(compatTimestamp: timestamp, hoverPose: hoverPose))
        } else {
            delegate.pencilInteractionDidTap?(self)
        }
    }

    /// Tells the delegate of a squeeze.
    @objc(_compatSqueezeWithPhase:timestamp:hoverPose:) func _compatSqueeze(with phase: UIPencilInteraction.Phase, timestamp: TimeInterval, hoverPose: UIPencilHoverPose?) {
        guard interactionEnabled else { return }
        delegate?.pencilInteraction?(self, didReceiveSqueeze: UIPencilInteraction.Squeeze(compatPhase: phase, timestamp: timestamp, hoverPose: hoverPose))
    }
}

@objc @implementation
extension UIPencilHoverPose {
    @nonobjc final let values: (location: CGPoint, zOffset: CGFloat, azimuth: CGFloat, altitude: CGFloat, roll: CGFloat)

    /// A pose of the values.
    @objc(initWithCompatLocation:zOffset:azimuthAngle:altitudeAngle:rollAngle:)
    init(compatLocation location: CGPoint, zOffset: CGFloat, azimuthAngle: CGFloat, altitudeAngle: CGFloat, rollAngle: CGFloat) {
        values = (location, zOffset, azimuthAngle, altitudeAngle, rollAngle)
        super.init()
    }

    /// The tip's position.
    @objc var location: CGPoint { values.location }
    /// The height above the screen.
    @objc var zOffset: CGFloat { values.zOffset }
    /// The direction the pencil points.
    @objc var azimuthAngle: CGFloat { values.azimuth }
    /// That direction as a unit vector.
    @objc var azimuthUnitVector: CGVector { CGVector(dx: cos(values.azimuth), dy: sin(values.azimuth)) }
    /// The angle from the screen.
    @objc var altitudeAngle: CGFloat { values.altitude }
    /// The turn about the pencil's axis.
    @objc var rollAngle: CGFloat { values.roll }
}

@objc @implementation
extension UIPencilInteraction.Tap {
    @nonobjc final let time: TimeInterval
    @nonobjc final let pose: UIPencilHoverPose?

    /// A tap of the values.
    @objc(initWithCompatTimestamp:hoverPose:) init(compatTimestamp timestamp: TimeInterval, hoverPose: UIPencilHoverPose?) {
        time = timestamp
        pose = hoverPose
        super.init()
    }

    /// When the tap happened.
    @objc var timestamp: TimeInterval { time }
    /// Where the pencil hovered.
    @objc var hoverPose: UIPencilHoverPose? { pose }
}

@objc @implementation
extension UIPencilInteraction.Squeeze {
    @nonobjc final let squeezePhase: UIPencilInteraction.Phase
    @nonobjc final let time: TimeInterval
    @nonobjc final let pose: UIPencilHoverPose?

    /// A squeeze of the values.
    @objc(initWithCompatPhase:timestamp:hoverPose:) init(compatPhase phase: UIPencilInteraction.Phase, timestamp: TimeInterval, hoverPose: UIPencilHoverPose?) {
        squeezePhase = phase
        time = timestamp
        pose = hoverPose
        super.init()
    }

    /// When the squeeze changed.
    @objc var timestamp: TimeInterval { time }
    /// Where the squeeze is.
    @objc var phase: UIPencilInteraction.Phase { squeezePhase }
    /// Where the pencil hovered.
    @objc var hoverPose: UIPencilHoverPose? { pose }
}
