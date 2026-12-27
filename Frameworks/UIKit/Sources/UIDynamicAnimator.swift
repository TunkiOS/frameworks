import Foundation
import CoreGraphics
import UIKitPrivate

// The dynamic animator steps the simulation sixty times a second on the main
// run loop while any item moves, writing each item's centre and rotation
// back after every step, and pauses once every item has been still for a
// quarter of a second.

@objc @implementation
extension UIDynamicAnimator {
    @nonobjc final let animatorRecord = DynamicAnimatorRecord()

    /// Makes an animator for subviews of a view.
    @objc(initWithReferenceView:) init(referenceView view: UIView) {
        animatorRecord.referenceView = view
        super.init()
    }

    /// Makes an animator with no reference view, which moves items wherever
    /// they are.
    @objc override init() {
        super.init()
    }

    /// Makes an animator whose coordinate space is a layout's content.
    @objc(_compatInitWithLayout:) private init(layout: UICollectionViewLayout) {
        animatorRecord.layout = layout
        super.init()
    }

    /// Adds a behaviour once, and starts the animation.
    @objc(addBehavior:) func addBehavior(_ behavior: UIDynamicBehavior) {
        guard !animatorRecord.behaviors.contains(where: { $0 === behavior }) else { return }
        animatorRecord.behaviors.append(behavior)
        behavior.move(to: self)
        wake()
    }

    /// Takes a behaviour out.
    @objc(removeBehavior:) func removeBehavior(_ behavior: UIDynamicBehavior) {
        guard animatorRecord.behaviors.contains(where: { $0 === behavior }) else { return }
        animatorRecord.behaviors.removeAll { $0 === behavior }
        behavior.move(to: nil)
        wake()
    }

    /// Takes every behaviour out.
    @objc func removeAllBehaviors() {
        let behaviors = animatorRecord.behaviors
        animatorRecord.behaviors = []
        for behavior in behaviors { behavior.move(to: nil) }
        wake()
    }

    /// The reference view.
    @objc var referenceView: UIView? { animatorRecord.referenceView }

    /// The behaviours added.
    @objc var behaviors: [UIDynamicBehavior] { animatorRecord.behaviors }

    /// The items whose frames meet a rectangle.
    @objc(itemsInRect:) func items(in rect: CGRect) -> [any UIDynamicItem] {
        allItems.filter { DynamicItemGeometry.frame($0).intersects(rect) }
    }

    /// Reads an item's centre, size and rotation again.
    @objc(updateItemUsingCurrentState:) func updateItem(usingCurrentState item: any UIDynamicItem) {
        let key = ObjectIdentifier(item)
        guard var state = animatorRecord.states[key] else { return }
        state.body.x = Double(item.center.x)
        state.body.y = Double(item.center.y)
        state.body.width = Double(item.bounds.width)
        state.body.height = Double(item.bounds.height)
        state.body.angle = Double(atan2(item.transform.b, item.transform.a))
        state.written = (item.center, item.transform)
        animatorRecord.states[key] = state
        wake()
    }

    /// Whether items are moving.
    @objc(isRunning) final func runningGetter() -> Bool { animatorRecord.running }
    @objc(running) var isRunning: Bool { animatorRecord.running }

    /// Seconds of animation run.
    @objc var elapsedTime: TimeInterval { animatorRecord.elapsed }

    /// The delegate.
    @objc weak var delegate: (any UIDynamicAnimatorDelegate)?

    /// QUIRK: whether the animator is still, its time, and the reference
    /// view with its bounds; observed on Mac Catalyst 27.0, pinned by
    /// runMadeDynamicsTests.
    @objc public override var description: String {
        let view = animatorRecord.referenceView
        let place = view.map { "<\(NSStringFromClass(type(of: $0))): \(MenuLeaves.address($0))> \(__NSStringFromCGRect($0.bounds))" }
            ?? "<(null): 0x0> {{inf, inf}, {0, 0}}"
        let seconds = String(format: "%f", animatorRecord.elapsed)
        return "<\(NSStringFromClass(type(of: self))): \(MenuLeaves.address(self))>\(animatorRecord.running ? "" : " Stopped") (\(seconds)s) in \(place)"
    }

    // MARK: Simulation

    /// Every item of every behaviour, each once.
    @nonobjc final var allItems: [any UIDynamicItem] {
        var seen = Set<ObjectIdentifier>(), list: [any UIDynamicItem] = []
        for behavior in animatorRecord.behaviors.flatMap(\.flattened) {
            for item in behavior.behaviorRecord.items where seen.insert(ObjectIdentifier(item)).inserted { list.append(item) }
        }
        return list
    }

    /// An item's body, if the animator moves it.
    @nonobjc final func body(of item: any UIDynamicItem) -> DynamicsBody? {
        animatorRecord.states[ObjectIdentifier(item)]?.body ?? (allItems.contains { $0 === item } ? DynamicAnimatorRecord.newBody(for: item) : nil)
    }

    /// Changes an item's body, making it if needed.
    @nonobjc final func adjustBody(of item: any UIDynamicItem, _ change: (inout DynamicsBody) -> Void) {
        let key = ObjectIdentifier(item)
        var state = animatorRecord.states[key] ?? DynamicItemState(item: item)
        change(&state.body)
        animatorRecord.states[key] = state
        wake()
    }

