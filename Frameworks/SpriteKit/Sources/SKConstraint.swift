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
extension SKConstraint {
    var enabled: Bool = false
    var referenceNode: SKNode? = nil
    @objc(positionX:) class func positionX(_ range: SKRange) -> Self { self.init() }
    @objc(positionY:) class func positionY(_ range: SKRange) -> Self { self.init() }
    @objc(positionX:Y:) class func positionX(_ xRange: SKRange, y yRange: SKRange) -> Self { self.init() }
    @objc(distance:toNode:) class func distance(_ range: SKRange, to node: SKNode) -> Self { self.init() }
    @objc(distance:toPoint:) class func distance(_ range: SKRange, to point: CGPoint) -> Self { self.init() }
    @objc(distance:toPoint:inNode:) class func distance(_ range: SKRange, to point: CGPoint, in node: SKNode) -> Self { self.init() }
    @objc(zRotation:) class func zRotation(_ zRange: SKRange) -> Self { self.init() }
    @objc(orientToNode:offset:) class func orient(to node: SKNode, offset radians: SKRange) -> Self { self.init() }
    @objc(orientToPoint:offset:) class func orient(to point: CGPoint, offset radians: SKRange) -> Self { self.init() }
    @objc(orientToPoint:inNode:offset:) class func orient(to point: CGPoint, in node: SKNode, offset radians: SKRange) -> Self { self.init() }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
