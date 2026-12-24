import Foundation
import UIKit

// What property_getAttributes reports for properties the SDK declares weak,
// assign, or read-only with a custom getter, and that the weak ones let go of
// what they point to. Expected values were recorded from the system's UIKit
// on Mac Catalyst 27.0; the same program runs against it. The system also
// names a backing instance variable for some of them (",V_buttonGroup"), which
// is storage of its own; that part is left out of the comparison.

private func runtimeAttributes(_ cls: AnyClass, _ name: String) -> String {
    guard let property = class_getProperty(cls, name), let text = property_getAttributes(property) else { return "none" }
    return String(cString: text).split(separator: ",").filter { !$0.hasPrefix("V") }.joined(separator: ",")
}

@MainActor private func testRecordedAttributes() {
    let expected: [(AnyClass, String, String)] = [
        (UIApplication.self, "statusBarHidden", "TB,R,N,GisStatusBarHidden"),
        (UIApplication.self, "statusBarOrientation", "Tq,R,N"),
        (UIApplication.self, "statusBarStyle", "Tq,R,N"),
        (UIViewController.self, "parentViewController", "T@\"UIViewController\",R,W,N"),
        (UITabBarController.self, "selectedViewController", "T@\"UIViewController\",N"),
        (UIBarButtonItem.self, "buttonGroup", "T@\"UIBarButtonItemGroup\",R,W,N"),
        (UIPrintFormatter.self, "printPageRenderer", "T@\"UIPrintPageRenderer\",W,N"),
        (UISimpleTextPrintFormatter.self, "printPageRenderer", "T@\"UIPrintPageRenderer\",W,N"),
        (UIFeedbackGenerator.self, "view", "T@\"UIView\",W,N"),
        (UIImpactFeedbackGenerator.self, "view", "T@\"UIView\",W,N"),
        (UIContextMenuInteraction.self, "view", "T@\"UIView\",R,W,N"),
    ]
    for (cls, name, attributes) in expected {
        let found = runtimeAttributes(cls, name)
        // A BOOL property's type is B on arm64 and c, a char, for Intel Mac Catalyst (see UnsignedIntegerTests).
        let expected = attributes.hasPrefix("TB,") ? encodingWithThisArchitecturesBool("TB") + attributes.dropFirst(2) : attributes
        check(found == expected, "\(NSStringFromClass(cls)).\(name) is \(expected): \(found)")
    }
}

@MainActor private func testSetters() {
    check(UIApplication.instancesRespond(to: NSSelectorFromString("setStatusBarHidden:")), "the status bar can still be hidden")
    // The system has no application object in a program that did not start
    // one, so the round trip is checked only where there is one.
    if let application = UIApplication.perform(NSSelectorFromString("sharedApplication"))?.takeUnretainedValue() as? UIApplication {
        let hidden = application.isStatusBarHidden
        application.isStatusBarHidden = !hidden
        check(application.isStatusBarHidden == !hidden, "and the getter reads what was set")
        application.isStatusBarHidden = hidden

        let orientation = application.statusBarOrientation
        let turned: UIInterfaceOrientation = orientation == .landscapeLeft ? .portrait : .landscapeLeft
        application.statusBarOrientation = turned
        check(application.statusBarOrientation == turned, "the orientation reads what was set")
        application.statusBarOrientation = orientation
        check(application.statusBarOrientation == orientation, "and what it was set back to")

        let style = application.statusBarStyle
        let other: UIStatusBarStyle = style == .lightContent ? .default : .lightContent
        application.statusBarStyle = other
        check(application.statusBarStyle == other, "the style reads what was set")
        application.statusBarStyle = style
        check(application.statusBarStyle == style, "and what it was set back to")
    }

    let formatter = UISimpleTextPrintFormatter(text: "x")
    let renderer = UIPrintPageRenderer()
    _ = formatter.perform(NSSelectorFromString("setPrintPageRenderer:"), with: renderer)
    check(formatter.printPageRenderer === renderer, "a formatter's renderer can be set")
    check((renderer.printFormatters ?? []).isEmpty, "which does not add it to the renderer")
    _ = formatter.perform(NSSelectorFromString("setPrintPageRenderer:"), with: nil)
    check(formatter.printPageRenderer == nil, "and cleared")

    let generator = UIImpactFeedbackGenerator(style: .light)
    let view = UIView()
    _ = generator.perform(NSSelectorFromString("setView:"), with: view)
    check(generator.view === view && view.interactions.isEmpty, "a generator's view can be set without adding it to the view")
    _ = generator.perform(NSSelectorFromString("setView:"), with: nil)
    check(generator.view == nil, "and cleared")
    check(!UIContextMenuInteraction.instancesRespond(to: NSSelectorFromString("setView:")), "a menu interaction's view cannot be set")
    check(class_conformsToProtocol(UIFeedbackGenerator.self, UIInteraction.self)
          && class_conformsToProtocol(UIContextMenuInteraction.self, UIInteraction.self), "both are interactions at run time")
}

private final class MenuSource: NSObject, UIContextMenuInteractionDelegate {
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? { nil }
}

@MainActor private func testWeakReferencesGoNil() {
    let child = UIViewController()
    autoreleasepool {
        let parent = UIViewController()
        parent.addChild(child)
        check(child.parent === parent, "a child knows its parent")
    }
    check(child.parent == nil, "and not once the parent is freed")

    let item = UIBarButtonItem(title: "a", style: .plain, target: nil, action: nil)
    autoreleasepool {
        let group = UIBarButtonItemGroup(barButtonItems: [item], representativeItem: nil)
        check(item.buttonGroup === group, "an item knows its group")
    }
    check(item.buttonGroup == nil, "and not once the group is freed")

    let formatter = UISimpleTextPrintFormatter(text: "x")
    autoreleasepool {
        let renderer = UIPrintPageRenderer()
        renderer.addPrintFormatter(formatter, startingAtPageAt: 0)
        check(formatter.printPageRenderer === renderer, "a formatter knows its renderer")
    }
    check(formatter.printPageRenderer == nil, "and not once the renderer is freed")

    let generator = UIImpactFeedbackGenerator(style: .light)
    let source = MenuSource()
    let interaction = UIContextMenuInteraction(delegate: source)
    autoreleasepool {
        let view = UIView()
        view.addInteraction(generator)
        view.addInteraction(interaction)
        check(generator.view === view && interaction.view === view, "interactions know their view")
    }
    check(generator.view == nil && interaction.view == nil, "and not once the view is freed")

    let tabs = UITabBarController()
    let first = UIViewController(), second = UIViewController()
    tabs.viewControllers = [first, second]
    tabs.selectedViewController = second
    check(tabs.selectedViewController === second && tabs.selectedIndex == 1, "the selection is one of the tabs")
}

@MainActor func runPropertyAttributeTests() {
    testRecordedAttributes()
    testSetters()
    testWeakReferencesGoNil()
}
