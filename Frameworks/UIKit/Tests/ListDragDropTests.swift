import Foundation
import UIKit
import UniformTypeIdentifiers
import QuartzCore

// Drags that touches start, and the drag and drop of table rows and collection view items. The expected order of the
// lists' delegate calls is what Mac Catalyst 27.0 does when the public delegate methods of the interactions its lists
// install are called with sessions of our own.

/// Lets animations finish.
private func settle(_ time: TimeInterval = 0.5) { RunLoop.main.run(until: Date(timeIntervalSinceNow: time)) }

private func textItem(_ text: String) -> UIDragItem {
    let item = UIDragItem(itemProvider: NSItemProvider(object: text as NSString))
    item.localObject = text
    return item
}

private func places(_ paths: [IndexPath]) -> [Int] { paths.map { $0[1] } }

/// Holds a finger still until what is under it lifts.
private func lift(_ window: UIWindow, _ x: CGFloat, _ y: CGFloat, at time: TimeInterval) -> Finger {
    let finger = Finger(window, x, y, at: time)
    UIApplication.shared._compatAdvanceTime(to: time + 0.6)
    return finger
}

private final class Dragged: NSObject, UIDragInteractionDelegate, UIDropInteractionDelegate {
    var log: [String] = []
    var gives = true
    func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: any UIDragSession) -> [UIDragItem] {
        log.append("items")
        return gives ? [textItem("one")] : []
    }
    func dragInteraction(_ interaction: UIDragInteraction, previewForLifting item: UIDragItem, session: any UIDragSession) -> UITargetedDragPreview? {
        log.append("preview")
        return UITargetedDragPreview(view: interaction.view!)
    }
    func dragInteraction(_ interaction: UIDragInteraction, willAnimateLiftWith animator: any UIDragAnimating, session: any UIDragSession) {
        log.append("lift")
        animator.addCompletion { self.log.append($0 == .end ? "lifted" : "let go") }
    }
    func dragInteraction(_ interaction: UIDragInteraction, sessionWillBegin session: any UIDragSession) { log.append("begin") }
    func dragInteraction(_ interaction: UIDragInteraction, sessionDidMove session: any UIDragSession) { log.append("move") }
    func dragInteraction(_ interaction: UIDragInteraction, session: any UIDragSession, willEndWith operation: UIDropOperation) { log.append("will end \(operation.rawValue)") }
    func dragInteraction(_ interaction: UIDragInteraction, session: any UIDragSession, didEndWith operation: UIDropOperation) { log.append("did end \(operation.rawValue)") }
    func dragInteraction(_ interaction: UIDragInteraction, item: UIDragItem, willAnimateCancelWith animator: any UIDragAnimating) { log.append("cancelling") }
    func dragInteraction(_ interaction: UIDragInteraction, itemsForAddingTo session: any UIDragSession, withTouchAt point: CGPoint) -> [UIDragItem] {
        log.append("add")
        return [textItem("two")]
    }
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnter session: any UIDropSession) { log.append("enter") }
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidExit session: any UIDropSession) { log.append("exit") }
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: any UIDropSession) -> UIDropProposal { UIDropProposal(operation: .copy) }
    func dropInteraction(_ interaction: UIDropInteraction, performDrop session: any UIDropSession) {
        log.append("perform \(session.items.compactMap { $0.localObject as? String }.joined(separator: "+"))")
    }
    func dropInteraction(_ interaction: UIDropInteraction, item: UIDragItem, willAnimateDropWith animator: any UIDragAnimating) {
        log.append("dropping")
        animator.addCompletion { _ in self.log.append("dropped") }
    }
    func dropInteraction(_ interaction: UIDropInteraction, concludeDrop session: any UIDropSession) { log.append("conclude") }
}

