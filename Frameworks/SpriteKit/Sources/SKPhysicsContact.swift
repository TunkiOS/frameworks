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
extension SKPhysicsContact {
    var bodyA: SKPhysicsBody { SKPhysicsBody() }
    var bodyB: SKPhysicsBody { SKPhysicsBody() }
    var contactPoint: CGPoint { .zero }
    var contactNormal: CGVector { .zero }
    var collisionImpulse: CGFloat { 0 }
    @objc(init) public required override init() { super.init() }
}
