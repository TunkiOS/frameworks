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
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation @MainActor
extension SKConstraint {
    /// The engine constraint that holds this one's state.
    @nonobjc final var engineConstraint: Constraint = Constraint.zRotation(.unlimited)
    var enabled: Bool { get { engineConstraint.isEnabled } set { engineConstraint.isEnabled = newValue } }
    var referenceNode: SKNode? {
        get { engineConstraint.referenceNode?.owner as? SKNode }
        set { engineConstraint.referenceNode = newValue?.engineNode }
    }
    @objc(positionX:) class func positionX(_ range: SKRange) -> Self { made(.positionX(range.engineRange)) }
    @objc(positionY:) class func positionY(_ range: SKRange) -> Self { made(.positionY(range.engineRange)) }
    @objc(positionX:Y:) class func positionX(_ xRange: SKRange, y yRange: SKRange) -> Self { made(.position(x: xRange.engineRange, y: yRange.engineRange)) }
    @objc(distance:toNode:) class func distance(_ range: SKRange, to node: SKNode) -> Self { made(.distance(range.engineRange, to: node.engineNode)) }
    @objc(distance:toPoint:) class func distance(_ range: SKRange, to point: CGPoint) -> Self { made(.distance(range.engineRange, to: point.vector)) }
    @objc(distance:toPoint:inNode:) class func distance(_ range: SKRange, to point: CGPoint, in node: SKNode) -> Self { made(.distance(range.engineRange, to: point.vector, in: node.engineNode)) }
    @objc(zRotation:) class func zRotation(_ zRange: SKRange) -> Self { made(.zRotation(zRange.engineRange)) }
    @objc(orientToNode:offset:) class func orient(to node: SKNode, offset radians: SKRange) -> Self { made(.orient(to: node.engineNode, offset: radians.engineRange)) }
    @objc(orientToPoint:offset:) class func orient(to point: CGPoint, offset radians: SKRange) -> Self { made(.orient(to: point.vector, offset: radians.engineRange)) }
    @objc(orientToPoint:inNode:offset:) class func orient(to point: CGPoint, in node: SKNode, offset radians: SKRange) -> Self { made(.orient(to: point.vector, in: node.engineNode, offset: radians.engineRange)) }
    @objc(init) public required override init() { super.init() }
    /// Reads the constraint of the archive's class: its ranges, and the node or point it measures from.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the constraint's ranges, the node and point it measures from, and its reference node.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = type(of: self).init()
        copy.engineConstraint = Constraint(engineConstraint.kind)
        copy.engineConstraint.isEnabled = engineConstraint.isEnabled
        copy.engineConstraint.referenceNode = engineConstraint.referenceNode
        return copy
    }
}

@MainActor extension SKConstraint {
    /// A constraint of the engine's `constraint`, of the class for its kind.
    @nonobjc fileprivate static func made(_ constraint: Constraint) -> Self {
        let kind: SKConstraint.Type = switch constraint.kind {
        case .position: SKPositionConstraint.self
        case .rotation: SKRotationConstraint.self
        case .distance: SKDistanceConstraint.self
        case .orientation: SKOrientationConstraint.self
        }
        let result = Self.self == SKConstraint.self ? kind.init() : Self()
        result.engineConstraint = constraint
        return unsafeDowncast(result, to: Self.self)
    }
}
