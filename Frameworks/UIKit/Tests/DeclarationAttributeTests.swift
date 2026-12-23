import Foundation
import UIKit

// Type encodings the runtime reports for members the SDK declares assign,
// inout or with a result, and what members it declares weak, assign or
// read-only-then-settable do. The weak and read-only attributes themselves
// are not checked: the Swift compiler writes them (see "Header fidelity" in
// the README). Expected values were recorded from the system's UIKit on Mac
// Catalyst 27.0; the same program runs against it.

private func attributes(_ cls: AnyClass, _ name: String) -> String {
    guard let property = class_getProperty(cls, name), let text = property_getAttributes(property) else { return "none" }
    return String(cString: text)
}

private func protocolEncoding(_ proto: Protocol, _ selector: String) -> String {
    let description = protocol_getMethodDescription(proto, NSSelectorFromString(selector), false, true)
    return description.types.map { String(cString: $0) } ?? "none"
}

private func methodEncoding(_ cls: AnyClass, _ selector: String) -> String {
    guard let method = class_getInstanceMethod(cls, NSSelectorFromString(selector)) else { return "none" }
    return String(cString: method_getTypeEncoding(method)!)
}

@MainActor private func testWeakAndAssignProperties() {
    let selected = attributes(UITabBarController.self, "selectedViewController")
    check(!selected.contains(",&,") && !selected.contains(",W,"), "a tab bar controller's selection is assign: \(selected)")

    let tabs = UITabBarController()
    let first = UIViewController(), second = UIViewController()
    tabs.viewControllers = [first, second]
    tabs.selectedViewController = second
    check(tabs.selectedViewController === second && tabs.selectedIndex == 1, "the selection still takes a tab")

    let parent = UIViewController(), child = UIViewController()
    parent.addChild(child)
    check(child.parent === parent, "and a child still knows its parent")
}

@MainActor private func testInoutPopoverArguments() {
    let types = [
        protocolEncoding(UIPopoverPresentationControllerDelegate.self, "popoverPresentationController:willRepositionPopoverToRect:inView:"),
        protocolEncoding(NSProtocolFromString("UIPopoverControllerDelegate")!, "popoverController:willRepositionPopoverToRect:inView:"),
    ]
    check(types.allSatisfy { $0.contains("N^{CGRect") && $0.hasSuffix("N^@32") }, "the rectangle and view are inout: \(types)")
}

@MainActor private func testDeprecatedStatusBarSetters() {
    let setters = ["setStatusBarStyle:", "setStatusBarHidden:", "setStatusBarOrientation:"]
    check(setters.allSatisfy { UIApplication.instancesRespond(to: NSSelectorFromString($0)) }, "the old setters are still there")
}

@MainActor private func testInsertSnapshotAfterItem() {
    check(methodEncoding(NSDiffableDataSourceSectionSnapshotReference.self, "insertSnapshot:afterItem:").hasPrefix("@"), "inserting after an item has an object result")
    typealias Insert = @convention(c) (AnyObject, Selector, AnyObject, AnyObject) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString("insertSnapshot:afterItem:")
    let base = NSDiffableDataSourceSectionSnapshotReference(), other = NSDiffableDataSourceSectionSnapshotReference()
    base.appendItems(["a", "b"] as [NSString])
    other.appendItems(["x"] as [NSString])
    let insert = unsafeBitCast(class_getMethodImplementation(NSDiffableDataSourceSectionSnapshotReference.self, selector), to: Insert.self)
    _ = insert(base, selector, other, "a" as NSString)
    check((base.items as? [String]) == ["a", "x", "b"], "the items go after the one named: \(base.items)")
}

@MainActor private func testScreenCoordinateSpace() {
    let screen = UIScreen.main
    check(class_conformsToProtocol(UIScreen.self, UICoordinateSpace.self), "a screen is a coordinate space at run time")
    check(screen.responds(to: NSSelectorFromString("convertPoint:toCoordinateSpace:")), "and converts points")
    check((screen.coordinateSpace as AnyObject) === screen, "its coordinate space is itself")
}

// Found by name, so the test needs neither framework's module.
@MainActor private func testBodyIdentifiableViews() {
    for name in ["CLBodyIdentifiable", "CMBodyIdentifiable"] {
        guard let proto = objc_getProtocol(name) else { check(false, "the runtime has \(name)"); continue }
        check(class_conformsToProtocol(UIView.self, proto), "a view adopts \(name)")
        check(UIButton().conforms(to: proto), "and so do its subclasses' instances")
    }
}

@MainActor func runDeclarationAttributeTests() {
    testWeakAndAssignProperties()
    testInoutPopoverArguments()
    testDeprecatedStatusBarSetters()
    testInsertSnapshotAfterItem()
    testScreenCoordinateSpace()
    testBodyIdentifiableViews()
}
