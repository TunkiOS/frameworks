import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIDragItem {
    @nonobjc final let itemRecord = DragItemRecord()

    /// An item whose data comes from the provider.
    @objc(initWithItemProvider:) init(itemProvider: NSItemProvider) {
        itemRecord.provider = itemProvider
        super.init()
    }

    /// An item with no data.
    ///
    /// QUIRK: its provider is nil, though the property is not declared so; observed on Mac Catalyst 27.0, pinned by
    /// runMadeInteractionTests.
    @objc override init() {
        super.init()
    }

    /// Where the item's data comes from.
    @objc var itemProvider: NSItemProvider! { itemRecord.provider }

    /// An object for the dragging application's own use.
    @objc var localObject: Any? {
        get { itemRecord.localObject }
        set { itemRecord.localObject = newValue }
    }

    /// Makes the preview drawn once the item leaves its source.
    @objc var previewProvider: (() -> UIDragPreview?)? {
        get { itemRecord.previewProvider }
        set { itemRecord.previewProvider = newValue }
    }

    /// Has the destination asked again for the preview the item drops with, while it is on its way there.
    @objc func setNeedsDropPreviewUpdate() { itemRecord.updateDropPreview?() }
}

/// What a drag item holds.
final class DragItemRecord {
    var provider: NSItemProvider?
    var localObject: Any?
    var previewProvider: (() -> UIDragPreview?)?
    /// Asks for the drop preview again, while the item drops.
    var updateDropPreview: (() -> Void)?
}

@objc @implementation
extension UIDragInteraction {
    @nonobjc final let interactionRecord = DragInteractionRecord()

    /// An interaction whose delegate, not retained, gives the items.
    @objc(initWithDelegate:) init(delegate: any UIDragInteractionDelegate) {
        heldDelegate = delegate
        interactionRecord.enabled = UIDragInteraction.isEnabledByDefault
        super.init()
    }

    /// An interaction with no delegate, which starts no drag.
    @objc override init() {
        interactionRecord.enabled = UIDragInteraction.isEnabledByDefault
        super.init()
    }

    /// The object that gives the items.
    @objc weak var delegate: (any UIDragInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UIDragInteractionDelegate)?

    /// Whether other gestures go on during a lift.
    @objc var allowsSimultaneousRecognitionDuringLift: Bool {
        get { interactionRecord.simultaneousLift }
        set { interactionRecord.simultaneousLift = newValue }
    }

    /// Whether a pointer may drag before the lift delay.
    @objc var allowsPointerDragBeforeLiftDelay: Bool {
        get { interactionRecord.pointerBeforeDelay }
        set { interactionRecord.pointerBeforeDelay = newValue }
    }

