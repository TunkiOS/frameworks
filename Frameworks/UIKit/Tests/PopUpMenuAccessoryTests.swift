import Foundation
import UIKit

// The pop-up menu cell accessory's menu and change handler, in Objective-C and
// through the Swift accessory. The values were checked against the system's
// UIKit on Mac Catalyst 27.0 by calling the same API.

func runPopUpMenuAccessoryTests() {
    let menu = makeMenu("Sort", identifier: nil, children: [makeMenu("By name", identifier: nil, children: [])])
    let accessory = __UICellAccessoryPopUpMenu(menu: menu)
    check(accessory.menu.title == "Sort" && accessory.menu.children.count == 1, "a pop-up menu accessory keeps its menu")
    check(accessory.selectedElementDidChangeHandler == nil, "a new pop-up menu accessory has no change handler")
    var heard: [String] = []
    accessory.selectedElementDidChangeHandler = { heard.append($0.title) }
    accessory.selectedElementDidChangeHandler?(menu)
    check(heard == ["Sort"], "the change handler set is the one that runs")
    accessory.selectedElementDidChangeHandler = nil
    check(accessory.selectedElementDidChangeHandler == nil, "the change handler can be cleared")

    // A copy keeps the menu and the handler.
    accessory.selectedElementDidChangeHandler = { heard.append("copy " + $0.title) }
    let copy = accessory.copy() as! __UICellAccessoryPopUpMenu
    check(copy !== accessory && copy.menu.title == "Sort", "a copy keeps the menu")
    copy.selectedElementDidChangeHandler?(menu)
    check(heard.last == "copy Sort", "a copy keeps the change handler")

    // An archive keeps the menu but not the handler.
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: accessory, requiringSecureCoding: true),
       let read = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [__UICellAccessoryPopUpMenu.self, UIMenu.self], from: data) as? __UICellAccessoryPopUpMenu {
        check(read.menu.title == "Sort" && read.menu.children.count == 1, "an archived pop-up menu accessory keeps its menu")
        check(read.selectedElementDidChangeHandler == nil, "an archived pop-up menu accessory leaves its handler out")
    } else {
        check(false, "a pop-up menu accessory goes through a secure archive")
    }

    // The Swift accessory and its options.
    let options = UICellAccessory.PopUpMenuOptions(isHidden: true, tintColor: .red)
    check(options.isHidden && options.tintColor == .red, "the pop-up menu options keep what they are given")
    check(!UICellAccessory.PopUpMenuOptions().isHidden && UICellAccessory.PopUpMenuOptions().tintColor == nil, "the pop-up menu options start shown with the cell's tint")
    let swiftAccessory = UICellAccessory.popUpMenu(menu, displayed: .whenEditing, options: options) { _ in }
    check(swiftAccessory.accessoryType == .popUpMenu, "the Swift pop-up menu accessory is of its kind")

    // Its button opens the menu in the cell's window.
    MainActor.assumeIsolated {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 400))
        window.windowLevel = .alert
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        let cell = UICollectionViewListCell(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
        window.addSubview(cell)
        cell.accessories = [.popUpMenu(makeMenu("Sort", identifier: nil, children: [makeAction("By date", image: nil, identifier: nil) { _ in }]))]
        cell.layoutIfNeeded()
        func find(_ view: UIView) -> UIButton? { (view as? UIButton) ?? view.subviews.lazy.compactMap(find).first }
        guard let button = find(cell) else { return check(false, "a pop-up menu accessory is a button") }
        fingerTap(window, button.convert(CGPoint(x: button.bounds.midX, y: button.bounds.midY), to: nil), at: 200_000)
        check(button.contextMenuInteraction?._compatVisibleMenu?.title == "Sort" && window.subviews.last !== cell, "a pop-up menu accessory opens its menu")
    }
}
