import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UICollisionBehavior {
    @nonobjc final let collisionRecord = CollisionRecord()

    /// Makes a behaviour in which items collide with everything.
    @objc(initWithItems:) init(items: [any UIDynamicItem]) {
        super.init()
        behaviorRecord.items = items
    }

    /// Makes a behaviour with no items.
    @objc override convenience init() {
        self.init(items: [])
    }

    /// Adds an item once.
    @objc(addItem:) func addItem(_ item: any UIDynamicItem) { addListedItem(item) }
    /// Takes an item out.
    @objc(removeItem:) func removeItem(_ item: any UIDynamicItem) { removeListedItem(item) }
    /// The items.
    @objc var items: [any UIDynamicItem] { behaviorRecord.items }

    /// What the items collide with.
    @objc var collisionMode: UICollisionBehavior.Mode {
        get { collisionRecord.mode }
        set { collisionRecord.mode = newValue; changed() }
    }

    /// Whether the reference bounds are a boundary.
    @objc var translatesReferenceBoundsIntoBoundary: Bool {
        get { collisionRecord.referenceInsets != nil }
        set { collisionRecord.referenceInsets = newValue ? .zero : nil; changed() }
    }

    /// Makes the inset reference bounds a boundary.
    @objc(setTranslatesReferenceBoundsIntoBoundaryWithInsets:) func setTranslatesReferenceBoundsIntoBoundary(with insets: UIEdgeInsets) {
        collisionRecord.referenceInsets = insets
        changed()
    }

    /// Adds or replaces a boundary along a path.
    @objc(addBoundaryWithIdentifier:forPath:) func addBoundary(withIdentifier identifier: any NSCopying, for bezierPath: UIBezierPath) {
        collisionRecord.setBoundary(identifier, bezierPath.copy() as! UIBezierPath)
        changed()
    }

    /// Adds or replaces a boundary along a line.
    @objc(addBoundaryWithIdentifier:fromPoint:toPoint:) func addBoundary(withIdentifier identifier: any NSCopying, from p1: CGPoint, to p2: CGPoint) {
        let path = UIBezierPath()
        path.move(to: p1)
        path.addLine(to: p2)
        collisionRecord.setBoundary(identifier, path, ends: [NSValue(cgPoint: p1), NSValue(cgPoint: p2)])
        changed()
    }

    /// A boundary's path.
    @objc(boundaryWithIdentifier:) func boundary(withIdentifier identifier: any NSCopying) -> UIBezierPath? {
        collisionRecord.boundaries.first { CollisionRecord.same($0.identifier, identifier) }?.path
    }

    /// Takes a boundary out.
    @objc(removeBoundaryWithIdentifier:) func removeBoundary(withIdentifier identifier: any NSCopying) {
        collisionRecord.boundaries.removeAll { CollisionRecord.same($0.identifier, identifier) }
        changed()
    }

    /// The identifiers of the added boundaries, or nil for none.
    @objc var boundaryIdentifiers: [any NSCopying]? {
        collisionRecord.boundaries.isEmpty ? nil : collisionRecord.boundaries.map(\.identifier)
    }

    /// QUIRK: taking every boundary out leaves the reference bounds a
    /// boundary; observed on Mac Catalyst 27.0, pinned by runDynamicsTests.
    @objc func removeAllBoundaries() {
        collisionRecord.boundaries.removeAll()
        changed()
    }

    /// The object told of contacts.
    @objc weak var collisionDelegate: (any UICollisionBehaviorDelegate)?

    /// QUIRK: the mode, the boundaries and the items follow the brackets, a
    /// boundary along a line as its two ends and any other as its path;
    /// observed on Mac Catalyst 27.0, pinned by runMadeDynamicsTests.
    @objc public override var description: String {
        let mode = collisionRecord.mode == .items ? "Items" : collisionRecord.mode == .boundaries ? "Boundaries" : "All"
        let boundaries: String
        if collisionRecord.referenceInsets != nil {
            boundaries = "Reference Bounds"
        } else if collisionRecord.boundaries.isEmpty {
            boundaries = "(null)"
        } else {
            let paths = NSMutableDictionary()
            for boundary in collisionRecord.boundaries { paths.setObject(boundary.ends ?? boundary.path as Any, forKey: boundary.identifier) }
            boundaries = paths.description
        }
        return "\(namedAddress) (\(mode)) (\(boundaries)) \(itemsText)"
    }

    /// The rule for one step, with the reference bounds given.
    @nonobjc final func collision(_ index: (any UIDynamicItem) -> Int, referenceBounds: CGRect?) -> DynamicsCollision {
        var segments: [DynamicsSegment] = []
        for (number, boundary) in collisionRecord.boundaries.enumerated() {
            segments += CollisionRecord.segments(of: boundary.path, boundary: number)
        }
        var container: (x: Double, y: Double, width: Double, height: Double, boundary: Int)?
        if let insets = collisionRecord.referenceInsets, let bounds = referenceBounds {
            let r = CGRect(x: bounds.minX + insets.left, y: bounds.minY + insets.top,
                           width: bounds.width - insets.left - insets.right, height: bounds.height - insets.top - insets.bottom)
            container = (Double(r.minX), Double(r.minY), Double(r.width), Double(r.height), -1)
        }
        let mode = collisionRecord.mode
        return DynamicsCollision(bodies: items.map(index), segments: segments, container: container,
                                 items: mode.contains(.items), boundaries: mode.contains(.boundaries))
    }

    /// Tells the delegate of contacts that began and ended.
    @nonobjc final func report(_ contacts: [DynamicsContact], items list: [any UIDynamicItem]) {
        var current: [DynamicsContactKey: DynamicsContact] = [:]
        for contact in contacts { current[contact.key] = contact }
        let previous = collisionRecord.contacts
        collisionRecord.contacts = Set(current.keys)
        guard let delegate = collisionDelegate else { return }
        func identifier(_ boundary: Int) -> (any NSCopying)? {
            boundary >= 0 && boundary < collisionRecord.boundaries.count ? collisionRecord.boundaries[boundary].identifier : nil
        }
        for key in previous.subtracting(current.keys) where key.first < list.count {
            if key.boundary {
                delegate.collisionBehavior?(self, endedContactFor: list[key.first], withBoundaryIdentifier: identifier(key.second))
            } else if key.second < list.count {
                delegate.collisionBehavior?(self, endedContactFor: list[key.first], with: list[key.second])
            }
        }
        for (key, contact) in current where !previous.contains(key) && key.first < list.count {
            switch contact {
            case .boundary(_, _, let boundary, let x, let y):
                delegate.collisionBehavior?(self, beganContactFor: list[key.first], withBoundaryIdentifier: identifier(boundary), at: CGPoint(x: x, y: y))
            case .bodies(_, _, _, let x, let y):
                guard key.second < list.count else { continue }
                delegate.collisionBehavior?(self, beganContactFor: list[key.first], with: list[key.second], at: CGPoint(x: x, y: y))
            }
        }
    }
}

