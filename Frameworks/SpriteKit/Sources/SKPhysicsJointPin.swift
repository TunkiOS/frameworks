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
extension SKPhysicsJointPin {
    @nonobjc final fileprivate var pin: PinJoint? { engineJoint as? PinJoint }
    @objc(jointWithBodyA:bodyB:anchor:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchor: CGPoint) -> SKPhysicsJointPin {
        joining(bodyA, bodyB) { PinJoint(bodyA: $0, bodyB: $1, anchor: anchor.vector) }
    }
    var shouldEnableLimits: Bool { get { pin?.shouldEnableLimits ?? false } set { pin?.shouldEnableLimits = newValue } }
    var lowerAngleLimit: CGFloat { get { CGFloat(pin?.lowerAngleLimit ?? 0) } set { pin?.lowerAngleLimit = Float(newValue) } }
    var upperAngleLimit: CGFloat { get { CGFloat(pin?.upperAngleLimit ?? 0) } set { pin?.upperAngleLimit = Float(newValue) } }
    var frictionTorque: CGFloat { get { CGFloat(pin?.frictionTorque ?? 0) } set { pin?.frictionTorque = Float(newValue) } }
    var rotationSpeed: CGFloat { get { CGFloat(pin?.rotationSpeed ?? 0) } set { pin?.rotationSpeed = Float(newValue) } }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