func runTouchDragTests() {
    let (window, view) = makeWindow()
    let source = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), target = UIView(frame: CGRect(x: 150, y: 150, width: 100, height: 100))
    view.addSubview(source)
    view.addSubview(target)
    let from = Dragged(), to = Dragged()
    let drag = UIDragInteraction(delegate: from)
    drag.isEnabled = true
    source.addInteraction(drag)
    target.addInteraction(UIDropInteraction(delegate: to))

    // Too short a touch lifts nothing.
    let short = Finger(window, 50, 50, at: 1000)
    UIApplication.shared._compatAdvanceTime(to: 1000.2)
    short.up(at: 1000.25)
    check(from.log.isEmpty, "a tap lifts nothing: \(from.log)")
    // Nor does one that moves away first.
    let quick = Finger(window, 50, 50, at: 1010)
    quick.move(50, 90, at: 1010.1)
    UIApplication.shared._compatAdvanceTime(to: 1011)
    quick.up(at: 1011.1)
    check(from.log.isEmpty, "nor a touch that moves at once: \(from.log)")

    // Held and let go where it was.
    lift(window, 50, 50, at: 1020).up(at: 1021)
    check(from.log == ["items", "preview", "lift", "let go"], "a touch let go puts the items back: \(from.log)")

    // Held, moved and dropped.
    from.log = []
    let finger = lift(window, 50, 50, at: 1030)
    check(from.log == ["items", "preview", "lift"], "a touch held still lifts the items: \(from.log)")
    let before = window.subviews.count
    finger.move(70, 70, at: 1031)
    check(Array(from.log.prefix(5)) == ["items", "preview", "lift", "lifted", "begin"], "moving it begins the drag: \(from.log)")
    finger.move(200, 200, at: 1031.1)
    check(to.log == ["enter"], "a view under the finger is told: \(to.log)")
    finger.move(20, 200, at: 1031.2)
    check(to.log == ["enter", "exit"], "and that it left: \(to.log)")
    finger.move(200, 200, at: 1031.3)
    // A tap of another finger adds an item.
    let second = Finger(window, 20, 20, at: 1031.4)
    second.up(at: 1031.45)
    check(from.log.filter { $0 == "add" }.count == 1, "a tap on the source adds to the drag: \(from.log)")
    from.log = []
    to.log = []
    finger.up(at: 1032)
    check(to.log.first == "perform one+two" && from.log.last == "will end 2", "lifting the finger drops the items: \(to.log) \(from.log)")
    settle()
    check(to.log.last == "conclude" && to.log.filter { $0 == "dropped" }.count == 2 && from.log.suffix(2) == ["will end 2", "did end 2"], "and the drop concludes after its animations: \(to.log) \(from.log)")
    check(window.subviews.count <= before, "no preview stays on the screen")

    // Dropped where nothing takes it.
    from.log = []
    let away = lift(window, 50, 50, at: 1040)
    away.move(50, 200, at: 1041)
    away.move(50, 210, at: 1041.1)
    from.log = []
    away.up(at: 1042)
    settle()
    check(from.log.suffix(3) == ["will end 0", "cancelling", "did end 0"], "items nothing takes go back: \(from.log)")

    // A cancelled touch calls the drag off.
    let lost = lift(window, 50, 50, at: 1050)
    lost.move(200, 200, at: 1051)
    from.log = []
    to.log = []
    lost.cancel(at: 1052)
    settle()
    check(from.log.last == "did end 0" && !to.log.contains { $0.hasPrefix("perform") }, "a cancelled touch drops nothing: \(from.log) \(to.log)")

    from.log = []
    from.gives = false
    let none = lift(window, 50, 50, at: 1060)
    none.move(200, 200, at: 1061)
    none.up(at: 1062)
    check(from.log == ["items"], "no items, no drag: \(from.log)")
    from.gives = true
    from.log = []
    drag.isEnabled = false
    lift(window, 50, 50, at: 1070).up(at: 1071)
    check(from.log.isEmpty, "nor from an interaction that is turned off")
    window.isHidden = true
}

// MARK: Lists

/// How far down each row of a table is drawn from its place.
private func gaps(_ table: UITableView) -> [CGFloat] {
    let rowCount = table.numberOfRows(inSection: 0)
    return (0..<rowCount).map { row in
        let moved = table.cellForRow(at: [0, row])?.layer.animation(forKey: "dropGap") as? CABasicAnimation
        return (moved?.toValue as? NSValue)?.cgPointValue.y ?? 0
    }
}

