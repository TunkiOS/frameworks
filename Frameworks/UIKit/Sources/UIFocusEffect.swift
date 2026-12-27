import Foundation
import QuartzCore

@objc @implementation
extension UIFocusEffect {
    /// An empty effect for the factories to fill in.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// A plain effect.
    @objc override init() {
        super.init()
    }

    /// A new plain effect.
    @objc class func effect() -> Self {
        // The halo class keeps storage of its own, so it is made as itself.
        if self is UIFocusHaloEffect.Type { return retyped(UIFocusHaloEffect(_compatTag: 0), as: self) }
        return retyped(UIFocusEffect(_compatTag: 0), as: self)
    }

    /// QUIRK: a focus effect is its own copy, and copies of plain effects
    /// are equal only to themselves; observed through -copy and -isEqual:
    /// on Mac Catalyst 27.0, pinned by runInteractionTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension UIFocusHaloEffect {
    /// The outline and placement of the ring.
    @nonobjc final var outline = HaloOutline.automatic
    @nonobjc final weak var container: UIView?
    @nonobjc final weak var reference: UIView?
    @nonobjc final var haloPosition = UIFocusHaloEffectPosition.automatic

    /// A ring that follows the item's own outline.
    @objc override init() {
        super.init()
    }

    /// The same, for the factories to fill in.
    @objc(initWithCompatTag:) override init(_compatTag tag: Int) {
        super.init(_compatTag: tag)
    }

    /// A ring around the rectangle.
    @objc(effectWithRect:) class func effect(rect: CGRect) -> Self {
        let halo = retyped(UIFocusHaloEffect(_compatTag: 0), as: self)
        halo.outline = .rect(rect)
        return halo
    }

    /// A ring around the rounded rectangle.
    @objc(effectWithRoundedRect:cornerRadius:curve:) class func effect(roundedRect rect: CGRect, cornerRadius: CGFloat, curve: CALayerCornerCurve) -> Self {
        let halo = retyped(UIFocusHaloEffect(_compatTag: 0), as: self)
        halo.outline = .roundedRect(rect, cornerRadius, curve.rawValue)
        return halo
    }

    /// A ring along a copy of the path.
    @objc(effectWithPath:) class func effect(path bezierPath: UIBezierPath) -> Self {
        let halo = retyped(UIFocusHaloEffect(_compatTag: 0), as: self)
        halo.outline = .path(bezierPath.copy() as! UIBezierPath)
        return halo
    }

    /// The view the ring is drawn in.
    @objc weak var containerView: UIView? {
        get { container }
        set { container = newValue }
    }

    /// The view the ring is drawn above.
    @objc weak var referenceView: UIView? {
        get { reference }
        set { reference = newValue }
    }

    /// Where the ring sits.
    @objc var position: UIFocusHaloEffectPosition {
        get { haloPosition }
        set { haloPosition = newValue }
    }

    /// Halos are equal when their outline, views and placement are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIFocusHaloEffect else { return false }
        return other.outline == outline && other.container === container
            && other.reference === reference && other.haloPosition == haloPosition
    }

    /// The same for equal halos.
    @objc public override var hash: Int { haloPosition.rawValue }
}

/// The outline a halo follows.
enum HaloOutline: Equatable {
    /// The item's own.
    ///
    /// QUIRK: a halo made without an outline is not equal to one around an empty rectangle; observed on Mac Catalyst 27.0,
    /// pinned by runMadePointerTests.
    case automatic
    case rect(CGRect)
    case roundedRect(CGRect, CGFloat, String)
    case path(UIBezierPath)
}
