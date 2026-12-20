import CoreGraphics
import Foundation

/// An edge, a middle or a size of a rectangle that a constraint ties to a value. The raw values are the ones the framework's constants have.
public enum ConstraintAttribute: Int {
    /// The left edge.
    case minX = 0
    /// The middle across.
    case midX = 1
    /// The right edge.
    case maxX = 2
    /// The width.
    case width = 3
    /// The bottom edge.
    case minY = 4
    /// The middle up.
    case midY = 5
    /// The top edge.
    case maxY = 6
    /// The height.
    case height = 7

    /// The value this attribute has in a rectangle.
    public func value(in rect: CGRect) -> CGFloat {
        switch self {
        case .minX: return rect.minX
        case .midX: return rect.midX
        case .maxX: return rect.maxX
        case .width: return rect.width
        case .minY: return rect.minY
        case .midY: return rect.midY
        case .maxY: return rect.maxY
        case .height: return rect.height
        }
    }

    /// The rectangle with this attribute made `value`: an edge or middle moves the rectangle, a size resizes it from its origin.
    public func setting(_ value: CGFloat, in rect: CGRect) -> CGRect {
        var r = rect
        switch self {
        case .minX: r.origin.x = value
        case .midX: r.origin.x = value - r.width / 2
        case .maxX: r.origin.x = value - r.width
        case .width: r.size.width = value
        case .minY: r.origin.y = value
        case .midY: r.origin.y = value - r.height / 2
        case .maxY: r.origin.y = value - r.height
        case .height: r.size.height = value
        }
        return r
    }
}

/// A constraint's values: its attribute is `scale` times the source's attribute plus `offset`.
public final class ConstraintState {
    /// The attribute of the constrained layer.
    public var attribute: ConstraintAttribute
    /// The name of the layer the constraint reads, or "superlayer".
    public var sourceName: String
    /// The attribute read from the source.
    public var sourceAttribute: ConstraintAttribute
    /// The factor applied to the source's value.
    public var scale: CGFloat
    /// The amount added after scaling.
    public var offset: CGFloat

    /// Makes the state.
    public init(attribute: ConstraintAttribute, sourceName: String, sourceAttribute: ConstraintAttribute, scale: CGFloat, offset: CGFloat) {
        self.attribute = attribute; self.sourceName = sourceName; self.sourceAttribute = sourceAttribute
        self.scale = scale; self.offset = offset
    }

    /// The frame with this constraint applied, given the frame it reads from.
    public func apply(to frame: CGRect, source: CGRect) -> CGRect {
        attribute.setting(scale * sourceAttribute.value(in: source) + offset, in: frame)
    }
}