/// The rows of one section, with a log of what the list asks for.
private final class Rows: NSObject, UITableViewDataSource, UITableViewDelegate, UITableViewDragDelegate, UITableViewDropDelegate,
                          UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDragDelegate, UICollectionViewDropDelegate {
    var rows = ["a", "b", "c", "d"]
    var log: [String] = []
    var proposal: UIDropOperation = .move
    var intent = 1
    var performRow: (any UITableViewDropCoordinator) -> Void = { _ in }
    var performItem: (any UICollectionViewDropCoordinator) -> Void = { _ in }
    private func path(_ path: IndexPath?) -> String { path.map { "\($0[1])" } ?? "nil" }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { rows.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath)
        cell.accessibilityLabel = rows[indexPath[1]]
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { log.append("select \(path(indexPath))") }
    func tableView(_ tableView: UITableView, itemsForBeginning session: any UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        log.append("items \(path(indexPath)) \(tableView.hasActiveDrag)")
        return [textItem(rows[indexPath[1]])]
    }
    func tableView(_ tableView: UITableView, itemsForAddingTo session: any UIDragSession, at indexPath: IndexPath, point: CGPoint) -> [UIDragItem] {
        log.append("add \(path(indexPath))")
        return [textItem(rows[indexPath[1]])]
    }
    func tableView(_ tableView: UITableView, dragSessionWillBegin session: any UIDragSession) { log.append("drag begins \(tableView.hasActiveDrag)") }
    func tableView(_ tableView: UITableView, dragSessionDidEnd session: any UIDragSession) { log.append("drag ended \(tableView.hasActiveDrag)") }
    func tableView(_ tableView: UITableView, canHandle session: any UIDropSession) -> Bool { log.append("can handle"); return true }
    func tableView(_ tableView: UITableView, dropSessionDidEnter session: any UIDropSession) { log.append("enter \(tableView.hasActiveDrop)") }
    func tableView(_ tableView: UITableView, dropSessionDidExit session: any UIDropSession) { log.append("exit") }
    func tableView(_ tableView: UITableView, dropSessionDidEnd session: any UIDropSession) { log.append("drop ended \(tableView.hasActiveDrop)") }
    func tableView(_ tableView: UITableView, dropSessionDidUpdate session: any UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UITableViewDropProposal {
        log.append("over \(path(destinationIndexPath))")
        return UITableViewDropProposal(operation: proposal, intent: .init(rawValue: intent)!)
    }
    func tableView(_ tableView: UITableView, performDropWith coordinator: any UITableViewDropCoordinator) {
        log.append("perform \(path(coordinator.destinationIndexPath)) from \(coordinator.items.map { path($0.sourceIndexPath) })")
        performRow(coordinator)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { rows.count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath)
        cell.accessibilityLabel = rows[indexPath[1]]
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: any UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        log.append("items \(path(indexPath)) \(collectionView.hasActiveDrag)")
        return [textItem(rows[indexPath[1]])]
    }
    func collectionView(_ collectionView: UICollectionView, dragSessionWillBegin session: any UIDragSession) { log.append("drag begins \(collectionView.hasActiveDrag)") }
    func collectionView(_ collectionView: UICollectionView, dragSessionDidEnd session: any UIDragSession) { log.append("drag ended \(collectionView.hasActiveDrag)") }
    func collectionView(_ collectionView: UICollectionView, canHandle session: any UIDropSession) -> Bool { log.append("can handle"); return true }
    func collectionView(_ collectionView: UICollectionView, dropSessionDidEnter session: any UIDropSession) { log.append("enter \(collectionView.hasActiveDrop)") }
    func collectionView(_ collectionView: UICollectionView, dropSessionDidEnd session: any UIDropSession) { log.append("drop ended \(collectionView.hasActiveDrop)") }
    func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: any UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
        log.append("over \(path(destinationIndexPath))")
        return UICollectionViewDropProposal(operation: proposal, intent: .init(rawValue: intent)!)
    }
    func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: any UICollectionViewDropCoordinator) {
        log.append("perform \(path(coordinator.destinationIndexPath)) from \(coordinator.items.map { path($0.sourceIndexPath) })")
        performItem(coordinator)
    }
    /// The log, without a repeated line for each update over one place.
    var steps: [String] { log.enumerated().filter { $0.offset == 0 || log[$0.offset - 1] != $0.element }.map(\.element) }
}

private final class DraggedRow: UITableViewCell {
    var states: [Int] = []
    override func dragStateDidChange(_ dragState: UITableViewCell.DragState) { states.append(dragState.rawValue) }
}

private final class DraggedItem: UICollectionViewCell {
    var states: [Int] = []
    override func dragStateDidChange(_ dragState: UICollectionViewCell.DragState) { states.append(dragState.rawValue) }
}

private func makeTable(_ rows: Rows, in window: UIWindow, y: CGFloat = 0) -> UITableView {
    let table = UITableView(frame: CGRect(x: 0, y: y, width: 300, height: 200), style: .plain)
    table.contentInsetAdjustmentBehavior = .never
    table.rowHeight = 40
    table.register(DraggedRow.self, forCellReuseIdentifier: "c")
    table.dataSource = rows
    table.delegate = rows
    window.addSubview(table)
    table.layoutIfNeeded()
    return table
}

private func makeCollection(_ rows: Rows, in window: UIWindow) -> UICollectionView {
    let layout = UICollectionViewFlowLayout()
    layout.itemSize = CGSize(width: 300, height: 40)
    layout.minimumLineSpacing = 0
    let view = UICollectionView(frame: CGRect(x: 0, y: 0, width: 300, height: 200), collectionViewLayout: layout)
    view.contentInsetAdjustmentBehavior = .never
    view.register(DraggedItem.self, forCellWithReuseIdentifier: "c")
    view.dataSource = rows
    view.delegate = rows
    window.addSubview(view)
    view.layoutIfNeeded()
    return view
}

func runListDragTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    let rows = Rows()
    let table = makeTable(rows, in: window)
    func kinds(_ view: UIView) -> [Bool] { [view.interactions.contains { $0 is UIDragInteraction }, view.interactions.contains { $0 is UIDropInteraction }] }
    check(kinds(table) == [false, false] && table.dragInteractionEnabled, "a table has no drag or drop interaction at first")
    table.dragDelegate = rows
    check(kinds(table) == [true, false], "a drag delegate brings one")
    table.dropDelegate = rows
    check(kinds(table) == [true, true], "and a drop delegate the other")
    let drag = table.interactions.lazy.compactMap { $0 as? UIDragInteraction }.first
    table.dragInteractionEnabled = false
    check(drag?.isEnabled == false && kinds(table) == [true, true], "turning dragging off turns the interaction off")
    table.dragInteractionEnabled = true
    check(drag?.isEnabled == true, "and on again")

    let cell = table.cellForRow(at: IndexPath(row: 1, section: 0)) as? DraggedRow
    let finger = lift(window, 100, 60, at: 1100)
    check(rows.log == ["items 1 false"] && cell?.states == [1], "a held row lifts: \(rows.log) \(cell?.states ?? [])")
    if let cell { check(cell.configurationState.cellDragState == .lifting, "as its configuration state says") }
    finger.move(100, 70, at: 1101)
    check(rows.log.dropFirst().first == "drag begins true" && cell?.states == [1, 2] && table.hasActiveDrag, "and is dragged: \(rows.log)")
    check(rows.steps.contains("can handle") == false || rows.log.last?.hasPrefix("over") == false, "a drop over the row itself is not asked for: \(rows.log)")
    if let cell { check(cell.configurationState.cellDragState == .dragging, "the state says that too") }
    /// Whether a list wants full-size previews, asked as the drag asks it.
    func keepsSize(_ view: UIView) -> Bool? {
        guard let drag = view.interactions.lazy.compactMap({ $0 as? UIDragInteraction }).first, let session = drag._compatActiveSession else { return nil }
        return drag.delegate?.dragInteraction?(drag, prefersFullSizePreviewsFor: session)
    }
    check(keepsSize(table) == true, "a dragged row keeps its full size")
    check(window.subviews.last?.bounds.width == 300 && window.subviews.last?.transform == .identity, "so its picture is as wide as the row: \(String(describing: window.subviews.last))")
    finger.up(at: 1102)
    settle()
    check(rows.log.contains("drag ended false") && cell?.states == [1, 2, 0] && !table.hasActiveDrag, "until it goes back: \(rows.log)")
    check(!rows.log.contains { $0.hasPrefix("select") }, "a drag selects nothing")

    table.dragDelegate = nil
    table.dropDelegate = nil
    check(kinds(table) == [false, false], "without delegates the interactions go")

    let view = makeCollection(rows, in: window)
    check(kinds(view) == [false, false], "a collection view has none either")
    view.dragDelegate = rows
    view.dropDelegate = rows
    check(kinds(view) == [true, true] && view.dragInteractionEnabled, "until it has delegates")
    rows.log = []
    let item = view.cellForItem(at: IndexPath(item: 2, section: 0)) as? DraggedItem
    let other = lift(window, 100, 100, at: 1110)
    other.move(100, 110, at: 1111)
    check(rows.log.prefix(2) == ["items 2 false", "drag begins true"] && item?.states == [1, 2] && view.hasActiveDrag, "a collection view's item is dragged: \(rows.log)")
    check(rows.steps.contains("over 2"), "and asks about a drop on itself")
    if let item { check(item.configurationState.cellDragState == .dragging, "its configuration state says so") }
    check(keepsSize(view) == true && window.subviews.last?.transform == .identity, "and it keeps its full size")
    other.cancel(at: 1112)
    settle()
    check(rows.log.contains("drag ended false") && item?.states == [1, 2, 0], "until the drag is called off: \(rows.log)")
    window.isHidden = true
}

func runListDropTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    let rows = Rows()
    let table = makeTable(rows, in: window)
    table.dragDelegate = rows
    table.dropDelegate = rows
    // The usual way to move a row.
    rows.performRow = { coordinator in
        guard let to = coordinator.destinationIndexPath, let item = coordinator.items.first, let from = item.sourceIndexPath else { return }
        table.performBatchUpdates {
            rows.rows.insert(rows.rows.remove(at: from[1]), at: to[1])
            table.deleteRows(at: [from], with: .none)
            table.insertRows(at: [to], with: .none)
        }
        coordinator.drop(item.dragItem, toRowAt: to).addCompletion { rows.log.append("settled \($0 == .end)") }
    }
    let finger = lift(window, 100, 20, at: 1200)
    finger.move(100, 30, at: 1201)
    finger.move(100, 115, at: 1201.1)
    let entered = rows.log.drop { $0 != "can handle" }
    check(entered.prefix(2) == ["can handle", "enter true"] && table.hasActiveDrop, "the delegate is asked, then told: \(rows.log)")
    check(rows.log.last == "over 2", "and hears where the drop would go: \(rows.log)")
    check(gaps(table) == [80, -40, -40, 0], "the rows move to where the drop would have them: \(gaps(table))")
    check(table.cellForRow(at: [0, 1])?.frame.minY == 40, "in the picture only")
    rows.intent = 0
    finger.move(100, 114, at: 1201.2)
    check(gaps(table) == [0, 0, 0, 0], "but not for a drop that does not insert there: \(gaps(table))")
    rows.intent = 1
    finger.move(100, 115, at: 1201.3)
    finger.up(at: 1202)
    check(gaps(table) == [0, 0, 0, 0], "a drop closes the gap: \(gaps(table))")
    check(rows.log.contains("perform 2 from [\"0\"]") && rows.rows == ["b", "c", "a", "d"], "the row is moved: \(rows.log) \(rows.rows)")
    settle()
    table.layoutIfNeeded()
    check(rows.log.contains("settled true") && rows.log.contains("drop ended false") && rows.log.contains("drag ended false") && !table.hasActiveDrop, "and it all ends: \(rows.log)")
    check(table.cellForRow(at: IndexPath(row: 2, section: 0))?.accessibilityLabel == "a", "with the row in its new place")

    // A tap of a second finger adds a row, whatever else follows taps there.
    final class Taps: NSObject {
        var count = 0
        @objc func tapped() { count += 1 }
    }
    let taps = Taps()
    let first = table.cellForRow(at: IndexPath(row: 0, section: 0))
    let tap = UITapGestureRecognizer(target: taps, action: #selector(Taps.tapped))
    first?.contentView.addGestureRecognizer(tap)
    let moveRow = rows.performRow
    var kept: (any UITableViewDropCoordinator)?
    rows.performRow = { kept = $0 }
    rows.log = []
    let leading = lift(window, 100, 140, at: 1205)
    leading.move(100, 130, at: 1206)
    let adding = Finger(window, 100, 20, at: 1206.1)
    adding.up(at: 1206.15)
    check(rows.log.contains("add 0") && table.hasActiveDrag, "a tap on a cell that takes taps adds its row: \(rows.log)")
    leading.move(100, 60, at: 1206.2)
    leading.up(at: 1207)
    check(rows.log.contains { $0.hasPrefix("perform 1 from [\"3\", \"0\"]") }, "and the drag goes on to its drop: \(rows.log)")
    settle()
    first?.contentView.removeGestureRecognizer(tap)

    // A program may keep the coordinator, as while data loads.
    if let session = kept?.session {
        check(session.items.count == 2 && session.items.first?.localObject as? String == "d" && session.localDragSession?.items.count == 2, "a drop session has its items after the drop")
        check(session.canLoadObjects(ofClass: NSString.self) && session.hasItemsConforming(toTypeIdentifiers: [UTType.utf8PlainText.identifier]) && session.allowsMoveOperation, "and says what they are")
        check(session.location(in: table) == CGPoint(x: 100, y: 60), "and where they were dropped: \(session.location(in: table))")
        var loaded: [String] = []
        _ = session.loadObjects(ofClass: NSString.self) { loaded = $0.compactMap { $0 as? String } }
        settle(0.2)
        check(loaded == ["d", "b"], "and loads them: \(loaded)")
    } else { check(false, "the coordinator is kept") }
    weak var ended = kept?.session
    weak var drag = kept?.session.localDragSession
    kept = nil
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    check(ended == nil && drag == nil, "the sessions go with it")
    rows.performRow = moveRow

    // A drop the delegate refuses performs nothing.
    rows.log = []
    rows.proposal = .forbidden
    let refused = lift(window, 100, 20, at: 1210)
    refused.move(100, 100, at: 1211)
    refused.up(at: 1212)
    settle()
    check(!rows.log.contains { $0.hasPrefix("perform") } && rows.log.contains("drag ended false") && table.numberOfRows(inSection: 0) == 4, "a forbidden drop: \(rows.log)")
    rows.proposal = .move
    table.removeFromSuperview()

    let view = makeCollection(rows, in: window)
    view.dragDelegate = rows
    view.dropDelegate = rows
    rows.rows = ["a", "b", "c", "d"]
    view.reloadData()
    view.layoutIfNeeded()
    rows.log = []
    rows.performItem = { coordinator in
        guard let to = coordinator.destinationIndexPath, let item = coordinator.items.first, let from = item.sourceIndexPath else { return }
        view.performBatchUpdates {
            rows.rows.insert(rows.rows.remove(at: from[1]), at: to[1])
            view.deleteItems(at: [from])
            view.insertItems(at: [to])
        }
        coordinator.drop(item.dragItem, toItemAt: to)
    }
    let other = lift(window, 100, 140, at: 1220)
    other.move(100, 60, at: 1221)
    check(rows.log.last == "over 1", "a collection view is asked about the item under the finger: \(rows.log)")
    other.move(100, 190, at: 1221.1)
    check(rows.log.last == "over nil", "and about none past the last: \(rows.log)")
    other.move(100, 60, at: 1221.2)
    other.up(at: 1222)
    settle()
    view.layoutIfNeeded()
    check(rows.log.contains("perform 1 from [\"3\"]") && rows.rows == ["a", "d", "b", "c"] && view.cellForItem(at: IndexPath(item: 1, section: 0))?.accessibilityLabel == "d",
          "its item is moved: \(rows.log) \(rows.rows)")
    window.isHidden = true
}

func runListPlaceholderTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    let outside = UIView(frame: CGRect(x: 0, y: 220, width: 300, height: 80))
    let given = Dragged()
    outside.addInteraction(UIDragInteraction(delegate: given))
    (outside.interactions.first as? UIDragInteraction)?.isEnabled = true
    window.addSubview(outside)
    let rows = Rows()
    rows.rows = ["a", "b", "c"]
    rows.proposal = .copy
    var time: TimeInterval = 1300
    /// Drops the outside item on the list, or two of them.
    func drop(two: Bool = false) {
        let finger = lift(window, 100, 250, at: time)
        finger.move(100, 240, at: time + 1)
        if two { Finger(window, 20, 250, at: time + 1.02).up(at: time + 1.05) }
        finger.move(100, 60, at: time + 1.1)
        finger.up(at: time + 1.2)
        settle()
        time += 10
    }

    let table = makeTable(rows, in: window)
    table.dropDelegate = rows
    var context: (any UITableViewDropPlaceholderContext)?
    var updates = 0
    rows.performRow = { coordinator in
        check(coordinator.items.first?.sourceIndexPath == nil, "an item from elsewhere has no source row")
        let placeholder = UITableViewDropPlaceholder(insertionIndexPath: IndexPath(row: 1, section: 0), reuseIdentifier: "c", rowHeight: 30)
        placeholder.cellUpdateHandler = { _ in updates += 1 }
        context = coordinator.drop(coordinator.items[0].dragItem, to: placeholder)
    }
    check(!table.hasUncommittedUpdates, "nothing waits at first")
    drop()
    table.layoutIfNeeded()
    let third = IndexPath(row: 2, section: 0)
    check(table.hasUncommittedUpdates && table.numberOfRows(inSection: 0) == 3 && updates == 1, "a placeholder is not a row, and waits")
    check(places(table.indexPathsForVisibleRows ?? []) == [0, 1, 2] && table.visibleCells.count == 3, "nor is it among the visible ones")
    check(table.rectForRow(at: IndexPath(row: 0, section: 0)).minY == 0 && table.rectForRow(at: third).minY == 110, "the rows below it make room: \(table.rectForRow(at: third))")
    // A row inserted above moves it along.
    rows.rows.insert("z", at: 0)
    table.insertRows(at: [IndexPath(row: 0, section: 0)], with: .none)
    var place: IndexPath?
    check(context?.commitInsertion { place = $0; rows.rows.insert("one", at: $0[1]) } == true && place == IndexPath(row: 2, section: 0), "the item comes in at its place now: \(String(describing: place))")
    table.layoutIfNeeded()
    check(!table.hasUncommittedUpdates && table.cellForRow(at: third)?.accessibilityLabel == "one" && table.rectForRow(at: IndexPath(row: 3, section: 0)).minY == 120, "as a row")
    check(context?.commitInsertion { _ in check(false, "a second commit updates nothing") } == false && context?.deletePlaceholder() == false, "and only once")
    drop()
    check(context?.deletePlaceholder() == true && !table.hasUncommittedUpdates && table.numberOfRows(inSection: 0) == 5, "a placeholder can be taken away")
    drop()
    table.reloadData()
    check(!table.hasUncommittedUpdates && context?.commitInsertion { _ in } == false, "and a reload does that")

    // Two at one place come in in their order, whichever is committed first.
    var contexts: [any UITableViewDropPlaceholderContext] = []
    rows.performRow = { coordinator in
        contexts = coordinator.items.map {
            coordinator.drop($0.dragItem, to: UITableViewDropPlaceholder(insertionIndexPath: IndexPath(row: 1, section: 0), reuseIdentifier: "c", rowHeight: 30))
        }
    }
    for (order, expected) in [([0, 1], [1, 2]), ([1, 0], [1, 1])] {
        rows.rows = ["a", "b", "c"]
        table.reloadData()
        drop(two: true)
        guard contexts.count == 2 else { check(false, "two items are dropped: \(contexts.count)"); break }
        var went: [Int] = []
        for index in order {
            check(contexts[index].commitInsertion { went.append($0[1]); rows.rows.insert("new \(index)", at: $0[1]) }, "a placeholder is committed")
            table.layoutIfNeeded()
        }
        let shown = (0..<5).map { table.cellForRow(at: IndexPath(row: $0, section: 0))?.accessibilityLabel }
        check(went == expected && rows.rows == ["a", "new 0", "new 1", "b", "c"] && shown == rows.rows, "two placeholders at one row, committed \(order): \(went) \(rows.rows) \(shown)")
    }
    table.removeFromSuperview()

    rows.rows = ["a", "b", "c"]
    let view = makeCollection(rows, in: window)
    view.dropDelegate = rows
    var waiting: (any UICollectionViewDropPlaceholderContext)?
    updates = 0
    rows.performItem = { coordinator in
        let placeholder = UICollectionViewDropPlaceholder(insertionIndexPath: IndexPath(item: 1, section: 0), reuseIdentifier: "c")
        placeholder.cellUpdateHandler = { _ in updates += 1 }
        waiting = coordinator.drop(coordinator.items[0].dragItem, to: placeholder)
    }
    drop()
    view.layoutIfNeeded()
    let last = IndexPath(item: 2, section: 0)
    check(view.hasUncommittedUpdates && view.numberOfItems(inSection: 0) == 4 && updates == 1, "a collection view counts its placeholder: \(view.numberOfItems(inSection: 0)) \(updates)")
    check(places(view.indexPathsForVisibleItems).sorted() == [0, 1, 2] && view.visibleCells.count == 3, "but does not show it as an item: \(view.indexPathsForVisibleItems)")
    check(view.cellForItem(at: last)?.frame.minY == 120 && view.cellForItem(at: last)?.accessibilityLabel == "c", "the items after it make room")
    check(view.presentationIndexPath(forDataSourceIndexPath: last) == IndexPath(item: 3, section: 0)
          && view.dataSourceIndexPath(forPresentationIndexPath: last) == IndexPath(item: 1, section: 0)
          && view.dataSourceIndexPath(forPresentationIndexPath: IndexPath(item: 1, section: 0)) == nil, "index paths are converted past it")
    waiting?.setNeedsCellUpdate()
    check(updates == 2, "its cell is updated when asked")
    check(waiting?.commitInsertion { rows.rows.insert("one", at: $0[1]) } == true, "its item comes in")
    view.layoutIfNeeded()
    check(!view.hasUncommittedUpdates && view.numberOfItems(inSection: 0) == 4 && view.cellForItem(at: IndexPath(item: 1, section: 0))?.accessibilityLabel == "one", "in its place")
    drop()
    check(waiting?.deletePlaceholder() == true && waiting?.deletePlaceholder() == false && view.numberOfItems(inSection: 0) == 4, "or it is taken away, once")

    var pending: [any UICollectionViewDropPlaceholderContext] = []
    rows.performItem = { coordinator in
        pending = coordinator.items.map {
            coordinator.drop($0.dragItem, to: UICollectionViewDropPlaceholder(insertionIndexPath: IndexPath(item: 1, section: 0), reuseIdentifier: "c"))
        }
    }
    for (order, expected) in [([0, 1], [1, 2]), ([1, 0], [1, 1])] {
        rows.rows = ["a", "b", "c"]
        view.reloadData()
        drop(two: true)
        guard pending.count == 2 else { check(false, "two items are dropped: \(pending.count)"); break }
        var went: [Int] = []
        for index in order {
            check(pending[index].commitInsertion { went.append($0[1]); rows.rows.insert("new \(index)", at: $0[1]) }, "a placeholder is committed")
            view.layoutIfNeeded()
        }
        let shown = (0..<5).map { view.cellForItem(at: IndexPath(item: $0, section: 0))?.accessibilityLabel }
        check(went == expected && rows.rows == ["a", "new 0", "new 1", "b", "c"] && shown == rows.rows, "two placeholders at one item, committed \(order): \(went) \(rows.rows) \(shown)")
    }
    window.isHidden = true
}

func runHeldAtEdgeTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    let rows = Rows()
    rows.rows = (0..<40).map { "r\($0)" }
    let table = makeTable(rows, in: window)
    table.dragDelegate = rows
    table.dropDelegate = rows
    func hold(from: TimeInterval, for time: TimeInterval) {
        for step in 1...Int(time * 20) { UIApplication.shared._compatAdvanceTime(to: from + Double(step) / 20) }
    }
    let finger = lift(window, 100, 100, at: 1400)
    finger.move(100, 120, at: 1401)
    hold(from: 1401, for: 0.5)
    check(table.contentOffset.y == 0, "a drag held in the middle scrolls nothing")
    finger.move(100, 196, at: 1402)
    hold(from: 1402, for: 0.5)
    let scrolled = table.contentOffset.y
    check(scrolled > 20, "a drag held at the bottom scrolls a table: \(scrolled)")
    let over = rows.log.last { $0.hasPrefix("over") }
    check(over != "over 4" && over != nil, "and the drop goes to the rows that come by: \(over ?? "")")
    finger.move(100, 4, at: 1403)
    hold(from: 1403, for: 3)
    check(table.contentOffset.y == 0, "held at the top it comes back, and stops there: \(table.contentOffset.y)")
    finger.cancel(at: 1407)
    hold(from: 1407, for: 0.5)
    check(table.contentOffset.y == 0, "a drag that ended scrolls nothing")
    settle()

    // A drag held still over a row that springs open.
    table.isSpringLoaded = true
    rows.log = []
    let still = lift(window, 100, 20, at: 1410)
    still.move(100, 100, at: 1411)
    check(!rows.log.contains("select 2"), "a row does not open at once")
    hold(from: 1411, for: 3)
    check(rows.log.filter { $0 == "select 2" }.count == 1, "a drag held still over a row opens it once: \(rows.steps)")
    still.cancel(at: 1415)
    settle()
    table.removeFromSuperview()

    // An item being moved.
    final class Moving: NSObject, UICollectionViewDataSource {
        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 40 }
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell { collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath) }
        func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool { true }
        func collectionView(_ collectionView: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {}
    }
    let moving = Moving()
    let view = makeCollection(rows, in: window)
    view.dataSource = moving
    view.reloadData()
    view.layoutIfNeeded()
    check(view.beginInteractiveMovementForItem(at: IndexPath(item: 1, section: 0)), "an item is moved")
    view.updateInteractiveMovementTargetPosition(CGPoint(x: 150, y: 195))
    hold(from: 1420, for: 0.5)
    check(view.contentOffset.y > 20, "held at the bottom it scrolls the view: \(view.contentOffset.y)")
    view.cancelInteractiveMovement()
    let ended = view.contentOffset.y
    hold(from: 1421, for: 0.5)
    check(view.contentOffset.y == ended, "until the move ends")
    view.removeFromSuperview()

    // A row being moved by its control.
    final class MovingRows: NSObject, UITableViewDataSource {
        var moved: [Int] = []
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 40 }
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: "c", for: indexPath)
            cell.showsReorderControl = true
            return cell
        }
        func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) { moved = [sourceIndexPath[1], destinationIndexPath[1]] }
    }
    let source = MovingRows()
    let list = makeTable(rows, in: window)
    list.dataSource = source
    list.reloadData()
    list.setEditing(true, animated: false)
    list.layoutIfNeeded()
    let hand = Finger(window, 270, 60, at: 1430)
    hand.move(270, 75, at: 1430.1)
    hand.move(270, 195, at: 1430.2)
    hold(from: 1430.2, for: 1)
    let far = list.contentOffset.y
    check(far > 20, "a row held at the bottom scrolls its table: \(far)")
    hand.up(at: 1432)
    check(source.moved.first == 1 && (source.moved.last ?? 0) > 5, "and lands among the rows that came by: \(source.moved)")
    window.isHidden = true
}

