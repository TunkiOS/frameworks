import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CABackdropLayer {
    @nonobjc private let backdrop = BackdropLayerState()

    /// Makes a backdrop layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CABackdropLayer { backdrop.copyValues(from: other.backdrop) }
    }

    /// The scale of what is behind, for filtering.
    @objc var scale: CGFloat {
        get { backdrop.scale }
        set { backdrop.scale = newValue }
    }

    /// Whether filtering may be done in place.
    @objc var allowsInPlaceFiltering: Bool {
        get { backdrop.allowsInPlaceFiltering }
        set { backdrop.allowsInPlaceFiltering = newValue }
    }

    /// The group of backdrops that share what is behind them.
    @objc var groupName: String? {
        get { backdrop.groupName }
        set { backdrop.groupName = newValue }
    }

    /// Whether the window server takes part in filtering.
    @objc var windowServerAware: Bool {
        get { backdrop.windowServerAware }
        set { backdrop.windowServerAware = newValue }
    }

    /// What the layer's filters ask for.
    @nonobjc private final var effect: (radius: Double, saturation: Double) {
        BackdropEffect.of((filters ?? []).compactMap { ($0 as? CAFilter)?.filter })
    }

    /// The blur radius the enabled filters ask for, in points.
    @objc func _compatBlurRadius() -> CGFloat { CGFloat(effect.radius) }

    /// The saturation the enabled filters ask for.
    @objc func _compatSaturation() -> CGFloat { CGFloat(effect.saturation) }
}
