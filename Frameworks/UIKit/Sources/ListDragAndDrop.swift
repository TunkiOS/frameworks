import Foundation
import CoreGraphics
import UIKitPrivate

// What dragging a table's rows and a collection view's items have in common: the drag and drop interactions the view
// has while it has a delegate for them, what they ask it, and what happens to each dropped item.
//
// The order of the delegate's calls, and what the view says of itself in each, was observed on Mac Catalyst 27.0 by
// calling the public delegate methods of the interactions the system's views install, with sessions of our own; pinned
// by runListDragTests and runListDropTests.

/// A view whose rows or items are dragged and dropped on.
protocol DragDropList: UIScrollView {
    /// The row or item at a point.
    func dragPath(at point: CGPoint) -> RowPath?
    func dragCell(_ path: RowPath) -> UIView?
    /// Shows a cell as lifted (1), dragged (2) or neither (0).
    func setDragState(_ state: Int, at path: RowPath)
    /// Shows every cell as not dragged.
    func endDragStates()

    func dragItems(for session: any UIDragSession, at path: RowPath) -> [UIDragItem]
    func dragItems(adding session: any UIDragSession, at path: RowPath, point: CGPoint) -> [UIDragItem]
    func dragPreviewParameters(at path: RowPath) -> UIDragPreviewParameters?
    func dragBegins(_ session: any UIDragSession)
    func dragEnds(_ session: any UIDragSession)
    func dragAllowsMove(_ session: any UIDragSession) -> Bool
    func dragIsRestricted(_ session: any UIDragSession) -> Bool

    func dropIsTaken(_ session: any UIDropSession) -> Bool
    func dropEnters(_ session: any UIDropSession)
    func dropExits(_ session: any UIDropSession)
    func dropEnds(_ session: any UIDropSession)
    /// The row or item a drop at a point is reported over.
    func dropDestination(at point: CGPoint, source: RowPath?) -> RowPath?
    /// Whether the delegate is not asked about a drop over the dragged row itself, which is forbidden.
    var refusesDropOverSource: Bool { get }
    /// What the delegate proposes over a row or item; nil when it does not say.
    func dropProposal(_ session: any UIDropSession, over path: RowPath?) -> UIDropProposal?
    /// How far to draw each cell from its place for a proposal over a row or item: none but for one that inserts there.
    func dropOffsets(for proposal: UIDropProposal, over path: RowPath?, source: RowPath?) -> [(cell: UIView, by: CGPoint)]
    /// A proposal of the view's own kind.
    func plainProposal(_ operation: UIDropOperation) -> UIDropProposal
    /// Has the delegate take the items.
    func performDrop(_ drop: ListDrop, at point: CGPoint)
}

/// The drag and drop interactions of one list, and the session each is in.
final class ListDragController: NSObject {
    private weak var list: (any DragDropList)?
    private(set) var drag: UIDragInteraction?
    private(set) var drop: UIDropInteraction?
    private(set) var isDragging = false
    private(set) var isDropping = false
    /// The items dragged from the list, with the rows they are from, while those are there.
    private var sources: [(item: UIDragItem, path: RowPath?)] = []
    /// Whether the delegate takes the drop session over the list.
    private var takesDrop = false
    private var proposal: UIDropProposal?
    /// The drop being performed, until its animations are over.
    private var performed: ListDrop?
    /// The room made for a drop.
    private let gap = ListDropGap()

    init(_ list: any DragDropList) {
        self.list = list
        super.init()
    }

    /// Adds the drag interaction, or takes it away.
    ///
    /// QUIRK: a list has a drag interaction only while it has a drag delegate, and a drop interaction only while it has
    /// a drop delegate; with dragging turned off the drag interaction stays, turned off. Observed by reading the
    /// interactions of new tables and collection views on Mac Catalyst 27.0, pinned by runListDragTests.
    func setDrags(_ drags: Bool, enabled: Bool) {
        if drags, drag == nil {
            let made = UIDragInteraction(delegate: self)
            drag = made
            list?.addInteraction(made)
        } else if !drags, let old = drag {
            drag = nil
            list?.removeInteraction(old)
        }
        drag?.isEnabled = enabled
    }

    /// Adds the drop interaction, or takes it away.
    func setDrops(_ drops: Bool) {
        if drops, drop == nil {
            let made = UIDropInteraction(delegate: self)
            drop = made
            list?.addInteraction(made)
        } else if !drops, let old = drop {
            drop = nil
            list?.removeInteraction(old)
        }
    }

    /// The row an item was dragged from.
    func source(of item: UIDragItem) -> RowPath? { sources.first { $0.item === item }?.path }

    /// The first row of the list's own that a session drags.
    private func source(of session: any UIDropSession) -> RowPath? { session.items.lazy.compactMap { self.source(of: $0) }.first }

