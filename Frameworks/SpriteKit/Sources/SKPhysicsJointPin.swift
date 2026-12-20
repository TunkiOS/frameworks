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
extension SKPhysicsJointPin {
    @objc(jointWithBodyA:bodyB:anchor:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchor: CGPoint) -> SKPhysicsJointPin { self.init() }
    var shouldEnableLimits: Bool = false
    var lowerAngleLimit: CGFloat = 0
    var upperAngleLimit: CGFloat = 0
    var frictionTorque: CGFloat = 0
    var rotationSpeed: CGFloat = 0
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
