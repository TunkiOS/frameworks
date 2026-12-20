import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKRegion {
    var path: CGPath? { nil }
    @objc(infiniteRegion) class func infinite() -> Self { self.init() }
    @objc(initWithRadius:) init(radius: Float) { super.init() }
    @objc(initWithSize:) init(size: CGSize) { super.init() }
    @objc(initWithPath:) init(path: CGPath) { super.init() }
    @objc(inverseRegion) func inverse() -> Self { self }
    @objc(regionByUnionWithRegion:) func byUnion(with region: SKRegion) -> Self { self }
    @objc(regionByDifferenceFromRegion:) func byDifference(from region: SKRegion) -> Self { self }
    @objc(regionByIntersectionWithRegion:) func byIntersection(with region: SKRegion) -> Self { self }
    @objc(containsPoint:) func contains(_ point: CGPoint) -> Bool { false }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
