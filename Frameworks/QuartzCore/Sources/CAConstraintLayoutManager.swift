import CoreGraphics
import Foundation
import ObjectiveC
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
    class func constraint(attribute attr: CAConstraintAttribute, relativeTo srcId: String, attribute srcAttr: CAConstraintAttribute, scale m: CGFloat, offset c: CGFloat) -> Self {
        let selector = sel_registerName("initWithAttribute:relativeTo:attribute:scale:offset:")
        typealias Initialize = @convention(c) (UnsafeRawPointer, Selector, Int32, NSString, Int32, Double, Double) -> UnsafeRawPointer
        let initialize = unsafeBitCast(class_getMethodImplementation(self, selector)!, to: Initialize.self)
        let raw = allocateForFactory(self)
        return Unmanaged<Self>.fromOpaque(initialize(raw, selector, attr.rawValue, srcId as NSString, srcAttr.rawValue,
                                                      Double(m), Double(c))).takeRetainedValue()
    }

    /// Makes a constraint with an offset and a scale of one.
    @objc(constraintWithAttribute:relativeTo:attribute:offset:)
    class func constraint(attribute attr: CAConstraintAttribute, relativeTo srcId: String, attribute srcAttr: CAConstraintAttribute, offset c: CGFloat) -> Self {
        constraint(attribute: attr, relativeTo: srcId, attribute: srcAttr, scale: 1, offset: c)
    }

    /// Makes a constraint with a scale of one and no offset.
    @objc(constraintWithAttribute:relativeTo:attribute:)
    class func constraint(attribute attr: CAConstraintAttribute, relativeTo srcId: String, attribute srcAttr: CAConstraintAttribute) -> Self {
        constraint(attribute: attr, relativeTo: srcId, attribute: srcAttr, scale: 1, offset: 0)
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

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the constraint's five values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(rule.attribute.rawValue, forKey: "attribute")
        coder.encode(rule.sourceName, forKey: "sourceName")
        coder.encode(rule.sourceAttribute.rawValue, forKey: "sourceAttribute")
        coder.encode(Double(rule.scale), forKey: "scale")
        coder.encode(Double(rule.offset), forKey: "offset")
    }

    /// Makes the constraint from an archive; nil without a source name.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "sourceName") as String? else { return nil }
        rule = ConstraintState(attribute: ConstraintAttribute(rawValue: coder.decodeInteger(forKey: "attribute")) ?? .minX, sourceName: name,
                               sourceAttribute: ConstraintAttribute(rawValue: coder.decodeInteger(forKey: "sourceAttribute")) ?? .minX,
                               scale: CGFloat(coder.decodeDouble(forKey: "scale")), offset: CGFloat(coder.decodeDouble(forKey: "offset")))
        super.init()
    }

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
    @objc public required override init() { super.init() }

    @objc class func layoutManager() -> Self { Self() }

    /// Applies each sublayer's constraints, in order.
    @objc(layoutSublayersOfLayer:) func layoutSublayers(of layer: CALayer) {
        for sublayer in layer.sublayers ?? [] {
            for constraint in sublayer.constraints ?? [] { sublayer.frame = constraint.apply(to: sublayer) }
        }
    }
}
