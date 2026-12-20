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
extension SKPhysicsWorld {
    var gravity: CGVector = .zero
    var speed: CGFloat = 0
    unowned(unsafe) var contactDelegate: (any SKPhysicsContactDelegate)?
    @objc(addJoint:) func add(_ joint: SKPhysicsJoint) {}
    @objc(removeJoint:) func remove(_ joint: SKPhysicsJoint) {}
    @objc(removeAllJoints) func removeAllJoints() {}
    @objc(sampleFieldsAt:) func sampleFields(at position: vector_float3) -> vector_float3 { vector_float3() }
    @objc(bodyAtPoint:) func body(at point: CGPoint) -> SKPhysicsBody? { nil }
    @objc(bodyInRect:) func body(in rect: CGRect) -> SKPhysicsBody? { nil }
    @objc(bodyAlongRayStart:end:) func body(alongRayStart start: CGPoint, end: CGPoint) -> SKPhysicsBody? { nil }
    @objc(enumerateBodiesAtPoint:usingBlock:) func enumerateBodies(at point: CGPoint, using block: @escaping (SKPhysicsBody, UnsafeMutablePointer<ObjCBool>) -> Void) {}
    @objc(enumerateBodiesInRect:usingBlock:) func enumerateBodies(in rect: CGRect, using block: @escaping (SKPhysicsBody, UnsafeMutablePointer<ObjCBool>) -> Void) {}
    @objc(enumerateBodiesAlongRayStart:end:usingBlock:) func enumerateBodies(alongRayStart start: CGPoint, end: CGPoint, using block: @escaping (SKPhysicsBody, CGPoint, CGVector, UnsafeMutablePointer<ObjCBool>) -> Void) {}
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
}
