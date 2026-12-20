import CoreGraphics
import CoreImagePrivate
import Foundation

@objc @implementation
extension CIFilterShape {
    @nonobjc private var area: CGRect = .null

    /// Makes the empty shape.
    @objc override init() { super.init() }

    /// Makes the shape of a rectangle.
    @objc(initWithRect:) init(rect r: CGRect) {
        super.init()
        area = r
    }

    /// Makes the shape of a rectangle.
    @objc(shapeWithRect:) class func shape(rect r: CGRect) -> Self { self.init(rect: r) }

    @nonobjc private final func made(_ rect: CGRect) -> CIFilterShape { CIFilterShape(rect: rect) }

    /// The shape moved by a transform.
    @objc(transformBy:interior:) func transform(by m: CGAffineTransform, interior flag: Bool) -> CIFilterShape {
        made(ImageGeometry.transform(area, by: m))
    }

    /// The shape shrunk by `dx` on the left and right and `dy` on the top and bottom.
    @objc(insetByX:Y:) func inset(byX dx: Int32, y dy: Int32) -> CIFilterShape {
        ImageGeometry.isInfinite(area) ? made(area) : made(area.insetBy(dx: CGFloat(dx), dy: CGFloat(dy)))
    }

    /// The shape that holds this and another.
    @objc(unionWith:) func union(with s2: CIFilterShape) -> CIFilterShape { made(ImageGeometry.union(area, s2.extent)) }
    /// The shape that holds this and a rectangle.
    @objc(unionWithRect:) func union(withRect r: CGRect) -> CIFilterShape { made(ImageGeometry.union(area, r)) }
    /// The area both shapes cover.
    @objc(intersectWith:) func intersect(with s2: CIFilterShape) -> CIFilterShape { made(ImageGeometry.intersection(area, s2.extent)) }
    /// The area this shape and a rectangle cover.
    @objc(intersectWithRect:) func intersect(withRect r: CGRect) -> CIFilterShape { made(ImageGeometry.intersection(area, r)) }

    /// The rectangle that holds the shape.
    @objc var extent: CGRect { area }

    /// Shapes are immutable, so a copy is the shape itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}