    /// How long a touch is held before the lift.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc var liftBehavior: UIDragInteraction.LiftBehavior {
        get { UIDragInteraction.LiftBehavior(rawValue: interactionRecord.liftBehavior) ?? .default }
        set { interactionRecord.liftBehavior = newValue.rawValue }
    }

    /// Whether the interaction starts drags.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { interactionRecord.enabled }
        set { interactionRecord.enabled = newValue }
    }

    /// Whether interactions start enabled: as the documentation says, on
    /// every device but a phone. The system's Mac Catalyst UIKit answers YES.
    @objc(enabledByDefault) class var isEnabledByDefault: Bool {
        @objc(isEnabledByDefault) get { UIDevice.current.userInterfaceIdiom != .phone }
    }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionRecord.view }

    /// A view losing the interaction calls its drag off.
    @objc(willMoveToView:) func willMove(to view: UIView?) {
        guard view == nil else { return }
        _compatCancelDrag()
        endLift()
        if let recognizer = interactionRecord.recognizer { interactionRecord.view?.removeGestureRecognizer(recognizer) }
        interactionRecord.recognizer = nil
    }

    /// Remembers the view, and follows its touches.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionRecord.view = view
        guard let view, interactionRecord.recognizer == nil else { return }
        let recognizer = DragLiftRecognizer(interaction: self)
        interactionRecord.recognizer = recognizer
        view.addGestureRecognizer(recognizer)
    }

    /// Starts a drag with the items the delegate gives for the location. Nothing lifts first, so there are no previews.
    @objc(_compatBeginDragAtLocation:) func _compatBeginDrag(atLocation location: CGPoint) -> Bool {
        guard let view = interactionRecord.view, let window = view.window, let session = makeSession(at: view.convert(location, to: window)) else { return false }
        interactionRecord.session = session
        beginDrag()
        return true
    }

    /// Moves the drag, telling the drop and spring-loaded interactions under it.
    @objc(_compatMoveDragToLocation:) func _compatMoveDrag(toLocation location: CGPoint) -> Bool {
        guard let session = interactionRecord.session, session.begun else { return false }
        moveDrag(to: location)
        return true
    }

    /// Drops the items on the target under the drag, if it takes them.
    @objc func _compatDropDrag() -> UIDropOperation {
        guard let session = interactionRecord.session, session.begun else { return .cancel }
        interactionRecord.session = nil
        return session.finish(dropping: true)
    }

    /// Calls the drag off.
    @objc func _compatCancelDrag() {
        guard let session = interactionRecord.session, session.begun else { return }
        interactionRecord.session = nil
        _ = session.finish(dropping: false)
    }

    /// The drag in progress.
    @objc var _compatActiveSession: (any UIDragSession)? { interactionRecord.session.flatMap { $0.begun ? $0 : nil } }
}

extension UIDragInteraction {
    /// A session with the items the delegate gives for a place in the window; nil when there are none.
    @nonobjc fileprivate func makeSession(at point: CGPoint) -> DragSessionObject? {
        guard isEnabled, let window = interactionRecord.view?.window, interactionRecord.session == nil, let delegate else { return nil }
        let session = DragSessionObject(interaction: self, window: window, location: point)
        let items = delegate.dragInteraction(self, itemsForBeginning: session)
        guard !items.isEmpty else { return nil }
        session.items = items
        return session
    }

    /// Lifts the items at a place in the window, with the previews the delegate gives, or of the whole view when it
    /// does not say. Returns whether there are any.
    @nonobjc func liftItems(atWindowPoint point: CGPoint) -> Bool {
        guard let session = makeSession(at: point) else { return false }
        interactionRecord.session = session
        for item in session.items { showPreview(of: item, in: session) }
        let animator = DragAnimator()
        interactionRecord.liftAnimator = animator
        delegate?.dragInteraction?(self, willAnimateLiftWith: animator, session: session)
        UIView.animate(withDuration: 0.2) { animator.animate() }
        return true
    }

