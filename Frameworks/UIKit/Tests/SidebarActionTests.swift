import Foundation
import UIKit

// What a tab bar controller's sidebar asks its delegates for the rows: swipe actions, menus, drags and drops; and the user's
// arrangement of the tabs. "(system)" marks what was observed on Mac Catalyst 27.0.

@available(iOS 18.4, macCatalyst 18.4, *)
private final class RowLog: NSObject, UITabBarControllerDelegate, UITabBarController.Sidebar.Delegate {
    var log: [String] = []
    func take() -> [String] { defer { log = [] }; return log }
    private func action(_ title: String) -> UISwipeActionsConfiguration {
        UISwipeActionsConfiguration(actions: [UIContextualAction(style: .normal, title: title) { _, _, done in self.log.append("do \(title)"); done(true) }])
    }
    func tabBarController(_ tabs: UITabBarController, sidebar: UITabBarController.Sidebar, leadingSwipeActionsConfigurationFor tab: UITab) -> UISwipeActionsConfiguration? {
        log.append("leading \(tab.identifier)"); return action("Pin")
    }
    func tabBarController(_ tabs: UITabBarController, sidebar: UITabBarController.Sidebar, trailingSwipeActionsConfigurationFor tab: UITab) -> UISwipeActionsConfiguration? {
        log.append("trailing \(tab.identifier)"); return action("Bin")
    }
    func tabBarController(_ tabs: UITabBarController, sidebar: UITabBarController.Sidebar, contextMenuConfigurationFor tab: UITab) -> UIContextMenuConfiguration? {
        log.append("menu \(tab.identifier)"); return UIContextMenuConfiguration(identifier: "m" as NSString, previewProvider: nil, actionProvider: nil)
    }
    func tabBarController(_ tabs: UITabBarController, sidebar: UITabBarController.Sidebar, itemsForBeginning dragSession: any UIDragSession, tab: UITab) -> [UIDragItem] {
        log.append("drag \(tab.identifier)"); return [UIDragItem(itemProvider: NSItemProvider(object: "x" as NSString))]
    }
    func tabBarController(_ tabs: UITabBarController, tab: UITab, operationForAcceptingItemsFrom session: any UIDropSession) -> UIDropOperation {
        log.append("over \(tab.identifier)"); return tab.identifier == "A" ? .copy : .forbidden
    }
    func tabBarController(_ tabs: UITabBarController, tab: UITab, acceptItemsFrom session: any UIDropSession) { log.append("drop \(tab.identifier)") }
    func tabBarController(_ tabs: UITabBarController, sidebar: UITabBarController.Sidebar, sidebarAction: UIAction, group: UITabGroup,
                          operationForAcceptingItemsFrom session: any UIDropSession) -> UIDropOperation {
        log.append("over \(sidebarAction.title) of \(group.identifier)"); return .copy
    }
    func tabBarController(_ tabs: UITabBarController, sidebar: UITabBarController.Sidebar, sidebarAction: UIAction, group: UITabGroup, acceptItemsFrom session: any UIDropSession) {
        log.append("drop \(sidebarAction.title) of \(group.identifier)")
    }
    func tabBarControllerWillBeginEditing(_ tabs: UITabBarController) { log.append("will edit") }
    func tabBarControllerDidEndEditing(_ tabs: UITabBarController) { log.append("did edit") }
    func tabBarController(_ tabs: UITabBarController, visibilityDidChangeFor changed: [UITab]) { log.append("visibility \(changed.map(\.identifier).joined())") }
    func tabBarController(_ tabs: UITabBarController, displayOrderDidChangeFor group: UITabGroup) { log.append("order \(group.displayOrder.map(\.identifier).joined(separator: " "))") }
}

@MainActor private func list(in view: UIView) -> UICollectionView? { view as? UICollectionView ?? view.subviews.lazy.compactMap { list(in: $0) }.first }
@MainActor private func button(_ title: String, in view: UIView) -> UIButton? {
    if let button = view as? UIButton, button.title(for: .normal) == title { return button }
    return view.subviews.lazy.compactMap { button(title, in: $0) }.first
}

@available(iOS 18.4, macCatalyst 18.4, *)
@MainActor private func makeTabs(_ name: String?) -> (UITabBarController, UITabGroup, [UITab]) {
    func tab(_ name: String) -> UITab { UITab(title: name, image: nil, identifier: name) { _ in page(name) } }
    let a = tab("A"), b = tab("B"), children = ["G1", "G2", "G3"].map(tab)
    let group = UITabGroup(title: "G", image: nil, identifier: "G", children: children) { _ in page("G") }
    group.sidebarActions = [UIAction(title: "Act") { _ in }]
    b.allowsHiding = true
    group.allowsReordering = true
    let tabs = UITabBarController(tabs: [a, b, group])
    tabs.customizationIdentifier = name
    return (tabs, group, [a, b] + children)
}

