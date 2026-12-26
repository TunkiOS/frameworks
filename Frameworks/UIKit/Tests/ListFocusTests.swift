import Foundation
import UIKit

// Focus in tables and collection views. What cells answer and where a list sends focus were observed on Mac Catalyst
// 27.0. The system moves focus only in the program in front, so the moves, the delegate's calls and the keys are
// checked against the documentation.

private final class Rows: NSObject, UITableViewDataSource, UITableViewDelegate {
    var counts = [30]
    var log: [String] = []
    var contexts: [(IndexPath?, IndexPath?)] = []
    var views: [UIView?] = []
    var refuses = false
    func numberOfSections(in tableView: UITableView) -> Int { counts.count }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { counts[section] }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        tableView.dequeueReusableCell(withIdentifier: "row") ?? UITableViewCell(style: .default, reuseIdentifier: "row")
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 40 }
    func tableView(_ tableView: UITableView, shouldUpdateFocusIn context: UITableViewFocusUpdateContext) -> Bool {
        log.append("should")
        return !refuses
    }
    func tableView(_ tableView: UITableView, didUpdateFocusIn context: UITableViewFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {
        log.append("did")
        contexts.append((context.previouslyFocusedIndexPath, context.nextFocusedIndexPath))
        views.append(context.nextFocusedView)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { log.append("select \(indexPath.row)") }
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) { log.append("deselect \(indexPath.row)") }
    func tableView(_ tableView: UITableView, performPrimaryActionForRowAt indexPath: IndexPath) { log.append("act \(indexPath.row)") }
}

/// Rows whose delegate says what can have focus, where it goes first, and what selects.
private final class ChoosyRows: NSObject, UITableViewDataSource, UITableViewDelegate {
    var focusable: (IndexPath) -> Bool = { $0.row != 0 }
    var preferred: IndexPath?
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 30 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell() }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 40 }
    func tableView(_ tableView: UITableView, canFocusRowAt indexPath: IndexPath) -> Bool { focusable(indexPath) }
    func indexPathForPreferredFocusedView(in tableView: UITableView) -> IndexPath? { preferred }
    func tableView(_ tableView: UITableView, selectionFollowsFocusForRowAt indexPath: IndexPath) -> Bool { indexPath.row == 3 }
}

private final class Items: NSObject, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDropDelegate {
    var count = 40
    var asked: [Int] = []
    func collectionView(_ collectionView: UICollectionView, canFocusItemAt indexPath: IndexPath) -> Bool {
        asked.append(indexPath.item)
        return true
    }
    func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: any UICollectionViewDropCoordinator) {
        coordinator.drop(coordinator.items[0].dragItem, to: UICollectionViewDropPlaceholder(insertionIndexPath: path(1), reuseIdentifier: "item"))
    }
    var log: [String] = []
    var contexts: [(IndexPath?, IndexPath?)] = []
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "item", for: indexPath)
    }
    func collectionView(_ collectionView: UICollectionView, didUpdateFocusIn context: UICollectionViewFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {
        contexts.append((context.previouslyFocusedIndexPath, context.nextFocusedIndexPath))
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) { log.append("select \(indexPath.item)") }
    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) { log.append("deselect \(indexPath.item)") }
    func collectionView(_ collectionView: UICollectionView, performPrimaryActionForItemAt indexPath: IndexPath) { log.append("act \(indexPath.item)") }
}

/// A drop session of one text at a place in a window, to hand to an interaction's delegate.
final class OneTextDrop: NSObject, UIDropSession {
    let items: [UIDragItem]
    private let place: CGPoint
    init(_ text: String, at place: CGPoint) {
        items = [UIDragItem(itemProvider: NSItemProvider(object: text as NSString))]
        self.place = place
    }
    let progress = Progress(totalUnitCount: 1)
    var progressIndicatorStyle = UIDropSessionProgressIndicatorStyle.none
    var localDragSession: (any UIDragSession)? { nil }
    var allowsMoveOperation: Bool { true }
    var isRestrictedToDraggingApplication: Bool { false }
    func location(in view: UIView) -> CGPoint { view.convert(place, from: nil) }
    func hasItemsConforming(toTypeIdentifiers typeIdentifiers: [String]) -> Bool { true }
    func canLoadObjects(ofClass aClass: any NSItemProviderReading.Type) -> Bool { true }
    func loadObjects(ofClass aClass: any NSItemProviderReading.Type, completion: @escaping ([any NSItemProviderReading]) -> Void) -> Progress { progress }
}