    /// Puts an item's preview on the screen, at its own place.
    @nonobjc private func showPreview(of item: UIDragItem, in session: DragSessionObject) {
        guard let view = interactionRecord.view, view.window != nil, let delegate else { return }
        let asked = delegate.responds(to: #selector(UIDragInteractionDelegate.dragInteraction(_:previewForLifting:session:)))
        guard let preview = asked ? delegate.dragInteraction?(self, previewForLifting: item, session: session) : UITargetedDragPreview(view: view) else { return }
        session.previews.add(preview, for: item, dragAt: session.location)
    }

    /// Puts lifted items back that were let go before they moved.
    @nonobjc func endLift() {
        guard let session = interactionRecord.session, !session.begun else { return }
        interactionRecord.session = nil
        session.previews.remove()
        interactionRecord.liftAnimator?.finish(at: .start)
        interactionRecord.liftAnimator = nil
    }

    /// Begins the drag of the session's items.
    @nonobjc func beginDrag() {
        guard let session = interactionRecord.session, !session.begun else { return }
        session.begun = true
        interactionRecord.liftAnimator?.finish(at: .end)
        interactionRecord.liftAnimator = nil
        delegate?.dragInteraction?(self, sessionWillBegin: session)
        if !session.previews.isEmpty {
            session.previews.leaveSource(at: session.location, fullSize: delegate?.dragInteraction?(self, prefersFullSizePreviewsFor: session) ?? false)
        }
        DragClock.add(session)
    }

    /// Takes the drag to a place in the window.
    @nonobjc func moveDrag(to point: CGPoint) {
        guard let session = interactionRecord.session, session.begun else { return }
        session.location = point
        session.previews.move(to: point)
        delegate?.dragInteraction?(self, sessionDidMove: session)
        session.updateTarget()
    }

    /// Adds the items the delegate gives for a tap to a drag that is under way: the one it chooses, or the latest.
    /// Returns whether any were added.
    @nonobjc func addItems(atWindowPoint point: CGPoint) -> Bool {
        guard isEnabled, let view = interactionRecord.view, let window = view.window, let delegate else { return false }
        let sessions = DragClock.sessions.filter { $0.window === window }
        guard let latest = sessions.last else { return false }
        let place = window.convert(point, to: view)
        var chosen = latest
        if sessions.count > 1, delegate.responds(to: #selector(UIDragInteractionDelegate.dragInteraction(_:sessionForAddingItems:withTouchAt:))) {
            guard let answer = delegate.dragInteraction?(self, sessionForAddingItems: sessions, withTouchAt: place) as? DragSessionObject else { return false }
            chosen = answer
        }
        guard let items = delegate.dragInteraction?(self, itemsForAddingTo: chosen, withTouchAt: place), !items.isEmpty else { return false }
        if let source = chosen.interaction { source.delegate?.dragInteraction?(source, session: chosen, willAdd: items, for: self) }
        chosen.items.append(contentsOf: items)
        let place0 = chosen.location
        for item in items { showPreview(of: item, in: chosen) }
        chosen.previews.move(to: place0)
        chosen.updateTarget()
        return true
    }
}

/// A drag interaction's values and the drag it is running.
final class DragInteractionRecord {
    weak var view: UIView?
    var enabled = false
    var simultaneousLift = false
    var pointerBeforeDelay = false
    var liftBehavior: UInt = 0
    /// The session of the items that are lifted or dragged.
    var session: DragSessionObject?
    var recognizer: DragLiftRecognizer?
    var liftAnimator: DragAnimator?
}

/// A drag that began in this process: its source's session, and the drop
/// session the destinations see.
final class DragSessionObject: NSObject, UIDragSession {
    weak var interaction: UIDragInteraction?
    /// Not kept, as a program may keep the session after the drag's end.
    private(set) weak var window: UIWindow?
    /// Where the drag is, in the window's coordinates.
    var location: CGPoint
    var items: [UIDragItem] = []
    var localContext: Any?
    /// Whether the items are dragged, and not only lifted.
    var begun = false
    /// The time of the latest touch or time step; without either, the system's clock tells.
    var time: TimeInterval?
    let previews: DragPreviews
    /// The session the destinations see, which keeps this one. It is let go at the end, and then lives on only where a
    /// program keeps it.
    private lazy var dropSession: DropSessionObject! = DropSessionObject(drag: self)
    private var tracker = DropTargetTracker<ObjectIdentifier>()
    private var targets: [ObjectIdentifier: UIDropInteraction] = [:]
    private var springLoaded: UISpringLoadedInteraction?
    private let scroller = EdgeScroller()
    /// What a drop on the current target would do.
    private var operation = DropOperationValue.cancel

    init(interaction: UIDragInteraction, window: UIWindow, location: CGPoint) {
        self.interaction = interaction
        self.window = window
        self.location = location
        previews = DragPreviews(window: window)
        super.init()
    }

    func location(in view: UIView) -> CGPoint {
        window?.convert(location, to: view) ?? location
    }

