import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension __UIShape {
    @nonobjc final var geometry = ShapeGeometry(kind: .rect(cornerRadius: 0, curve: 0, corners: ShapeGeometry.allCorners))
    /// The provider or path the shape was made from, when it was.
    @nonobjc final var provider: (any __UIShapeProvider)?
    @nonobjc final var fixedPath: UIBezierPath?

    /// QUIRK: a shape made with nothing is a rectangle filling the bounds,
    /// equal to the rectangle's shape; observed on Mac Catalyst 27.0, pinned
    /// by runNewValueTests.
    @objc override init() { super.init() }

    /// A rectangle filling the bounds; the same object every time.
    @objc(rectShape) class var rect: __UIShape { ShapeSingletons.rect }
    /// A capsule filling the bounds; the same object every time.
    @objc(capsuleShape) class var capsule: __UIShape { ShapeSingletons.capsule }
    /// The largest circle in the bounds; the same object every time.
    @objc(circleShape) class var circle: __UIShape { ShapeSingletons.circle }

    /// A rounded rectangle filling the bounds.
    @objc(rectShapeWithCornerRadius:) class func rectShape(withCornerRadius cornerRadius: CGFloat) -> Self {
        rectShape(withCornerRadius: cornerRadius, cornerCurve: .automatic, maskedCorners: .allCorners)
    }

    /// A rounded rectangle filling the bounds, with corners of the curve.
    @objc(rectShapeWithCornerRadius:cornerCurve:) class func rectShape(withCornerRadius cornerRadius: CGFloat, cornerCurve: UICornerCurve) -> Self {
        rectShape(withCornerRadius: cornerRadius, cornerCurve: cornerCurve, maskedCorners: .allCorners)
    }

    /// A rectangle filling the bounds that rounds the corners given.
    @objc(rectShapeWithCornerRadius:cornerCurve:maskedCorners:)
    class func rectShape(withCornerRadius cornerRadius: CGFloat, cornerCurve: UICornerCurve, maskedCorners: UIRectCorner) -> Self {
        make(ShapeGeometry(kind: .rect(cornerRadius: Double(cornerRadius), curve: cornerCurve.rawValue, corners: maskedCorners.rawValue)))
    }

    /// The rectangle, whatever the bounds.
    @objc(fixedRectShapeWithRect:) class func fixedRectShape(with rect: CGRect) -> Self {
        fixedRectShape(with: rect, cornerRadius: 0, cornerCurve: .automatic, maskedCorners: .allCorners)
    }

    /// The rounded rectangle, whatever the bounds.
    @objc(fixedRectShapeWithRect:cornerRadius:) class func fixedRectShape(with rect: CGRect, cornerRadius: CGFloat) -> Self {
        fixedRectShape(with: rect, cornerRadius: cornerRadius, cornerCurve: .automatic, maskedCorners: .allCorners)
    }

    /// The rectangle rounding the corners given, whatever the bounds.
    @objc(fixedRectShapeWithRect:cornerRadius:cornerCurve:maskedCorners:)
    class func fixedRectShape(with rect: CGRect, cornerRadius: CGFloat, cornerCurve: UICornerCurve, maskedCorners: UIRectCorner) -> Self {
        make(ShapeGeometry(kind: .fixedRect(LayoutRect(shapeRect: rect), cornerRadius: Double(cornerRadius), curve: cornerCurve.rawValue, corners: maskedCorners.rawValue)))
    }

    /// An empty shape for the factories to fill in.
    @objc(initWithCompatTag:) init(_compatTag tag: Int) {
        super.init()
    }

    /// The path, whatever the bounds; a copy of it is kept.
    @objc(shapeWithBezierPath:) class func _compatShape(bezierPath path: UIBezierPath) -> Self {
        let shape = make(ShapeGeometry(kind: .path(bounds: LayoutRect(shapeRect: path.bounds))))
        shape.fixedPath = path.copy() as? UIBezierPath
        return shape
    }

    /// The shape the provider gives.
    @objc(shapeWithProvider:) class func _compatShape(provider: any __UIShapeProvider) -> Self {
        let shape = retyped(__UIShape(_compatTag: 0), as: self)
        shape.provider = provider
        return shape
    }

    /// The shape with its edges moved in by the insets.
    @objc(shapeByApplyingInsets:) func applying(_ insets: UIEdgeInsets) -> __UIShape {
        let shape = Self.make(geometry.inset(by: ShapeInsets(shapeInsets: insets)))
        shape.provider = provider
        shape.fixedPath = fixedPath
        return shape
    }

    /// The shape with every edge moved in by the amount.
    @objc(shapeByApplyingInset:) func applyingInset(_ inset: CGFloat) -> __UIShape {
        applying(UIEdgeInsets(top: inset, left: inset, bottom: inset, right: inset))
    }

    /// What the shape comes to for the context's content.
    @objc(resolvedShapeInContext:) func resolvedShape(in context: __UIShapeResolutionContext) -> __UIResolvedShape {
        if let provider {
            return geometry.insets.reduce(provider.resolvedShape(in: context)) { $0.applying(UIEdgeInsets(shapeInsets: $1)) }
        }
        let bounds = LayoutRect(shapeRect: context.contentShape.boundingRect)
        let resolved = __UIResolvedShape.make(shape: self, geometry: geometry.resolve(in: bounds))
        if let fixedPath { resolved.resolvedRecord.path = fixedPath.copy() as? UIBezierPath }
        return resolved
    }

    /// A shape cannot change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Shapes are equal when made the same way.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIShape else { return false }
        if other === self { return true }
        return other.geometry == geometry && other.provider === provider && other.fixedPath == fixedPath
    }

    /// The same for equal shapes.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine("\(geometry)")
        return hasher.finalize()
    }

    /// How the shape was made, a shape inset twice as one inset shape inside the other.
    ///
    /// QUIRK: the text of a shape with insets lacks its closing parenthesis;
    /// observed on Mac Catalyst 27.0, pinned by runNewValueTests.
    @objc(_compatDescription) private func compatDescription() -> String {
        let own = provider.map { "UIShape.provider(\($0))" } ?? fixedPath.map { "UIShape.path(\($0))" } ?? "UIShape." + geometry.kind.text
        return geometry.insets.reduce(own) { shape, insets in
            "UIShape.inset(UIEdgeInsets(top: \(insets.top), left: \(insets.left), bottom: \(insets.bottom), right: \(insets.right)), \(shape)"
        }
    }
}

