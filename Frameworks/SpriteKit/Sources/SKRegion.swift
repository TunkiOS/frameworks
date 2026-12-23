import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
import SpritePhysics
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

/// The region an SKRegion stands for, held in a class so the SKRegion can store it.
final class SKRegionValue {
    let region: PhysicsFieldRegion
    init(_ region: PhysicsFieldRegion) { self.region = region }
}

@objc @implementation
extension SKRegion {
    @nonobjc final var value: SKRegionValue = SKRegionValue(PhysicsRegionMath.empty)
    @nonobjc final fileprivate var pathReference: CGPath? = nil
    var path: CGPath? { pathReference }
    @objc(infiniteRegion) class func infinite() -> Self {
        let region = self.init()
        region.value = SKRegionValue(.infinite)
        return region
    }
    @objc(initWithRadius:) init(radius: Float) {
        super.init()
        value = SKRegionValue(.circle(radius: radius))
    }
    @objc(initWithSize:) init(size: CGSize) {
        super.init()
        value = SKRegionValue(.rectangle(size: size.vector))
    }
    @objc(initWithPath:) init(path: CGPath) {
        super.init()
        pathReference = path
        value = SKRegionValue(.path(SKAction.path(path)))
    }
    @objc(inverseRegion) func inverse() -> Self { Self.combining(.inverse(value.region)) }
    @objc(regionByUnionWithRegion:) func byUnion(with region: SKRegion) -> Self { Self.combining(.union(value.region, region.value.region)) }
    @objc(regionByDifferenceFromRegion:) func byDifference(from region: SKRegion) -> Self { Self.combining(.difference(value.region, region.value.region)) }
    @objc(regionByIntersectionWithRegion:) func byIntersection(with region: SKRegion) -> Self { Self.combining(.intersection(value.region, region.value.region)) }
    @objc(containsPoint:) func contains(_ point: CGPoint) -> Bool { PhysicsRegionMath.contains(value.region, point.vector) }
    @objc(init) public required override init() { super.init() }
    /// Reads the region's shapes from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        guard let shape = coder.decodeObject(of: SKRegionShape.self, forKey: "_region") else { return }
        value = SKRegionValue(shape.archive.region)
        pathReference = shape.path
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the region's shapes; an empty region has none.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        guard value.region != PhysicsRegionMath.empty else { return }
        coder.encode(SKRegionShape(RegionArchive(value.region), path: pathReference), forKey: "_region")
    }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = SKRegion()
        copy.value = value
        copy.pathReference = pathReference
        return copy
    }
}

extension SKRegion {
    /// A new region of the engine's `region`.
    @nonobjc fileprivate static func combining(_ region: PhysicsFieldRegion) -> Self {
        let result = Self()
        result.value = SKRegionValue(region)
        return result
    }
}

/// The object in which a region's archive keeps its shapes. Archives name it PKRegion, as SpriteKit's do
/// (see `SKRegionShape (SKArchiveName)` in Constants.m).
@objc(SKRegionShape) final class SKRegionShape: NSObject, NSSecureCoding {
    let archive: RegionArchive
    /// The path of a region that is one path.
    let path: CGPath?

    init(_ archive: RegionArchive, path: CGPath?) {
        self.archive = archive
        self.path = path
    }

    static var supportsSecureCoding: Bool { true }

    init?(coder: NSCoder) {
        let toPoints = CGFloat(RegionArchive.pointsPerUnit)
        var paths: [CGPath] = []
        func shape(_ number: String) -> RegionArchive.Shape? {
            let name = coder.decodeObject(of: NSString.self, forKey: "_type" + number) as String? ?? "empty"
            let path = ArchivedPath.path(of: coder.decodeObject(of: ArchivedPath.classes, forKey: "_cgpath" + number), scale: toPoints)
            paths.append(path)
            return RegionArchive.Shape(typeName: name, halves: (coder.decodeFloat(forKey: "_halfx" + number), coder.decodeFloat(forKey: "_halfy" + number)),
                                       path: SKAction.path(path))
        }
        guard let first = shape("") else { return nil }
        let operation = (coder.decodeObject(of: NSString.self, forKey: "_op") as String?).flatMap(RegionArchive.Operation.init(rawValue:)) ?? .none
        archive = RegionArchive(first: first, isInverted: coder.decodeBool(forKey: "_isexclusive"), operation: operation, second: shape("2"))
        if case .path = first, operation == .none, !archive.isInverted { path = paths[0] } else { path = nil }
    }

    func encode(with coder: NSCoder) {
        func write(_ shape: RegionArchive.Shape?, _ number: String) {
            let halves = shape?.halves ?? (0, 0, 0)
            coder.encode((shape?.typeName ?? "empty") as NSString, forKey: "_type" + number)
            coder.encode(halves.0, forKey: "_halfx" + number)
            coder.encode(halves.1, forKey: "_halfy" + number)
            coder.encode(halves.2, forKey: "_halfz" + number)
            if case let .path(path)? = shape {
                coder.encode(ArchivedPath.elements(of: self.path ?? path.cgPath, scale: 1 / CGFloat(RegionArchive.pointsPerUnit)), forKey: "_cgpath" + number)
            }
        }
        write(archive.first, "")
        write(archive.second, "2")
        coder.encode(archive.isInverted, forKey: "_isexclusive")
        coder.encode(archive.operation.rawValue as NSString, forKey: "_op")
    }
}