    /// Whether the source allows moving; YES when its delegate does not say.
    var allowsMoveOperation: Bool {
        guard let interaction, let answer = interaction.delegate?.dragInteraction?(interaction, sessionAllowsMoveOperation: self) else { return true }
        return answer
    }

    /// Whether only this application may take the items; NO when the delegate does not say.
    var isRestrictedToDraggingApplication: Bool {
        guard let interaction else { return false }
        return interaction.delegate?.dragInteraction?(interaction, sessionIsRestrictedToDraggingApplication: self) ?? false
    }

    func hasItemsConforming(toTypeIdentifiers typeIdentifiers: [String]) -> Bool {
        items.contains { item in typeIdentifiers.contains { item.itemRecord.provider?.hasItemConformingToTypeIdentifier($0) == true } }
    }

    func canLoadObjects(ofClass aClass: any NSItemProviderReading.Type) -> Bool {
        items.contains { $0.itemRecord.provider?.canLoadObject(ofClass: aClass) == true }
    }

    /// The first drop interaction, from the view under the drag up through
    /// its superviews, whose delegate takes part in the session.
    private func dropTarget() -> UIDropInteraction? {
        var view = window?.hitTest(location, with: nil)
        while let current = view {
            for case let drop as UIDropInteraction in current.interactions {
                let id = ObjectIdentifier(drop)
                // Another drag has the view, unless it takes several at once.
                if !drop.allowsSimultaneousDropSessions, let other = drop.interactionRecord.session, other !== self { continue }
                if let delegate = drop.delegate,
                   delegate.dropInteraction?(drop, canHandle: dropSession) ?? true {
                    targets[id] = drop
                    return drop
                }
                targets[id] = drop
                tracker.note(id)
            }
            view = current.superview
        }
        return nil
    }

    /// The first spring-loaded interaction from the view under the drag up.
    private func springLoadedTarget() -> UISpringLoadedInteraction? {
        var view = window?.hitTest(location, with: nil)
        while let current = view {
            if let spring = current.interactions.lazy.compactMap({ $0 as? UISpringLoadedInteraction }).first { return spring }
            if let bar = current as? any SpringLoadedBar, let spring = bar.springInteraction(at: self.location(in: current)) { return spring }
            view = current.superview
        }
        return nil
    }

    /// Finds the target under the drag, telling the old and new targets,
    /// and asks the target what a drop would do.
    func updateTarget() {
        let target = dropTarget()
        let change = tracker.move(to: target.map(ObjectIdentifier.init))
        if let exited = change.exited.flatMap({ targets[$0] }) {
            exited.interactionRecord.session = nil
            exited.delegate?.dropInteraction?(exited, sessionDidExit: dropSession)
        }
        if let target {
            target.interactionRecord.session = self
            if change.entered != nil { target.delegate?.dropInteraction?(target, sessionDidEnter: dropSession) }
            operation = DropSessionObject.operation(of: target.delegate?.dropInteraction?(target, sessionDidUpdate: dropSession),
                                                    allowsMove: allowsMoveOperation)
        } else {
            operation = .cancel
        }
        let spring = springLoadedTarget()
        if spring !== springLoaded {
            springLoaded?._compatDragEnded()
            springLoaded = spring
        }
        loadSpring()
    }

    /// Tells the spring-loaded view under the drag that it is still there.
    private func loadSpring() {
        guard let spring = springLoaded, let view = spring.view else { return }
        spring._compatDrag(atLocation: location(in: view), time: time ?? ProcessInfo.processInfo.systemUptime)
    }

    /// Time went by, with the drag moving or not: what is held at an edge scrolls, and a spring-loaded view may open.
    func advance(to time: TimeInterval) {
        self.time = time
        guard let window else { return }
        // Scrolling puts something else under the drag.
        if scroller.advance(to: time, under: window.hitTest(location, with: nil), at: location, in: window) { updateTarget() } else { loadSpring() }
    }