extension __UIShape {
    /// A shape of this class with the geometry.
    @nonobjc class func make(_ geometry: ShapeGeometry) -> Self {
        let shape = retyped(__UIShape(_compatTag: 0), as: self)
        shape.geometry = geometry
        return shape
    }
}

/// The shapes that are the same object every time.
@MainActor enum ShapeSingletons {
    static let rect = __UIShape.make(ShapeGeometry(kind: .rect(cornerRadius: 0, curve: 0, corners: ShapeGeometry.allCorners)))
    static let capsule = __UIShape.make(ShapeGeometry(kind: .capsule))
    static let circle = __UIShape.make(ShapeGeometry(kind: .circle))
}

@objc @implementation
extension __UIResolvedShape {
    @nonobjc final let resolvedRecord = ResolvedShapeRecord()

    /// The shape this was made from; a rectangle for one made with `init`.
    @objc var shape: __UIShape { resolvedRecord.shape ?? ShapeSingletons.rect }
    /// The rectangle that holds the path, with its edges moved by the insets; of less than no size when they pass one another.
    @objc var boundingRect: CGRect { CGRect(shapeRect: resolvedRecord.geometry.rect) }
    /// The outline: a rectangle rounding the shape's corners, or the path it was made with.
    ///
    /// QUIRK: insets move the bounding rectangle of a shape made with a path and leave its outline as it was; observed on
    /// Mac Catalyst 27.0, pinned by runShapeInsetTests.
    @objc var path: UIBezierPath {
        if let path = resolvedRecord.path { return path }
        let geometry = resolvedRecord.geometry
        let path = UIBezierPath._compatPath(roundedRect: CGRect(shapeRect: geometry.rect).standardized, byRoundingCorners: UIRectCorner(rawValue: geometry.corners),
                                            cornerRadii: CGSize(width: geometry.drawnCornerRadius, height: geometry.drawnCornerRadius))
        resolvedRecord.path = path
        return path
    }

