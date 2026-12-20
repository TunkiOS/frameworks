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
extension SKPhysicsJointLimit {
    @nonobjc final fileprivate var rope: DistanceJoint? { engineJoint as? DistanceJoint }
    var maxLength: CGFloat { get { CGFloat(rope?.maxLength ?? 0) } set { rope?.maxLength = Float(newValue) } }
    @objc(jointWithBodyA:bodyB:anchorA:anchorB:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchorA: CGPoint, anchorB: CGPoint) -> SKPhysicsJointLimit {
        joining(bodyA, bodyB) { DistanceJoint.rope(bodyA: $0, bodyB: $1, anchorA: anchorA.vector, anchorB: anchorB.vector) }
    }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
