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
extension SKPhysicsContact {
    @nonobjc final fileprivate var firstBody: SKPhysicsBody? = nil
    @nonobjc final fileprivate var secondBody: SKPhysicsBody? = nil
    @nonobjc final fileprivate var point: CGPoint = .zero
    @nonobjc final fileprivate var normal: CGVector = .zero
    @nonobjc final fileprivate var impulse: CGFloat = 0
    var bodyA: SKPhysicsBody { firstBody ?? SKPhysicsBody() }
    var bodyB: SKPhysicsBody { secondBody ?? SKPhysicsBody() }
    var contactPoint: CGPoint { point }
    var contactNormal: CGVector { normal }
    var collisionImpulse: CGFloat { impulse }
    @objc(init) public required override init() { super.init() }
}

extension SKPhysicsContact {
    /// A contact the engine reported, with the bodies' wrappers.
    @nonobjc static func report(_ contact: PhysicsContact) -> SKPhysicsContact {
        let result = SKPhysicsContact()
        result.firstBody = SKPhysicsLinks.wrapper(for: contact.bodyA)
        result.secondBody = SKPhysicsLinks.wrapper(for: contact.bodyB)
        result.point = CGPoint(contact.contactPoint)
        result.normal = CGVector(dx: CGFloat(contact.contactNormal.x), dy: CGFloat(contact.contactNormal.y))
        result.impulse = CGFloat(contact.collisionImpulse)
        return result
    }
}