    /// The same shape with its edges moved in by the insets.
    @objc(shapeByApplyingInsets:) func applying(_ insets: UIEdgeInsets) -> __UIResolvedShape {
        let moved = __UIResolvedShape.make(shape: shape, geometry: resolvedRecord.geometry.inset(by: ShapeInsets(shapeInsets: insets)))
        if resolvedRecord.shape?.fixedPath != nil { moved.resolvedRecord.path = path }
        return moved
    }

    /// The same shape with every edge moved in by the amount.
    @objc(shapeByApplyingInset:) func applyingInset(_ inset: CGFloat) -> __UIResolvedShape {
        applying(UIEdgeInsets(top: inset, left: inset, bottom: inset, right: inset))
    }

    /// The shape's place, and its corners where they are not plain.
    @objc(_compatDescription) private func compatDescription() -> String {
        if resolvedRecord.shape?.fixedPath != nil { return "UIShape.Resolved.path(\(path))" }
        let geometry = resolvedRecord.geometry, rect = geometry.rect
        var text = "UIShape.Resolved.rect(frame: (\(rect.x), \(rect.y), \(rect.width), \(rect.height))"
        if geometry.cornerRadius != 0 { text += ", cornerRadius: \(geometry.cornerRadius)" }
        text += resolvedRecord.shape?.geometry.kind.resolvedCornerText ?? ""
        return text + ")"
    }

    /// A resolved shape cannot change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

extension __UIResolvedShape {
    /// A resolved shape of the geometry, made through NSObject's initializer
    /// since the class's own is unavailable.
    @nonobjc static func make(shape: __UIShape, geometry: ResolvedShapeGeometry) -> __UIResolvedShape {
        let resolved = (__UIResolvedShape.self as NSObject.Type).init() as! __UIResolvedShape
        resolved.resolvedRecord.shape = shape
        resolved.resolvedRecord.geometry = geometry
        return resolved
    }
}

/// What a resolved shape holds.
final class ResolvedShapeRecord {
    var shape: __UIShape?
    var geometry = ResolvedShapeGeometry(rect: LayoutRect(x: 0, y: 0, width: 0, height: 0), cornerRadius: 0, corners: 0)
    var path: UIBezierPath?
}

@objc @implementation
extension __UIShapeResolutionContext {
    @nonobjc final var content: __UIResolvedShape?

    /// QUIRK: a context made with nothing has content of no size; observed on
    /// Mac Catalyst 27.0, pinned by runNewValueTests.
    @objc convenience override init() { self.init(compatContentBounds: .zero) }

    /// A context whose content is a rectangle of the bounds.
    @objc(initWithCompatContentBounds:) init(compatContentBounds bounds: CGRect) {
        super.init()
        content = __UIResolvedShape.make(shape: __UIShape.rect,
                                    geometry: ResolvedShapeGeometry(rect: LayoutRect(shapeRect: bounds), cornerRadius: 0, corners: ShapeGeometry.allCorners))
    }

    /// The shape of the content.
    @objc var contentShape: __UIResolvedShape { content! }
}

extension LayoutRect {
    init(shapeRect rect: CGRect) {
        self.init(x: Double(rect.origin.x), y: Double(rect.origin.y), width: Double(rect.size.width), height: Double(rect.size.height))
    }
}

extension CGRect {
    init(shapeRect rect: LayoutRect) {
        self.init(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
    }
}

extension ShapeInsets {
    init(shapeInsets insets: UIEdgeInsets) {
        self.init(top: Double(insets.top), left: Double(insets.left), bottom: Double(insets.bottom), right: Double(insets.right))
    }
}

extension UIEdgeInsets {
    init(shapeInsets insets: ShapeInsets) {
        self.init(top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right)
    }
}