private func path(_ row: Int, _ section: Int = 0) -> IndexPath { IndexPath(row: row, section: section) }

@MainActor
private func makeTable(_ rows: UITableViewDataSource & UITableViewDelegate) -> UITableView {
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 200, height: 200), style: .plain)
    table.contentInsetAdjustmentBehavior = .never
    table.dataSource = rows
    table.delegate = rows
    table.layoutIfNeeded()
    return table
}

@MainActor
private func makeCollection(_ items: Items) -> UICollectionView {
    let layout = UICollectionViewFlowLayout()
    layout.itemSize = CGSize(width: 40, height: 40)
    layout.minimumInteritemSpacing = 0
    layout.minimumLineSpacing = 0
    let collection = UICollectionView(frame: CGRect(x: 0, y: 0, width: 200, height: 200), collectionViewLayout: layout)
    collection.contentInsetAdjustmentBehavior = .never
    collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "item")
    collection.dataSource = items
    collection.delegate = items
    collection.layoutIfNeeded()
    return collection
}

/// What cells and lists answer outside a program in front.
@MainActor
func runListFocusValueTests() {
    let rows = Rows()
    let table = makeTable(rows)
    let cell = table.cellForRow(at: path(1))!
    check(!table.canBecomeFocused && !UITableViewCell().canBecomeFocused && !UICollectionViewCell().canBecomeFocused, "a list and a cell outside one cannot have focus")
    check(cell.canBecomeFocused && !cell.contentView.canBecomeFocused, "a cell in a table can, but not its content")
    cell.selectionStyle = .none
    table.allowsSelection = false
    check(cell.canBecomeFocused, "whatever can be selected")
    table.allowsSelection = true
    check(cell.focusEffect is UIFocusHaloEffect, "its effect is a ring")
    check(!cell.configurationState.isFocused, "a cell without focus says so")
    table.allowsFocus = false
    check(!cell.canBecomeFocused, "a table can forbid focus")
    table.allowsFocus = true
    table.isEditing = true
    check(!cell.canBecomeFocused, "and does while editing")
    table.allowsFocusDuringEditing = true
    check(cell.canBecomeFocused, "unless it allows that")
    table.isEditing = false

    func preferred() -> IndexPath? { (table.preferredFocusEnvironments.first as? UITableViewCell).flatMap { table.indexPath(for: $0) } }
    check(table.preferredFocusEnvironments.count == 1 && preferred() == path(0), "a table sends focus to its first cell on show")
    table.contentOffset.y = 420
    table.layoutIfNeeded()
    check(preferred() == path(10), "also when scrolled: \(String(describing: preferred()))")
    table.selectRow(at: path(12), animated: false, scrollPosition: .none)
    check(preferred() == path(12), "and to the selected one before that")

    let choosy = ChoosyRows()
    let picky = makeTable(choosy)
    picky.allowsFocus = false
    check(!picky.cellForRow(at: path(0))!.canBecomeFocused && picky.cellForRow(at: path(1))!.canBecomeFocused, "a delegate that answers decides alone")
    choosy.preferred = path(3)
    check(picky.preferredFocusEnvironments.first === picky.cellForRow(at: path(3)), "and says where focus goes first")

    let items = Items()
    let collection = makeCollection(items)
    let item = collection.cellForItem(at: path(2))!
    check(item.canBecomeFocused && item.focusEffect is UIFocusHaloEffect && !collection.canBecomeFocused, "a collection view's cell can have focus")
    check(collection.preferredFocusEnvironments.first === collection.cellForItem(at: path(0)), "and the view sends it to the first")
    collection.selectItem(at: path(2), animated: false, scrollPosition: [])
    check(collection.preferredFocusEnvironments.first === item, "or the selected one")
    items.count = 0
    collection.reloadData()
    collection.layoutIfNeeded()
    check(collection.preferredFocusEnvironments.isEmpty, "an empty one sends it nowhere")
}