@MainActor func runSidebarActionTests() {
    guard #available(iOS 18.4, macCatalyst 18.4, *) else { return }
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let (tabs, _, _) = makeTabs(nil), log = RowLog(), window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700))
    tabs.delegate = log
    tabs.sidebar.delegate = log
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    guard let rows = list(in: tabs.view) else { return check(false, "the sidebar is a list") }
    func path(_ row: Int) -> IndexPath { IndexPath(item: row, section: 0) }
    /// A, B, G, G1, G2, G3, Act.
    func middle(_ row: Int) -> CGPoint { rows.cellForItem(at: path(row)).map { rows.convert($0.center, to: nil) } ?? .zero }
    _ = log.take()

    // Swipes.
    func swipe(_ row: Int, by x: CGFloat, at time: TimeInterval) {
        let start = middle(row), finger = Finger(window, start.x, start.y, at: time)
        for step in 1...10 { finger.move(start.x + x * CGFloat(step) / 10, start.y, at: time + Double(step) * 0.05) }
        finger.up(at: time + 1)
    }
    swipe(1, by: -60, at: 70_000)
    check(log.take().contains("trailing B"), "a swipe asks for the tab's trailing actions")
    swipe(0, by: 60, at: 70_010)
    check(log.take().contains("leading A"), "and the other way for its leading ones")
    swipe(6, by: -60, at: 70_020)
    check(!log.take().contains { $0.hasPrefix("trailing") }, "a group's action has none")

    // Menus and drags.
    let menu = rows.delegate?.collectionView?(rows, contextMenuConfigurationForItemsAt: [path(3)], point: .zero) ?? nil
    check(log.take() == ["menu G1"] && menu?.identifier as? String == "m", "a tab's menu is the delegate's (system)")
    check((rows.delegate?.collectionView?(rows, contextMenuConfigurationForItemsAt: [path(6)], point: .zero) ?? nil) == nil && log.take().isEmpty, "an action has none (system)")
    final class NoDrag: NSObject, UIDragSession {
        var localContext: Any?
        let items: [UIDragItem] = [], allowsMoveOperation = true, isRestrictedToDraggingApplication = false
        func location(in view: UIView) -> CGPoint { .zero }
        func hasItemsConforming(toTypeIdentifiers typeIdentifiers: [String]) -> Bool { false }
        func canLoadObjects(ofClass aClass: any NSItemProviderReading.Type) -> Bool { false }
    }
    check(rows.dragDelegate?.collectionView(rows, itemsForBeginning: NoDrag(), at: path(2)).count == 1 && log.take() == ["drag G"], "a tab is dragged with the delegate's items (system)")
    check(rows.dragInteractionEnabled, "in any idiom")

    // Drops.
    guard let drop = rows.interactions.lazy.compactMap({ $0 as? UIDropInteraction }).first else { return check(false, "the sidebar takes drops") }
    func hover(_ row: Int) -> (UIDropOperation?, OneTextDrop) {
        let session = OneTextDrop("text", at: middle(row))
        drop.delegate?.dropInteraction?(drop, sessionDidEnter: session)
        return (drop.delegate?.dropInteraction?(drop, sessionDidUpdate: session).operation, session)
    }
    let over = hover(0)
    check(over.0 == .copy && log.take().last == "over A", "the tab bar controller's delegate says what a drop on a tab does")
    drop.delegate?.dropInteraction?(drop, performDrop: over.1)
    check(log.take().last == "drop A", "and gets the items")
    check(hover(1).0 == .forbidden && log.take().last == "over B", "or refuses them")
    let act = hover(6)
    check(act.0 == .copy && log.take().last == "over Act of G", "the sidebar's delegate does for a group's action")
    drop.delegate?.dropInteraction?(drop, performDrop: act.1)
    check(log.take().last == "drop Act of G", "too")
}

