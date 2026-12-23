import Foundation
import CoreGraphics
import SpriteKitPrivate
import SpriteCore
import SpriteGraph

// Constraints in archives. SpriteKit gives each kind a class of its own, which an archive names.
//
// QUIRK: the classes and keys are those SpriteKit writes, observed on macOS 27.0 by archiving a constraint of every
// factory; pinned by the constraint archive checks in Tests/ArchiveTests.swift.

@objc(SKPositionConstraint) final class SKPositionConstraint: SKConstraint { override class var supportsSecureCoding: Bool { true } }
@objc(SKRotationConstraint) final class SKRotationConstraint: SKConstraint { override class var supportsSecureCoding: Bool { true } }
@objc(SKDistanceConstraint) final class SKDistanceConstraint: SKConstraint { override class var supportsSecureCoding: Bool { true } }
@objc(SKOrientationConstraint) final class SKOrientationConstraint: SKConstraint { override class var supportsSecureCoding: Bool { true } }

@MainActor extension SKConstraint {
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        func write(_ range: ConstraintRange, _ key: String) { coder.encode(SKRange(engine: range), forKey: key) }
        func write(_ target: Constraint.Target) {
            let node: SpriteGraph.Node?, point: Vector2
            switch target {
            case .node(let target): (node, point) = (target, .zero)
            case .point(let target): (node, point) = (nil, target)
            case let .pointInNode(target, space): (node, point) = (space, target)
            }
            coder.encode(node?.owner as? SKNode, forKey: "_node")
            coder.archive(CGPoint(point), forKey: "_point")
        }
        coder.encode(enabled, forKey: "_enabled")
        coder.encode(referenceNode, forKey: "_referenceNode")
        switch engineConstraint.kind {
        case let .position(x, y):
            write(x, "_xRange")
            write(y, "_yRange")
        case .rotation(let range):
            write(range, "_zRotationRange")
        case let .distance(range, target):
            write(range, "_distanceRange")
            write(target)
        case let .orientation(target, offset):
            write(offset, "_offset")
            write(target)
        }
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        func range(_ key: String) -> ConstraintRange { coder.decodeObject(of: SKRange.self, forKey: key)?.engineRange ?? .unlimited }
        func target() -> Constraint.Target {
            let point = coder.archivedPoint(forKey: "_point").vector
            guard let node = coder.decodeObject(of: SKNode.self, forKey: "_node")?.engineNode else { return .point(point) }
            return point == .zero ? .node(node) : .pointInNode(point, node)
        }
        if coder.containsValue(forKey: "_xRange") || coder.containsValue(forKey: "_yRange") {
            engineConstraint = Constraint(.position(x: range("_xRange"), y: range("_yRange")))
        } else if coder.containsValue(forKey: "_distanceRange") {
            engineConstraint = Constraint(.distance(range("_distanceRange"), to: target()))
        } else if coder.containsValue(forKey: "_offset") {
            engineConstraint = Constraint(.orientation(to: target(), offset: range("_offset")))
        } else {
            engineConstraint = Constraint(.rotation(range("_zRotationRange")))
        }
        enabled = coder.flag("_enabled", true)
        referenceNode = coder.decodeObject(of: SKNode.self, forKey: "_referenceNode")
    }
}
