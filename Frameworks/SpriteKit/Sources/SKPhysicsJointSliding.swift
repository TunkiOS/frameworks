import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpritePhysics
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKPhysicsJointSliding {
    @nonobjc final fileprivate var slider: SlidingJoint? { engineJoint as? SlidingJoint }
    @objc(jointWithBodyA:bodyB:anchor:axis:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchor: CGPoint, axis: CGVector) -> SKPhysicsJointSliding {
        joining(bodyA, bodyB) { SlidingJoint(bodyA: $0, bodyB: $1, anchor: anchor.vector, axis: axis.vector) }
    }
    var shouldEnableLimits: Bool { get { slider?.shouldEnableLimits ?? false } set { slider?.shouldEnableLimits = newValue } }
    var lowerDistanceLimit: CGFloat { get { CGFloat(slider?.lowerDistanceLimit ?? 0) } set { slider?.lowerDistanceLimit = Float(newValue) } }
    var upperDistanceLimit: CGFloat { get { CGFloat(slider?.upperDistanceLimit ?? 0) } set { slider?.upperDistanceLimit = Float(newValue) } }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
