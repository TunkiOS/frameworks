import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIRegion {
    @nonobjc final var regionRecord = RegionRecord()

    /// The region of every point, made once.
    @objc(infiniteRegion) class var infinite: UIRegion {
        if let made = RegionRecord.infinite { return made }
        let made = UIRegion(size: .zero)
        made.regionRecord.shape = .infinite
        RegionRecord.infinite = made
        return made
    }

    /// Makes a region holding nothing; the operations make their results
    /// this way, as instances of the receiver's class.
    override init() {
        super.init()
    }

    /// A circle around the origin.
    @objc(initWithRadius:) init(radius: CGFloat) {
        super.init()
        regionRecord.shape = .circle(Double(radius))
    }

    /// A rectangle centered on the origin.
    @objc(initWithSize:) init(size: CGSize) {
        super.init()
        regionRecord.shape = .rectangle(Double(size.width), Double(size.height))
    }

    /// Reads the shape back from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let numbers = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "UIRegionShape") as? [Double],
              let shape = RegionShape(encoded: numbers) else { return nil }
        super.init()
        regionRecord.shape = shape
    }

    /// Writes the shape.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(regionRecord.shape.encoded as NSArray, forKey: "UIRegionShape")
    }

    /// QUIRK: a copy is a new region with the same shape; observed on Mac
    /// Catalyst 27.0, pinned by runRegionTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        made(regionRecord.shape)
    }

    /// The points outside.
    @objc(inverseRegion) func inverse() -> Self { made(regionRecord.shape.inverted) }

    /// The points in either.
    @objc(regionByUnionWithRegion:) func byUnion(with region: UIRegion) -> Self {
        made(.union(regionRecord.shape, region.regionRecord.shape))
    }

    /// The points in this one only.
    @objc(regionByDifferenceFromRegion:) func byDifference(from region: UIRegion) -> Self {
        made(.difference(regionRecord.shape, region.regionRecord.shape))
    }

    /// The points in both.
    @objc(regionByIntersectionWithRegion:) func byIntersection(with region: UIRegion) -> Self {
        made(.intersection(regionRecord.shape, region.regionRecord.shape))
    }

    /// Whether the point is inside.
    @objc(containsPoint:) func contains(_ point: CGPoint) -> Bool {
        regionRecord.shape.contains(x: Double(point.x), y: Double(point.y))
    }

    /// A new region of the receiver's class with a shape.
    @nonobjc final func made(_ shape: RegionShape) -> Self {
        let region = (type(of: self) as AnyObject).perform(Selector(("new"))).takeRetainedValue() as! Self
        region.regionRecord.shape = shape
        return region
    }
}

/// A region's shape.
final class RegionRecord {
    var shape = RegionShape.empty
    @MainActor static var infinite: UIRegion?
}
