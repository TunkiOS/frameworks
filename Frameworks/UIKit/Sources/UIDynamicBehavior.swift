import Foundation
import CoreGraphics

@objc @implementation
extension UIDynamicBehavior {
    @nonobjc final let behaviorRecord = DynamicBehaviorRecord()

    /// Makes a behaviour with no children and no action.
    override init() {
        super.init()
    }

    /// Adds a child once; it joins this behaviour's animator.
    @objc(addChildBehavior:) func addChildBehavior(_ behavior: UIDynamicBehavior) {
        guard behavior !== self, !behaviorRecord.children.contains(where: { $0 === behavior }) else { return }
        behaviorRecord.children.append(behavior)
        if let animator = behaviorRecord.animator { behavior.move(to: animator) }
        behaviorRecord.animator?.wake()
    }

    /// Takes a child out; it leaves this behaviour's animator.
    @objc(removeChildBehavior:) func removeChildBehavior(_ behavior: UIDynamicBehavior) {
        guard behaviorRecord.children.contains(where: { $0 === behavior }) else { return }
        behaviorRecord.children.removeAll { $0 === behavior }
        if behavior.behaviorRecord.animator != nil { behavior.move(to: nil) }
        behaviorRecord.animator?.wake()
    }

    /// The children, in the order added.
    @objc var childBehaviors: [UIDynamicBehavior] { behaviorRecord.children }

    /// The block run at each step.
    @objc var action: (() -> Void)? {
        get { behaviorRecord.action }
        set { behaviorRecord.action = newValue }
    }

    /// Does nothing here; subclasses may override it.
    @objc(willMoveToAnimator:) func willMove(to dynamicAnimator: UIDynamicAnimator?) {}

    /// The animator the behaviour, or its parent, was added to.
    @objc var dynamicAnimator: UIDynamicAnimator? { behaviorRecord.animator }

    /// Moves the behaviour and its children into an animator, or out of one.
    @nonobjc final func move(to animator: UIDynamicAnimator?) {
        willMove(to: animator)
        behaviorRecord.animator = animator
        if animator != nil { joinedAnimator() }
        for child in behaviorRecord.children { child.move(to: animator) }
    }

    /// The behaviour and its descendants, parents first.
    @nonobjc final var flattened: [UIDynamicBehavior] {
        [self] + behaviorRecord.children.flatMap(\.flattened)
    }

    /// Adds an item to the behaviour's list once.
    @nonobjc final func addListedItem(_ item: any UIDynamicItem) {
        guard !behaviorRecord.items.contains(where: { $0 === item }) else { return }
        behaviorRecord.items.append(item)
        behaviorRecord.animator?.wake()
    }

    /// Takes an item out of the behaviour's list.
    @nonobjc final func removeListedItem(_ item: any UIDynamicItem) {
        behaviorRecord.items.removeAll { $0 === item }
        behaviorRecord.animator?.wake()
    }

    /// Lets the behaviour's animator know something changed.
    @nonobjc final func changed() {
        behaviorRecord.animator?.wake()
    }

    /// The class and address, as every behaviour's description starts.
    @nonobjc final var namedAddress: String { "<\(NSStringFromClass(type(of: self))): \(MenuLeaves.address(self))>" }

    /// The items as descriptions list them; nothing for none.
    @nonobjc final var itemsText: String {
        let items = behaviorRecord.items
        guard !items.isEmpty else { return "" }
        let names = items.map { "\(NSStringFromClass(type(of: $0))):\(MenuLeaves.address($0))" }
        return "(\(items.count) items: [\(names.joined(separator: ", "))])"
    }

    /// Work a behaviour does on joining an animator.
    @nonobjc final func joinedAnimator() {
        (self as? UIAttachmentBehavior)?.measureLengthIfUnset()
    }
}

/// A behaviour's children, items, action and animator.
final class DynamicBehaviorRecord {
    var children: [UIDynamicBehavior] = []
    var items: [any UIDynamicItem] = []
    var action: (() -> Void)?
    weak var animator: UIDynamicAnimator?
}

@objc @implementation
extension UIDynamicItemGroup {
    @nonobjc final let groupRecord = DynamicItemGroupRecord()

    /// Makes a group.
    @objc(initWithItems:) init(items: [any UIDynamicItem]) {
        groupRecord.items = items
        super.init()
    }

    /// Makes a group of nothing.
    ///
    /// QUIRK: its items are nil, though the property is not declared so;
    /// observed on Mac Catalyst 27.0, pinned by runMadeDynamicsTests.
    @objc override init() {
        super.init()
    }

    /// The items.
    @objc var items: [any UIDynamicItem]! { groupRecord.items }

    /// The centre of the rectangle around the items' frames; setting it
    /// moves every item.
    ///
    /// QUIRK: a group of nothing is at zero, and keeps the centre it is
    /// given; observed on Mac Catalyst 27.0, pinned by runMadeDynamicsTests.
    @objc var center: CGPoint {
        get {
            let frame = groupRecord.frame
            guard !frame.isNull else { return groupRecord.emptyCenter }
            return CGPoint(x: frame.midX, y: frame.midY)
        }
        set {
            let old = center
            groupRecord.emptyCenter = newValue
            for item in groupRecord.items ?? [] {
                item.center = CGPoint(x: item.center.x + newValue.x - old.x, y: item.center.y + newValue.y - old.y)
            }
        }
    }

    /// The size of the rectangle around the items' frames.
    @objc var bounds: CGRect { CGRect(origin: .zero, size: groupRecord.frame.size) }

    /// QUIRK: a group's transform reads all zeros until set, and setting it
    /// changes no item; observed on Mac Catalyst 27.0, pinned by
    /// runDynamicsTests.
    @objc var transform: CGAffineTransform {
        get { groupRecord.transform }
        set { groupRecord.transform = newValue }
    }
}

/// A group's items and transform.
final class DynamicItemGroupRecord {
    var items: [any UIDynamicItem]?
    /// The centre given to a group of nothing.
    var emptyCenter = CGPoint.zero
    var transform = CGAffineTransform(a: 0, b: 0, c: 0, d: 0, tx: 0, ty: 0)

    var frame: CGRect {
        (items ?? []).map(DynamicItemGeometry.frame).reduce(CGRect.null) { $0.union($1) }
    }
}

/// Where items are, ignoring their transforms.
enum DynamicItemGeometry {
    @MainActor static func frame(_ item: any UIDynamicItem) -> CGRect {
        let size = item.bounds.size
        return CGRect(x: item.center.x - size.width / 2, y: item.center.y - size.height / 2, width: size.width, height: size.height)
    }
}