/// Data of a drop that takes long to load.
@MainActor func runDropProgressTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.windowLevel = .alert
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    final class Slow: NSObject, UIDragInteractionDelegate, UIDropInteractionDelegate {
        var style = UIDropSessionProgressIndicatorStyle.default
        var loading: Progress?
        var release: (() -> Void)?
        var loaded: [String]?
        var answers = 0
        var twice = false
        func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: any UIDragSession) -> [UIDragItem] {
            let provider = NSItemProvider()
            provider.registerDataRepresentation(forTypeIdentifier: UTType.utf8PlainText.identifier, visibility: .all) { completion in
                if self.twice {
                    completion(Data("one".utf8), nil)
                    completion(Data("two".utf8), nil)
                    return nil
                }
                self.release = { completion(Data("slow".utf8), nil) }
                return Progress(totalUnitCount: 10)
            }
            return [UIDragItem(itemProvider: provider)]
        }
        func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: any UIDropSession) -> UIDropProposal { UIDropProposal(operation: .copy) }
        func dropInteraction(_ interaction: UIDropInteraction, performDrop session: any UIDropSession) {
            session.progressIndicatorStyle = style
            loading = session.loadObjects(ofClass: NSString.self) {
                self.answers += 1
                self.loaded = $0.compactMap { $0 as? String }
            }
        }
    }
    let slow = Slow(), source = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), target = UIView(frame: CGRect(x: 150, y: 150, width: 100, height: 100))
    let drag = UIDragInteraction(delegate: slow)
    drag.isEnabled = true
    source.addInteraction(drag)
    target.addInteraction(UIDropInteraction(delegate: slow))
    window.addSubview(source)
    window.addSubview(target)
    var time: TimeInterval = 110_000
    func bars() -> [UIView] { window.subviews.flatMap(\.subviews).filter { $0 is UIProgressView } }
    func drop() {
        time += 10
        slow.loaded = nil
        let finger = lift(window, 50, 50, at: time)
        finger.move(70, 70, at: time + 1)
        finger.move(200, 200, at: time + 1.1)
        finger.up(at: time + 2)
    }
    drop()
    check(slow.loading != nil && bars().isEmpty, "nothing shows at first")
    settle(0.8)
    check(bars().count == 1, "data that takes long to load shows its progress")
    slow.release?()
    settle()
    check(slow.loaded == ["slow"] && bars().isEmpty, "until it is there: \(slow.loaded ?? [])")
    drop()
    settle(0.8)
    let cancel = bars().first?.superview?.subviews.compactMap { $0 as? UIButton }.first
    cancel?.sendActions(for: .primaryActionTriggered)
    check(slow.loading?.isCancelled == true && bars().isEmpty, "the user can call it off")
    slow.release?()
    settle()
    slow.style = .none
    drop()
    settle(0.8)
    check(slow.loading?.isFinished == false && bars().isEmpty, "a program can show its own instead")
    slow.release?()
    settle(0.2)
    // A provider whose loader answers twice has NSItemProvider call a load's handler twice (macOS 27.0.1); the
    // session takes the first answer and calls its block once.
    slow.twice = true
    slow.answers = 0
    drop()
    settle()
    check(slow.answers == 1 && slow.loaded == ["one"], "a provider that answers twice is heard once: \(slow.answers) \(slow.loaded ?? [])")
}