    /// Starts the animation, if there is anything to animate.
    @nonobjc final func wake() {
        let record = animatorRecord
        record.restingFor = 0
        guard !record.behaviors.isEmpty else {
            stop()
            return
        }
        guard !record.running else { return }
        delegate?.dynamicAnimatorWillResume?(self)
        record.running = true
        record.lastTick = nil
        let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        record.timer = timer
    }

    /// Stops the animation, telling the delegate.
    @nonobjc final func stop() {
        let record = animatorRecord
        record.timer?.invalidate()
        record.timer = nil
        guard record.running else { return }
        record.running = false
        delegate?.dynamicAnimatorDidPause?(self)
    }

    /// The bounds items collide with as a boundary.
    @nonobjc final var referenceBounds: CGRect? {
        if let view = animatorRecord.referenceView { return view.bounds }
        if let layout = animatorRecord.layout { return CGRect(origin: .zero, size: layout.collectionViewContentSize) }
        return nil
    }

    /// One step of the animation.
    @nonobjc final func tick() {
        let record = animatorRecord
        let now = ProcessInfo.processInfo.systemUptime
        let interval = record.lastTick.map { Swift.min(now - $0, 0.25) } ?? 1.0 / 60
        record.lastTick = now
        step(by: interval)
    }

    /// Advances the simulation by an interval.
    @nonobjc final func step(by interval: TimeInterval) {
        let record = animatorRecord
        let items = allItems
        var order: [ObjectIdentifier: Int] = [:]
        var bodies: [DynamicsBody] = []
        var live: [ObjectIdentifier: DynamicItemState] = [:]
        for (i, item) in items.enumerated() {
            let key = ObjectIdentifier(item)
            var state = record.states[key] ?? DynamicItemState(item: item)
            state.body.width = Double(item.bounds.width)
            state.body.height = Double(item.bounds.height)
            live[key] = state
            order[key] = i
            bodies.append(state.body)
        }
        record.states = live
        func index(_ item: any UIDynamicItem) -> Int { order[ObjectIdentifier(item)] ?? -1 }

        let all = record.behaviors.flatMap(\.flattened)
        for case let properties as UIDynamicItemBehavior in all {
            for item in properties.behaviorRecord.items {
                let i = index(item)
                if i >= 0 { properties.apply(to: &bodies[i]) }
            }
        }

        var influences: [DynamicsInfluence] = []
        var collisions: [(UICollisionBehavior, Int)] = []
        for behavior in all {
            switch behavior {
            case let gravity as UIGravityBehavior: influences += gravity.influences(index)
            case let push as UIPushBehavior: influences += push.influences(index)
            case let snap as UISnapBehavior: influences += snap.influences(index)
            case let tie as UIAttachmentBehavior: influences += tie.influences(index)
            case let field as UIFieldBehavior: influences += field.influences(index, bodies: bodies, interval: interval)
            case let collision as UICollisionBehavior:
                collisions.append((collision, influences.count))
                influences.append(.collision(collision.collision(index, referenceBounds: referenceBounds)))
            default: break
            }
        }

        let contacts = DynamicsWorld.step(&bodies, influences: influences, by: interval, time: record.elapsed)
        record.elapsed += interval

        for (i, item) in items.enumerated() {
            let key = ObjectIdentifier(item)
            guard var state = record.states[key] else { continue }
            let old = state.body
            state.body = bodies[i]
            if old.x != bodies[i].x || old.y != bodies[i].y || state.written == nil {
                item.center = CGPoint(x: bodies[i].x, y: bodies[i].y)
            }
            if old.angle != bodies[i].angle {
                item.transform = CGAffineTransform(rotationAngle: CGFloat(bodies[i].angle))
            }
            state.written = (item.center, item.transform)
            record.states[key] = state
        }

        for (collision, set) in collisions {
            let own = contacts.filter {
                switch $0 {
                case .bodies(let s, _, _, _, _), .boundary(let s, _, _, _, _): return s == set
                }
            }
            collision.report(own, items: items)
        }

        animatorRecord.layout?.invalidateLayout()
        for behavior in all { behavior.behaviorRecord.action?() }

        if DynamicsWorld.isAtRest(bodies) {
            record.restingFor += interval
            if record.restingFor >= 0.25 { stop() }
        } else {
            record.restingFor = 0
        }
    }
}

/// What the animator keeps of an item between steps.
struct DynamicItemState {
    var body: DynamicsBody
    var written: (center: CGPoint, transform: CGAffineTransform)?

    @MainActor init(item: any UIDynamicItem) {
        body = DynamicAnimatorRecord.newBody(for: item)
    }
}

/// An animator's behaviours, items and clock.
final class DynamicAnimatorRecord {
    weak var referenceView: UIView?
    weak var layout: UICollectionViewLayout?
    var behaviors: [UIDynamicBehavior] = []
    var states: [ObjectIdentifier: DynamicItemState] = [:]
    var timer: Timer?
    var running = false
    var elapsed: TimeInterval = 0
    var lastTick: TimeInterval?
    var restingFor: TimeInterval = 0

    deinit { timer?.invalidate() }

    /// A body where an item is, with the default item properties.
    @MainActor static func newBody(for item: any UIDynamicItem) -> DynamicsBody {
        var body = DynamicsBody(x: Double(item.center.x), y: Double(item.center.y), width: Double(item.bounds.width), height: Double(item.bounds.height))
        body.angle = Double(atan2(item.transform.b, item.transform.a))
        body.elasticity = 0.2
        body.friction = 0.2
        body.resistance = 0.1
        body.angularResistance = 0.1
        return body
    }
}