    /// The state to show a row's cell in.
    func state(of path: RowPath) -> Int { sources.contains { $0.path == path } ? (isDragging ? 2 : 1) : 0 }

    /// Follows the rows the items are from as the list's data changes. A drop that is being performed goes on saying
    /// where they were.
    func follow(_ map: [RowPath: RowPath]) {
        guard performed == nil else { return }
        for index in sources.indices { sources[index].path = sources[index].path.flatMap { map[$0] } }
    }

    private func forget() {
        sources = []
        list?.endDragStates()
    }
}

extension ListDragController: UIDragInteractionDelegate {
    func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: any UIDragSession) -> [UIDragItem] {
        guard let list, let path = list.dragPath(at: session.location(in: list)) else { return [] }
        let items = list.dragItems(for: session, at: path)
        sources = items.map { ($0, path) }
        return items
    }

    func dragInteraction(_ interaction: UIDragInteraction, itemsForAddingTo session: any UIDragSession, withTouchAt point: CGPoint) -> [UIDragItem] {
        guard let list, let path = list.dragPath(at: point) else { return [] }
        let items = list.dragItems(adding: session, at: path, point: point)
        guard isDragging else { return items }
        sources += items.map { ($0, path) }
        if !items.isEmpty { list.setDragState(2, at: path) }
        return items
    }

    func dragInteraction(_ interaction: UIDragInteraction, previewForLifting item: UIDragItem, session: any UIDragSession) -> UITargetedDragPreview? {
        guard let list, let path = source(of: item) ?? list.dragPath(at: session.location(in: list)), let cell = list.dragCell(path), cell.window != nil else { return nil }
        if !isDragging { list.setDragState(1, at: path) }
        return UITargetedDragPreview(view: cell, parameters: list.dragPreviewParameters(at: path) ?? UIDragPreviewParameters())
    }

    func dragInteraction(_ interaction: UIDragInteraction, willAnimateLiftWith animator: any UIDragAnimating, session: any UIDragSession) {
        animator.addCompletion { [weak self] position in
            // Let go before it moved.
            if position == .start { self?.forget() }
        }
    }

    func dragInteraction(_ interaction: UIDragInteraction, sessionWillBegin session: any UIDragSession) {
        guard let list else { return }
        isDragging = true
        list.dragBegins(session)
        for path in Set(sources.compactMap(\.path)) { list.setDragState(2, at: path) }
    }

    func dragInteraction(_ interaction: UIDragInteraction, sessionAllowsMoveOperation session: any UIDragSession) -> Bool { list?.dragAllowsMove(session) ?? true }

    func dragInteraction(_ interaction: UIDragInteraction, sessionIsRestrictedToDraggingApplication session: any UIDragSession) -> Bool {
        list?.dragIsRestricted(session) ?? false
    }

    /// QUIRK: rows and items keep their full size; observed as the rest of this file, pinned by runListDragTests.
    func dragInteraction(_ interaction: UIDragInteraction, prefersFullSizePreviewsFor session: any UIDragSession) -> Bool { true }

    func dragInteraction(_ interaction: UIDragInteraction, previewForCancelling item: UIDragItem, withDefault defaultPreview: UITargetedDragPreview) -> UITargetedDragPreview? {
        // The row may have scrolled away, or gone.
        guard let list, let path = source(of: item), let cell = list.dragCell(path), cell.window != nil else { return nil }
        return UITargetedDragPreview(view: cell, parameters: defaultPreview.parameters)
    }

    func dragInteraction(_ interaction: UIDragInteraction, session: any UIDragSession, didEndWith operation: UIDropOperation) {
        isDragging = false
        list?.dragEnds(session)
        forget()
    }
}