    /// Ends the session: drops on the target when asked to and it takes the
    /// items, and tells the source and every target that took part. The end
    /// waits for the previews to get where they go, when there are any.
    func finish(dropping: Bool) -> UIDropOperation {
        DragClock.remove(self)
        springLoaded?._compatDragEnded()
        springLoaded = nil
        let target = tracker.current.flatMap { targets[$0] }
        let result = dropping && target != nil ? operation : .cancel
        let final = UIDropOperation(rawValue: UInt(result.rawValue)) ?? .cancel
        if let source = interaction { source.delegate?.dragInteraction?(source, session: self, willEndWith: final) }
        if let target {
            if result.performs {
                target.delegate?.dropInteraction?(target, performDrop: dropSession)
            } else {
                target.delegate?.dropInteraction?(target, sessionDidExit: dropSession)
            }
        }
        if previews.isEmpty {
            conclude(final, on: target)
        } else if result.performs, let target {
            settle(on: target) { self.conclude(final, on: target) }
        } else {
            settleBack { self.conclude(final, on: target) }
        }
        return final
    }

    /// Tells everyone that the session is over.
    private func conclude(_ operation: UIDropOperation, on target: UIDropInteraction?) {
        let performed = operation == .copy || operation == .move
        for item in items { item.itemRecord.updateDropPreview = nil }
        if let source = interaction { source.delegate?.dragInteraction?(source, session: self, didEndWith: operation) }
        if let target, performed { target.delegate?.dropInteraction?(target, concludeDrop: dropSession) }
        for id in tracker.participants {
            guard let drop = targets[id] else { continue }
            if drop.interactionRecord.session === self { drop.interactionRecord.session = nil }
            drop.delegate?.dropInteraction?(drop, sessionDidEnd: dropSession)
        }
        if performed, let source = interaction { source.delegate?.dragInteraction?(source, sessionDidTransferItems: self) }
        targets = [:]
        dropSession = nil
    }