/// A collision behaviour's mode, boundaries and contacts.
final class CollisionRecord {
    var mode = UICollisionBehavior.Mode.everything
    var referenceInsets: UIEdgeInsets?
    /// The boundaries, with the ends of those given as a line.
    var boundaries: [(identifier: any NSCopying, path: UIBezierPath, ends: [NSValue]?)] = []
    var contacts: Set<DynamicsContactKey> = []

    static func same(_ a: any NSCopying, _ b: any NSCopying) -> Bool {
        (a as AnyObject).isEqual(b as AnyObject)
    }

    func setBoundary(_ identifier: any NSCopying, _ path: UIBezierPath, ends: [NSValue]? = nil) {
        if let at = boundaries.firstIndex(where: { CollisionRecord.same($0.identifier, identifier) }) {
            (boundaries[at].path, boundaries[at].ends) = (path, ends)
        } else {
            boundaries.append(((identifier.copy(with: nil) as? any NSCopying) ?? identifier, path, ends))
        }
    }

    /// The straight pieces of a path's outline; curves are cut into eight.
    @MainActor static func segments(of path: UIBezierPath, boundary: Int) -> [DynamicsSegment] {
        var segments: [DynamicsSegment] = []
        var start = CGPoint.zero, last = CGPoint.zero
        func line(to p: CGPoint) {
            segments.append(DynamicsSegment(x1: Double(last.x), y1: Double(last.y), x2: Double(p.x), y2: Double(p.y), boundary: boundary))
            last = p
        }
        path.cgPath.applyWithBlock { pointer in
            let element = pointer.pointee
            let points = element.points
            switch element.type {
            case .moveToPoint:
                start = points[0]
                last = points[0]
            case .addLineToPoint:
                line(to: points[0])
            case .addQuadCurveToPoint:
                let p0 = last, c = points[0], p = points[1]
                for step in 1...8 {
                    let t = CGFloat(step) / 8, u = 1 - t
                    line(to: CGPoint(x: u * u * p0.x + 2 * u * t * c.x + t * t * p.x, y: u * u * p0.y + 2 * u * t * c.y + t * t * p.y))
                }
            case .addCurveToPoint:
                let p0 = last, c1 = points[0], c2 = points[1], p = points[2]
                for step in 1...8 {
                    let t = CGFloat(step) / 8, u = 1 - t
                    let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
                    line(to: CGPoint(x: a * p0.x + b * c1.x + c * c2.x + d * p.x, y: a * p0.y + b * c1.y + c * c2.y + d * p.y))
                }
            case .closeSubpath:
                if last != start { line(to: start) }
            @unknown default:
                break
            }
        }
        return segments
    }
}