extension ListDragController: UIDropInteractionDelegate {
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnter session: any UIDropSession) {
        guard let list else { return }
        // QUIRK: the drop delegate is asked whether it takes the session as the drag comes over the list, and asked for
        // a proposal at once; the interaction itself takes part whatever the answer. Observed as above.
        takesDrop = list.dropIsTaken(session)
        guard takesDrop else { return }
        isDropping = true
        list.dropEnters(session)
        _ = propose(session)
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: any UIDropSession) -> UIDropProposal { propose(session) }

    private func propose(_ session: any UIDropSession) -> UIDropProposal {
        guard let list else { return UIDropProposal(operation: .cancel) }
        guard takesDrop else { return list.plainProposal(.cancel) }
        let point = session.location(in: list), source = source(of: session)
        // QUIRK: a table forbids a drop on the row being dragged without asking the delegate; a collection view asks.
        if list.refusesDropOverSource, source != nil, let over = list.dragPath(at: point), sources.contains(where: { $0.path == over }) {
            proposal = nil
            gap.show([])
            return list.plainProposal(.forbidden)
        }
        // QUIRK: where the delegate proposes nothing, items from elsewhere are copied and the list's own go back.
        let path = list.dropDestination(at: point, source: source)
        let made = list.dropProposal(session, over: path) ?? list.plainProposal(source == nil ? .copy : .cancel)
        proposal = made
        gap.show(made.operation == .copy || made.operation == .move ? list.dropOffsets(for: made, over: path, source: source) : [])
        return made
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidExit session: any UIDropSession) {
        guard takesDrop else { return }
        isDropping = false
        proposal = nil
        gap.show([])
        list?.dropExits(session)
    }

    func dropInteraction(_ interaction: UIDropInteraction, performDrop session: any UIDropSession) {
        guard let list, takesDrop, let proposal else { return }
        gap.show([])
        let drop = ListDrop(session: session, proposal: proposal, controller: self, source: source(of: session))
        performed = drop
        list.performDrop(drop, at: session.location(in: list))
    }

    func dropInteraction(_ interaction: UIDropInteraction, previewForDropping item: UIDragItem, withDefault defaultPreview: UITargetedDragPreview) -> UITargetedDragPreview? {
        guard let settling = performed?.settling(item) else { return defaultPreview }
        list?.layoutIfNeeded()
        return settling.target(defaultPreview)
    }

    func dropInteraction(_ interaction: UIDropInteraction, item: UIDragItem, willAnimateDropWith animator: any UIDragAnimating) {
        guard let settling = performed?.settling(item) else { return }
        animator.addAnimations { settling.animator.animate() }
        animator.addCompletion { settling.animator.finish(at: $0) }
    }

    func dropInteraction(_ interaction: UIDropInteraction, concludeDrop session: any UIDropSession) {
        // An item with no preview has nothing to wait for.
        let drop = performed
        performed = nil
        drop?.finish()
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnd session: any UIDropSession) {
        guard takesDrop else { return }
        takesDrop = false
        isDropping = false
        proposal = nil
        gap.show([])
        list?.dropEnds(session)
    }
}

/// A drop on a list as it is performed: the items, and where the delegate sends each.
final class ListDrop {
    /// Where one item goes, and what goes along with it.
    struct Settling {
        let item: UIDragItem
        /// The preview that shows it there, made of the one it has now; nil where nothing shows it.
        let target: (UITargetedDragPreview) -> UITargetedDragPreview?
        let animator: DragAnimator
    }

    let session: any UIDropSession
    let proposal: UIDropProposal
    /// The first of the list's own rows in the session.
    let source: RowPath?
    private weak var controller: ListDragController?
    private var settlings: [Settling] = []

    init(session: any UIDropSession, proposal: UIDropProposal, controller: ListDragController, source: RowPath?) {
        self.session = session
        self.proposal = proposal
        self.controller = controller
        self.source = source
    }

    func source(of item: UIDragItem) -> RowPath? { controller?.source(of: item) }

    /// The size of an item's preview, zero when it has none.
    func previewSize(of item: UIDragItem) -> CGSize { (session as? DropSessionObject)?.drag.previews.size(of: item) ?? .zero }

    /// Sends an item somewhere. A later place takes the place of an earlier one.
    func settle<Animator: DragAnimator>(_ item: UIDragItem, with animator: Animator, target: @escaping (UITargetedDragPreview) -> UITargetedDragPreview?) -> Animator {
        settlings.removeAll { $0.item === item }
        settlings.append(Settling(item: item, target: target, animator: animator))
        return animator
    }

    /// Sends an item to a cell, asked for when it is about to go there, or to a part of one.
    func settle(_ item: UIDragItem, on cell: @escaping () -> UIView?, rect: CGRect? = nil, parameters: @escaping () -> UIDragPreviewParameters?) -> DragAnimator {
        settle(item, with: DragAnimator()) { standard in
            guard let cell = cell(), cell.window != nil else { return nil }
            guard let rect else { return UITargetedDragPreview(view: cell, parameters: parameters() ?? UIDragPreviewParameters()) }
            let size = standard.size
            let scale = CGAffineTransform(scaleX: size.width > 0 ? rect.width / size.width : 1, y: size.height > 0 ? rect.height / size.height : 1)
            return standard.retargetedPreview(with: UIDragPreviewTarget(container: cell, center: CGPoint(x: rect.midX, y: rect.midY), transform: scale))
        }
    }

    func settling(_ item: UIDragItem) -> Settling? { settlings.first { $0.item === item } }

    /// Makes the changes and runs the completions that no preview's animation did.
    func finish() {
        for settling in settlings {
            settling.animator.animate()
            settling.animator.finish(at: .end)
        }
    }
}