/// Moves of focus in lists.
@MainActor
func runListFocusTests() {
    runListFocusValueTests()
    let app = UIApplication.shared
    app._compatLaunch(withDelegateClassName: nil, info: ["UIApplicationSceneManifest": ["UIApplicationSupportsMultipleScenes": false]])
    defer { app.connectedScenes.forEach { app.requestSceneSessionDestruction($0.session, options: nil, errorHandler: nil) } }
    guard let scene = app.connectedScenes.compactMap({ $0 as? UIWindowScene }).first, let system = scene.focusSystem else {
        return check(false, "the program has a window scene with a focus system")
    }
    let window = UIWindow(windowScene: scene)
    window.frame = CGRect(x: 0, y: 0, width: 400, height: 400)
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    var time = 7000.0
    func press(_ usage: UIKeyboardHIDUsage, _ text: String = "", _ modifiers: UIKeyModifierFlags = []) {
        time += 1
        switch usage {
        case .keyboardUpArrow, .keyboardDownArrow, .keyboardLeftArrow, .keyboardRightArrow: Key.arrow(usage, modifiers, at: time)
        default: Key.tap(usage, text, modifiers, at: time)
        }
    }
    func turn() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
    func focus(_ environment: any UIFocusEnvironment) {
        system.requestFocusUpdate(to: environment)
        system.updateFocusIfNeeded()
    }

    // A table.
    let rows = Rows()
    let table = makeTable(rows)
    let field = UITextField(frame: CGRect(x: 250, y: 0, width: 100, height: 30))
    controller.view.addSubview(table)
    controller.view.addSubview(field)
    func focusedRow() -> Int? { (system.focusedItem as? UITableViewCell).flatMap { table.indexPath(for: $0)?.row } }
    focus(controller)
    check(focusedRow() == 0, "focus comes to the first row: \(String(describing: system.focusedItem))")
    check(rows.log == ["should", "did"] && rows.contexts[0] == (nil, path(0)), "the delegate is asked and told, with the paths: \(rows.log) \(rows.contexts)")
    check(rows.views == [table.cellForRow(at: path(0))], "and the views: \(rows.views)")
    check(table.cellForRow(at: path(0))!.configurationState.isFocused, "the cell's state says that it has focus")
    rows.log = []
    press(.keyboardDownArrow)
    check(focusedRow() == 1 && rows.contexts.last! == (path(0), path(1)), "an arrow goes to the next row")
    rows.refuses = true
    press(.keyboardDownArrow)
    check(focusedRow() == 1, "the delegate can refuse a move")
    rows.refuses = false
    check(rows.log == ["should", "did", "should"] && table.indexPathForSelectedRow == nil, "focus alone selects nothing: \(rows.log)")
    for _ in 0..<9 { press(.keyboardDownArrow) }
    check(focusedRow() == 10, "the arrows go on to rows out of sight: \(String(describing: focusedRow()))")
    app._compatAdvanceTime(to: 1e7 + time)
    table.layoutIfNeeded()
    check(table.contentOffset.y >= 11 * 40 - 200, "which are scrolled to: \(table.contentOffset)")

    // The keys at a focused row.
    rows.log = []
    press(.keyboardReturnOrEnter, "\r")
    check(rows.log == ["select 10", "act 10"] && table.indexPathForSelectedRow == path(10), "Return selects the row and performs its action: \(rows.log)")
    rows.log = []
    time += 1
    let finger = Finger(window, 50, 50, at: time)
    finger.up(at: time + 0.05)
    check(rows.log.last?.hasPrefix("act") == true && rows.log.count == 3, "and so does a tap: \(rows.log)")
    table.selectRow(at: path(10), animated: false, scrollPosition: .none)
    press(.keyboardDownArrow)
    rows.log = []
    press(.keyboardSpacebar, " ", .shift)
    check(rows.log.isEmpty, "a key with Shift held is another one")
    press(.keyboardSpacebar, " ")
    check(rows.log == ["deselect 10", "select 11"], "Space only selects it: \(rows.log)")
    table.allowsMultipleSelection = true
    rows.log = []
    press(.keyboardSpacebar, " ")
    check(rows.log == ["deselect 11"], "or deselects one of several")
    table.allowsMultipleSelection = false

    // Selection following focus.
    table.selectionFollowsFocus = true
    rows.log = []
    press(.keyboardUpArrow)
    check(rows.log == ["should", "did", "select 10"], "selection can follow focus: \(rows.log)")
    press(.keyboardUpArrow)
    check(table.indexPathsForSelectedRows == [path(9)], "one row at a time")
    table.selectionFollowsFocus = false

    // The focused cell keeps focus while it is out of sight.
    let held = system.focusedItem
    table.contentOffset.y = 900
    table.layoutIfNeeded()
    check(system.focusedItem === held && !table.visibleCells.contains { $0 === held }, "a row scrolled out of sight keeps focus, and is not on show")
    check(table.cellForRow(at: path(9)) == nil, "nor has a cell")
    press(.keyboardDownArrow)
    check(focusedRow() == 10, "the arrows go from there: \(String(describing: focusedRow()))")
    check(!table.subviews.contains { $0 === held } || table.visibleCells.contains { $0 === held }, "and its cell is let go")

    // The focused row goes away.
    table.contentOffset.y = 400
    table.layoutIfNeeded()
    rows.counts = [29]
    table.deleteRows(at: [path(10)], with: .none)
    turn()
    check(focusedRow() == 10, "focus moves on to the row that takes a deleted one's place: \(String(describing: focusedRow()))")
    table.reloadData()
    turn()
    check(focusedRow() == 10, "and stays at its path when the table loads again: \(String(describing: focusedRow()))")
    rows.counts = [5]
    table.reloadData()
    turn()
    check(focusedRow() == 4, "or goes to the last row left: \(String(describing: focusedRow()))")

    // Coming back to the table.
    press(.keyboardTab, "\t")
    check(field.isFocused, "Tab leaves the table: \(String(describing: system.focusedItem))")
    press(.keyboardTab, "\t", .shift)
    check(focusedRow() == table.indexPathsForVisibleRows?.first?.row, "and comes back to the first row on show: \(String(describing: focusedRow()))")
    press(.keyboardDownArrow)
    press(.keyboardDownArrow)
    press(.keyboardTab, "\t")
    table.remembersLastFocusedIndexPath = true
    press(.keyboardTab, "\t", .shift)
    check(focusedRow() == 2, "or to the row that had it last: \(String(describing: focusedRow()))")

    // Other items go away.
    focus(field)
    field.isHidden = true
    turn()
    check(focusedRow() == 2, "focus moves on from a view that is hidden: \(String(describing: system.focusedItem))")
    field.isHidden = false
    for (what, change) in [("disabled", { field.isEnabled = !$0 }), ("transparent", { field.alpha = $0 ? 0 : 1 }),
                           ("out of reach", { field.isUserInteractionEnabled = !$0 })] as [(String, (Bool) -> Void)] {
        focus(field)
        check(field.isFocused, "the field has focus before it is \(what)")
        change(true)
        turn()
        check(focusedRow() == 2, "focus moves on from a view that is \(what): \(String(describing: system.focusedItem))")
        change(false)
    }

    // A controller presented over the table, and back.
    let sheet = UIViewController()
    let answer = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    sheet.view.addSubview(answer)
    controller.present(sheet, animated: false)
    turn()
    check(answer.isFocused, "focus goes to a controller presented over it: \(String(describing: system.focusedItem))")
    controller.dismiss(animated: false)
    turn()
    check((system.focusedItem as? UIView)?.isDescendant(of: controller.view) == true, "and back when it is dismissed: \(String(describing: system.focusedItem))")

    // Restoring.
    let plain = UIViewController()
    let one = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30)), two = UITextField(frame: CGRect(x: 0, y: 50, width: 100, height: 30))
    plain.view.addSubview(one)
    plain.view.addSubview(two)
    window.rootViewController = plain
    turn()
    check(one.isFocused, "focus goes on in a new root controller: \(String(describing: system.focusedItem))")
    for restores in [false, true] {
        plain.restoresFocusAfterTransition = restores
        focus(two)
        let over = UIViewController()
        over.view.addSubview(UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30)))
        plain.present(over, animated: false)
        turn()
        check(!two.isFocused, "the controller on top takes focus")
        plain.dismiss(animated: false)
        turn()
        check((restores ? two : one).isFocused, "a controller restores focus when asked to: \(restores)")
    }

    // With no place to go, focus waits for the next controller.
    window.rootViewController = UIViewController()
    turn()
    check(system.focusedItem == nil, "nothing has focus in an empty controller")
    let choosy = ChoosyRows()
    let picky = makeTable(choosy)
    let next = UIViewController()
    next.view.addSubview(picky)
    window.rootViewController = next
    turn()
    check(system.focusedItem === picky.cellForRow(at: path(1)), "the next one that has an item gets it, past a row that cannot: \(String(describing: system.focusedItem))")
    press(.keyboardDownArrow)
    check(picky.indexPathForSelectedRow == nil, "a delegate that says so keeps the selection from following")
    press(.keyboardDownArrow)
    check(picky.indexPathForSelectedRow == path(3), "or lets it")

    // A collection view.
    let items = Items()
    let collection = makeCollection(items)
    let grid = UIViewController()
    grid.view.addSubview(collection)
    window.rootViewController = grid
    turn()
    func focusedItem() -> Int? { (system.focusedItem as? UICollectionViewCell).flatMap { collection.indexPath(for: $0)?.item } }
    check(focusedItem() == 0, "focus comes to a collection view's first item: \(String(describing: system.focusedItem))")
    press(.keyboardRightArrow)
    press(.keyboardDownArrow)
    check(focusedItem() == 6 && items.contexts.last! == (path(1), path(6)), "the arrows go through the grid: \(String(describing: focusedItem())) \(items.contexts)")
    check((system.focusedItem as? UICollectionViewCell)?.configurationState.isFocused == true, "the cell's state says so")
    for _ in 0..<5 { press(.keyboardDownArrow) }
    check(focusedItem() == 31, "and on to items out of sight: \(String(describing: focusedItem()))")
    press(.keyboardReturnOrEnter, "\r")
    check(items.log == ["select 31", "act 31"], "Return chooses one: \(items.log)")
    collection.selectionFollowsFocus = true
    items.log = []
    press(.keyboardLeftArrow)
    check(items.log == ["deselect 31", "select 30"], "selection can follow: \(items.log)")
    app._compatAdvanceTime(to: 2e7 + time)
    let kept = system.focusedItem
    collection.contentOffset.y = 0
    collection.layoutIfNeeded()
    check(system.focusedItem === kept && collection.cellForItem(at: path(30)) == nil, "an item out of sight keeps focus")
    collection.contentOffset.y = 120
    collection.layoutIfNeeded()
    check(collection.cellForItem(at: path(30)) === kept, "and has the same cell when it comes back")
    items.count = 39
    collection.deleteItems(at: [path(30)])
    turn()
    check(focusedItem() == 30, "focus moves on from a deleted item: \(String(describing: focusedItem()))")

    // The last item goes away while a placeholder, which has no path of its own, waits for a drop's data.
    items.count = 3
    collection.reloadData()
    collection.contentOffset.y = 0
    collection.layoutIfNeeded()
    collection.dropDelegate = items
    guard let drop = collection.interactions.lazy.compactMap({ $0 as? UIDropInteraction }).first else { return check(false, "a drop delegate brings an interaction") }
    let session = OneTextDrop("one", at: CGPoint(x: 10, y: 10))
    drop.delegate?.dropInteraction?(drop, sessionDidEnter: session)
    _ = drop.delegate?.dropInteraction?(drop, sessionDidUpdate: session)
    drop.delegate?.dropInteraction?(drop, performDrop: session)
    collection.layoutIfNeeded()
    check(collection.hasUncommittedUpdates && collection.numberOfItems(inSection: 0) == 4, "a placeholder waits")
    focus(collection.cellForItem(at: path(2))!)
    check(focusedItem() == 2, "the last item has focus: \(String(describing: focusedItem()))")
    items.asked = []
    items.count = 2
    collection.deleteItems(at: [path(2)])
    turn()
    check(focusedItem() == 1, "focus goes to the last item left: \(String(describing: focusedItem()))")
    check(!items.asked.isEmpty && !items.asked.contains { $0 > 1 }, "and the delegate is asked about no item past it: \(items.asked)")
    window.isHidden = true
}
