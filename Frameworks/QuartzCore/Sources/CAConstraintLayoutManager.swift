import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAConstraint {
    @nonobjc private let rule: ConstraintState

    /// Makes a constraint with a scale and an offset.
    @objc(initWithAttribute:relativeTo:attribute:scale:offset:)
    init(attribute attr: CAConstraintAttribute, relativeTo srcId: String, attribute srcAttr: CAConstraintAttribute, scale m: CGFloat, offset c: CGFloat) {
        rule = ConstraintState(attribute: ConstraintAttribute(rawValue: Int(attr.rawValue)) ?? .minX, sourceName: srcId,
                               sourceAttribute: ConstraintAttribute(rawValue: Int(srcAttr.rawValue)) ?? .minX, scale: m, offset: c)
        super.init()
    }

    /// Makes a constraint with a scale and an offset.
    @objc(constraintWithAttribute:relativeTo:attribute:scale:offset:)
    class func constraint(attribute attr: CAConstraintAttribute, relativeTo srcId: String, attribute srcAttr: CAConstraintAttribute, scale m: CGFloat, offset c: CGFloat) -> CAConstraint {
        CAConstraint(attribute: attr, relativeTo: srcId, attribute: srcAttr, scale: m, offset: c)
    }

    /// Makes a constraint with an offset and a scale of one.
    @objc(constraintWithAttribute:relativeTo:attribute:offset:)
    class func constraint(attribute attr: CAConstraintAttribute, relativeTo srcId: String, attribute srcAttr: CAConstraintAttribute, offset c: CGFloat) -> CAConstraint {
        CAConstraint(attribute: attr, relativeTo: srcId, attribute: srcAttr, scale: 1, offset: c)
    }

    /// Makes a constraint with a scale of one and no offset.
    @objc(constraintWithAttribute:relativeTo:attribute:)
    class func constraint(attribute attr: CAConstraintAttribute, relativeTo srcId: String, attribute srcAttr: CAConstraintAttribute) -> CAConstraint {
        CAConstraint(attribute: attr, relativeTo: srcId, attribute: srcAttr, scale: 1, offset: 0)
    }

    /// The attribute of the constrained layer.
    @objc var attribute: CAConstraintAttribute { CAConstraintAttribute(rawValue: Int32(rule.attribute.rawValue)) ?? .minX }
    /// The name of the layer read.
    @objc var sourceName: String { rule.sourceName }
    /// The attribute read from that layer.
    @objc var sourceAttribute: CAConstraintAttribute { CAConstraintAttribute(rawValue: Int32(rule.sourceAttribute.rawValue)) ?? .minX }
    /// The factor applied to the value read.
    @objc var scale: CGFloat { rule.scale }
    /// The amount added after scaling.
    @objc var offset: CGFloat { rule.offset }

    /// The frame with the constraint applied, given the layer's superlayer.
    @nonobjc final func apply(to layer: CALayer) -> CGRect {
        let frame = layer.frame
        guard let parent = layer.superlayer else { return frame }
        let source: CGRect
        if rule.sourceName == "superlayer" {
            source = parent.bounds
        } else if let sibling = parent.sublayers?.first(where: { $0.name == rule.sourceName }) {
            source = sibling.frame
        } else {
            return frame
        }
        return rule.apply(to: frame, source: source)
    }
}

@objc @implementation
extension CAConstraintLayoutManager {
    /// Makes a layout manager.
    @objc class func layoutManager() -> CAConstraintLayoutManager { CAConstraintLayoutManager() }

    /// Applies each sublayer's constraints, in order.
    @objc(layoutSublayersOfLayer:) func layoutSublayers(of layer: CALayer) {
        for sublayer in layer.sublayers ?? [] {
            for constraint in sublayer.constraints ?? [] { sublayer.frame = constraint.apply(to: sublayer) }
        }
    }
}