    /// Takes the previews to where the target's delegate has each item drop.
    private func settle(on target: UIDropInteraction, completion: @escaping () -> Void) {
        guard let view = target.view else { return completion() }
        let place = location(in: view)
        var places: [ObjectIdentifier: UITargetedDragPreview] = [:], animators: [DragAnimator] = []
        let asked = target.delegate?.responds(to: #selector(UIDropInteractionDelegate.dropInteraction(_:previewForDropping:withDefault:))) ?? false
        for item in items {
            guard let standard = previews.current(for: item, in: view) else { continue }
            func ask() -> UITargetedDragPreview? {
                asked ? target.delegate?.dropInteraction?(target, previewForDropping: item, withDefault: standard)
                    : standard.retargetedPreview(with: UIDragPreviewTarget(container: view, center: place))
            }
            places[ObjectIdentifier(item)] = ask()
            item.itemRecord.updateDropPreview = { [weak previews] in
                previews?.retarget(item, to: ask())
            }
            let animator = DragAnimator()
            target.delegate?.dropInteraction?(target, item: item, willAnimateDropWith: animator)
            animators.append(animator)
        }
        previews.settle(to: places, animators: animators, position: .end, completion: completion)
    }

    /// Takes the previews back to where the items lifted from.
    private func settleBack(completion: @escaping () -> Void) {
        var places: [ObjectIdentifier: UITargetedDragPreview] = [:], animators: [DragAnimator] = []
        for item in items {
            guard let source = interaction, let delegate = source.delegate, let original = previews.original(for: item) else { continue }
            let asked = delegate.responds(to: #selector(UIDragInteractionDelegate.dragInteraction(_:previewForCancelling:withDefault:)))
            places[ObjectIdentifier(item)] = asked ? delegate.dragInteraction?(source, previewForCancelling: item, withDefault: original) : original
            let animator = DragAnimator()
            delegate.dragInteraction?(source, item: item, willAnimateCancelWith: animator)
            animators.append(animator)
        }
        previews.settle(to: places, animators: animators, position: .end, completion: completion)
    }
}

/// The destinations' side of an in-process drag. It keeps the drag, so that its items can still be read and loaded when
/// a program holds on to it after the drop.
final class DropSessionObject: NSObject, UIDropSession {
    let drag: DragSessionObject
    let progress = Progress(totalUnitCount: 0)
    let indicator = DropIndicatorStyle()
    var progressIndicatorStyle: UIDropSessionProgressIndicatorStyle {
        get { indicator.style }
        set { indicator.style = newValue }
    }

    init(drag: DragSessionObject) {
        self.drag = drag
        super.init()
    }

    var items: [UIDragItem] { drag.items }
    var localDragSession: (any UIDragSession)? { drag }
    var allowsMoveOperation: Bool { drag.allowsMoveOperation }
    var isRestrictedToDraggingApplication: Bool { drag.isRestrictedToDraggingApplication }
    func location(in view: UIView) -> CGPoint { drag.location(in: view) }
    func hasItemsConforming(toTypeIdentifiers typeIdentifiers: [String]) -> Bool { drag.hasItemsConforming(toTypeIdentifiers: typeIdentifiers) }
    func canLoadObjects(ofClass aClass: any NSItemProviderReading.Type) -> Bool { drag.canLoadObjects(ofClass: aClass) }

    /// Loads an object of the class from each item that can make one; the
    /// block gets them on the main queue, in the items' order, once all have
    /// loaded or failed.
    func loadObjects(ofClass aClass: any NSItemProviderReading.Type, completion: @escaping ([any NSItemProviderReading]) -> Void) -> Progress {
        let providers = items.compactMap(\.itemRecord.provider).filter { $0.canLoadObject(ofClass: aClass) }
        let overall = Progress(totalUnitCount: Int64(providers.count))
        let results = LoadResults(count: providers.count)
        let group = DispatchGroup()
        for (index, provider) in providers.enumerated() {
            group.enter()
            // QUIRK: a provider may answer one load more than once, and only the first answer counts. Observed on
            // macOS 27.0.1 through NSItemProvider's public interface: a loader that calls its completion twice has
            // loadObject(ofClass:) call its handler twice, and so may a load that is cancelled as its data arrives
            // (once with the object, once with an error). Pinned by runDropProgressTests.
            let child = provider.loadObject(ofClass: aClass) { object, _ in
                if results.set(object, at: index) { group.leave() }
            }
            overall.addChild(child, withPendingUnitCount: 1)
        }
        let shown = providers.isEmpty ? nil : DropProgress(overall, of: self)
        group.notify(queue: .main) {
            shown?.finish()
            completion(results.objects)
        }
        progress.totalUnitCount += overall.totalUnitCount
        progress.addChild(overall, withPendingUnitCount: overall.totalUnitCount)
        return overall
    }

    /// What a drop proposal comes to in a session with or without moving.
    /// The proposal's operation is read by key so that this does not depend
    /// on how UIDropProposal's header types it.
    static func operation(of proposal: NSObject?, allowsMove: Bool) -> DropOperationValue {
        guard let proposal, let value = proposal.value(forKey: "operation") as? NSNumber else { return .cancel }
        return DropOperationValue.resolve(proposed: value.intValue, allowsMove: allowsMove)
    }
}

/// Objects loaded for a drop, kept in the items' order whatever order they
/// arrive in.
final class LoadResults: @unchecked Sendable {
    private let lock = NSLock()
    private var slots: [(any NSItemProviderReading)?]
    private var answered: [Bool]

    init(count: Int) {
        slots = Array(repeating: nil, count: count)
        answered = Array(repeating: false, count: count)
    }

    /// Keeps an item's first answer, and says whether this was it.
    func set(_ object: (any NSItemProviderReading)?, at index: Int) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !answered[index] else { return false }
        answered[index] = true
        slots[index] = object
        return true
    }

    var objects: [any NSItemProviderReading] {
        lock.lock()
        defer { lock.unlock() }
        return slots.compactMap { $0 }
    }
}