@MainActor func runTabArrangementTests() {
    guard #available(iOS 18.4, macCatalyst 18.4, *) else { return }
    let animates = UIView.areAnimationsEnabled, saved = UserDefaults.standard.dictionary(forKey: "UIKitTabArrangements")
    UIView.setAnimationsEnabled(false)
    defer {
        UIView.setAnimationsEnabled(animates)
        UserDefaults.standard.set(saved, forKey: "UIKitTabArrangements")
    }
    UserDefaults.standard.removeObject(forKey: "UIKitTabArrangements")
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700)), log = RowLog()
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    func show(_ tabs: UITabBarController) {
        tabs.delegate = log
        window.rootViewController = tabs
        window.layoutIfNeeded()
        log.log = []
    }
    let (tabs, group, all) = makeTabs("one")
    show(tabs)
    tabs.setEditing(true, animated: false)
    check(tabs.isEditing && log.take().isEmpty && button("Edit", in: tabs.view) != nil, "the controller's own editing is not the sidebar's (system)")
    tabs.setEditing(false, animated: false)
    all[1].isHidden = true
    group.displayOrderIdentifiers = ["G2"]
    window.layoutIfNeeded()
    check(log.take().isEmpty && group.displayOrder.map(\.identifier) == ["G2", "G1", "G3"], "what the program arranges the delegate does not hear (system)")
    all[1].isHidden = false
    group.displayOrderIdentifiers = []
    window.layoutIfNeeded()

    guard let rows = list(in: tabs.view), let edit = button("Edit", in: tabs.view) else { return check(false, "there is an Edit button") }
    func path(_ row: Int) -> IndexPath { IndexPath(item: row, section: 0) }
    edit.sendActions(for: .touchUpInside)
    window.layoutIfNeeded()
    check(log.take() == ["will edit"] && edit.title(for: .normal) == "Done" && rows.numberOfItems(inSection: 0) == 6, "editing lists the tabs without the actions: \(rows.numberOfItems(inSection: 0))")
    let selected = tabs.selectedTab
    rows.delegate?.collectionView?(rows, didSelectItemAt: path(0))
    check(!all[0].isHidden && tabs.selectedTab === selected, "a tab that may not be hidden stays")
    rows.delegate?.collectionView?(rows, didSelectItemAt: path(1))
    check(all[1].isHidden && rows.numberOfItems(inSection: 0) == 6, "one that may is hidden, and still listed")
    // The first child's handle, past the second.
    window.layoutIfNeeded()
    let start = rows.convert(rows.cellForItem(at: path(3))!.center, to: nil), end = rows.convert(rows.cellForItem(at: path(4))!.center, to: nil)
    let finger = Finger(window, 266, start.y, at: 71_000)
    for step in 1...10 { finger.move(266, start.y + (end.y - start.y + 4) * CGFloat(step) / 10, at: 71_000 + Double(step) * 0.05) }
    finger.up(at: 71_001)
    check(group.displayOrder.map(\.identifier) == ["G2", "G1", "G3"] && group.children.map(\.identifier) == ["G1", "G2", "G3"], "a group's tab is moved by its handle: \(group.displayOrder.map(\.identifier))")
    check(rows.delegate?.collectionView?(rows, targetIndexPathForMoveOfItemFromOriginalIndexPath: path(3), atCurrentIndexPath: path(3), toProposedIndexPath: path(0)) == path(3)
          && rows.dataSource?.collectionView?(rows, canMoveItemAt: path(0)) == false, "only within the group")
    check(log.take().isEmpty, "the delegate hears nothing yet")
    edit.sendActions(for: .touchUpInside)
    window.layoutIfNeeded()
    check(log.take() == ["visibility B", "order G2 G1 G3", "did edit"] && rows.numberOfItems(inSection: 0) == 6, "then it hears all that changed")
    edit.sendActions(for: .touchUpInside)
    edit.sendActions(for: .touchUpInside)
    check(log.take() == ["will edit", "did edit"], "and nothing when nothing did")

    // The next launch.
    let (again, sameGroup, same) = makeTabs("one")
    check(!same[1].isHidden, "the arrangement is not read before the tabs show")
    show(again)
    check(same[1].isHidden && sameGroup.displayOrder.map(\.identifier) == ["G2", "G1", "G3"], "tabs of the same names are arranged as the user left them")
    same[1].isHidden = false
    window.layoutIfNeeded()
    check(!same[1].isHidden, "the program may still change that")
    let (other, otherGroup, others) = makeTabs("two")
    show(other)
    check(!others[1].isHidden && otherGroup.displayOrder.map(\.identifier) == ["G1", "G2", "G3"], "another customization identifier has an arrangement of its own")
    let (fixed, _, tied) = makeTabs("one")
    tied[1].allowsHiding = false
    show(fixed)
    check(!tied[1].isHidden, "a tab that may not be hidden is not")

    // The sidebar goes away while it is edited.
    window.rootViewController = other
    window.layoutIfNeeded()
    log.log = []
    button("Edit", in: other.view)?.sendActions(for: .touchUpInside)
    other.sidebar.isHidden = true
    check(log.take() == ["will edit", "did edit"], "hiding the sidebar ends the editing")
}
