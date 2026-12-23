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

    /// Where the item's data comes from.
    @objc var itemProvider: NSItemProvider { itemRecord.provider! }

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

    /// Nothing draws drop previews here, so there is nothing to make again.
    @objc func setNeedsDropPreviewUpdate() {}
}

/// What a drag item holds.
final class DragItemRecord {
    var provider: NSItemProvider?
    var localObject: Any?
    var previewProvider: (() -> UIDragPreview?)?
}

@objc @implementation
extension UIDragInteraction {
    @nonobjc final let interactionRecord = DragInteractionRecord()

    /// An interaction whose delegate, not retained, gives the items.
    @objc(initWithDelegate:) init(delegate: any UIDragInteractionDelegate) {
        self.delegate = delegate
        interactionRecord.enabled = UIDragInteraction.isEnabledByDefault
        super.init()
    }

    /// The object that gives the items.
    @objc private(set) weak var delegate: (any UIDragInteractionDelegate)?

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
        if view == nil { _compatCancelDrag() }
    }

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionRecord.view = view
    }

    /// Starts a drag with the items the delegate gives for the location.
    @objc(_compatBeginDragAtLocation:) func _compatBeginDrag(atLocation location: CGPoint) -> Bool {
        guard isEnabled, let view = interactionRecord.view, let window = view.window,
              interactionRecord.session == nil, let delegate else { return false }
        let session = DragSessionObject(interaction: self, window: window, location: view.convert(location, to: window))
        let items = delegate.dragInteraction(self, itemsForBeginning: session)
        guard !items.isEmpty else { return false }
        session.items = items
        interactionRecord.session = session
        delegate.dragInteraction?(self, sessionWillBegin: session)
        return true
    }

    /// Moves the drag, telling the drop and spring-loaded interactions under it.
    @objc(_compatMoveDragToLocation:) func _compatMoveDrag(toLocation location: CGPoint) -> Bool {
        guard let session = interactionRecord.session else { return false }
        session.location = location
        delegate?.dragInteraction?(self, sessionDidMove: session)
        session.updateTarget()
        return true
    }

    /// Drops the items on the target under the drag, if it takes them.
    @objc func _compatDropDrag() -> UIDropOperation {
        guard let session = interactionRecord.session else { return .cancel }
        interactionRecord.session = nil
        return session.finish(dropping: true)
    }

    /// Calls the drag off.
    @objc func _compatCancelDrag() {
        guard let session = interactionRecord.session else { return }
        interactionRecord.session = nil
        _ = session.finish(dropping: false)
    }

    /// The drag in progress.
    @objc var _compatActiveSession: (any UIDragSession)? { interactionRecord.session }
}

/// A drag interaction's values and the drag it is running.
final class DragInteractionRecord {
    weak var view: UIView?
    var enabled = false
    var simultaneousLift = false
    var pointerBeforeDelay = false
    var liftBehavior: UInt = 0
    var session: DragSessionObject?
}

/// A drag that began in this process: its source's session, and the drop
/// session the destinations see.
final class DragSessionObject: NSObject, UIDragSession {
    weak var interaction: UIDragInteraction?
    let window: UIWindow
    /// Where the drag is, in the window's coordinates.
    var location: CGPoint
    var items: [UIDragItem] = []
    var localContext: Any?
    lazy var dropSession = DropSessionObject(drag: self)
    private var tracker = DropTargetTracker<ObjectIdentifier>()
    private var targets: [ObjectIdentifier: UIDropInteraction] = [:]
    private var springLoaded: UISpringLoadedInteraction?
    /// What a drop on the current target would do.
    private var operation = DropOperationValue.cancel

    init(interaction: UIDragInteraction, window: UIWindow, location: CGPoint) {
        self.interaction = interaction
        self.window = window
        self.location = location
        super.init()
    }

    func location(in view: UIView) -> CGPoint {
        window.convert(location, to: view)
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
        items.contains { item in typeIdentifiers.contains { item.itemProvider.hasItemConformingToTypeIdentifier($0) } }
    }

    func canLoadObjects(ofClass aClass: any NSItemProviderReading.Type) -> Bool {
        items.contains { $0.itemProvider.canLoadObject(ofClass: aClass) }
    }

    /// The first drop interaction, from the view under the drag up through
    /// its superviews, whose delegate takes part in the session.
    private func dropTarget() -> UIDropInteraction? {
        var view = window.hitTest(location, with: nil)
        while let current = view {
            for case let drop as UIDropInteraction in current.interactions {
                let id = ObjectIdentifier(drop)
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
        var view = window.hitTest(location, with: nil)
        while let current = view {
            if let spring = current.interactions.lazy.compactMap({ $0 as? UISpringLoadedInteraction }).first { return spring }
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
            exited.delegate?.dropInteraction?(exited, sessionDidExit: dropSession)
        }
        if let target {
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
        if let spring, let springView = spring.view {
            spring._compatDrag(atLocation: location(in: springView), time: ProcessInfo.processInfo.systemUptime)
        }
    }

    /// Ends the session: drops on the target when asked to and it takes the
    /// items, and tells the source and every target that took part.
    func finish(dropping: Bool) -> UIDropOperation {
        springLoaded?._compatDragEnded()
        springLoaded = nil
        let target = tracker.current.flatMap { targets[$0] }
        let result = dropping && target != nil ? operation : .cancel
        let final = UIDropOperation(rawValue: UInt(result.rawValue)) ?? .cancel
        let source = interaction
        if let source { source.delegate?.dragInteraction?(source, session: self, willEndWith: final) }
        if let target {
            if result.performs {
                target.delegate?.dropInteraction?(target, performDrop: dropSession)
            } else {
                target.delegate?.dropInteraction?(target, sessionDidExit: dropSession)
            }
        }
        if let source { source.delegate?.dragInteraction?(source, session: self, didEndWith: final) }
        if let target, result.performs { target.delegate?.dropInteraction?(target, concludeDrop: dropSession) }
        for id in tracker.participants {
            guard let drop = targets[id] else { continue }
            drop.delegate?.dropInteraction?(drop, sessionDidEnd: dropSession)
        }
        if result.performs, let source { source.delegate?.dragInteraction?(source, sessionDidTransferItems: self) }
        return final
    }
}

/// The destinations' side of an in-process drag.
final class DropSessionObject: NSObject, UIDropSession {
    unowned let drag: DragSessionObject
    let progress = Progress(totalUnitCount: 0)
    var progressIndicatorStyle = UIDropSessionProgressIndicatorStyle.default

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
        let providers = items.map(\.itemProvider).filter { $0.canLoadObject(ofClass: aClass) }
        let overall = Progress(totalUnitCount: Int64(providers.count))
        let results = LoadResults(count: providers.count)
        let group = DispatchGroup()
        for (index, provider) in providers.enumerated() {
            group.enter()
            let child = provider.loadObject(ofClass: aClass) { object, _ in
                results.set(object, at: index)
                group.leave()
            }
            overall.addChild(child, withPendingUnitCount: 1)
        }
        group.notify(queue: .main) { completion(results.objects) }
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

    init(count: Int) { slots = Array(repeating: nil, count: count) }

    func set(_ object: (any NSItemProviderReading)?, at index: Int) {
        lock.lock()
        slots[index] = object
        lock.unlock()
    }

    var objects: [any NSItemProviderReading] {
        lock.lock()
        defer { lock.unlock() }
        return slots.compactMap { $0 }
    }
}
