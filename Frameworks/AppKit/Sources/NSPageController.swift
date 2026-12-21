#if os(macOS)
import Foundation
import AppKitPrivate

/// Holds a page controller's place among its objects, so that the controller's stored layout stays fixed.
private final class Pages {
    var navigation = PageNavigation()
}

@objc @implementation
extension NSPageController {
    private var objects: [Any] = []
    /// The objects' count and the selection.
    @nonobjc private final let pages = Pages()
    private var shownController: NSViewController?
    /// The controllers the delegate gave, by the identifiers it gave the objects.
    private var controllers: [String: NSViewController] = [:]

    /// The delegate; not retained.
    @objc weak var delegate: (any NSPageControllerDelegate)?

    /// How pages follow each other.
    @objc var transitionStyle: NSPageController.TransitionStyle {
        get { NSPageController.TransitionStyle(rawValue: pages.navigation.transitionStyle) ?? .stackHistory }
        set { pages.navigation.transitionStyle = newValue.rawValue }
    }

    /// The objects paged through; the selection is kept among them.
    @objc var arrangedObjects: [Any] {
        get { objects }
        set {
            objects = newValue
            pages.navigation.setCount(newValue.count)
            showSelected()
        }
    }

    /// The index of the object shown.
    @objc var selectedIndex: Int {
        get { pages.navigation.selectedIndex }
        set {
            guard pages.navigation.select(newValue) else { return }
            showSelected()
            finish()
        }
    }

    /// The controller showing the selected object.
    @objc var selectedViewController: NSViewController? { shownController }

    /// Drops the objects after the selected one, adds the object and shows it.
    @objc(navigateForwardToObject:) func navigateForward(to object: Any) {
        let place = pages.navigation.pushNew()
        objects = Array(objects.prefix(place.kept)) + [object]
        showSelected()
        finish()
    }

    /// Shows the object before the selected one.
    @objc(navigateBack:) func navigateBack(_ sender: Any?) {
        guard pages.navigation.canGoBack else { return }
        selectedIndex = pages.navigation.selectedIndex - 1
    }

    /// Shows the object after the selected one.
    @objc(navigateForward:) func navigateForward(_ sender: Any?) {
        guard pages.navigation.canGoForward else { return }
        selectedIndex = pages.navigation.selectedIndex + 1
    }

    /// Shows the object at the index the sender's integer value names.
    @objc(takeSelectedIndexFrom:) func takeSelectedIndexFrom(_ sender: Any?) {
        guard let sender = sender as? NSObject, sender.responds(to: #selector(getter: NSControl.integerValue)),
              let index = (sender.value(forKey: "integerValue") as? NSNumber)?.intValue else { return }
        selectedIndex = index
    }

    /// Ends a transition; transitions here end as they start.
    @objc func completeTransition() {}

    /// Has the delegate give and prepare the controller for the selected object, and shows its view.
    private func showSelected() {
        guard objects.indices.contains(pages.navigation.selectedIndex) else {
            shownController = nil
            return
        }
        let object = objects[pages.navigation.selectedIndex]
        guard let delegate, let identifier = delegate.pageController?(self, identifierFor: object),
              let controller = controllers[identifier] ?? delegate.pageController?(self, viewControllerForIdentifier: identifier) else { return }
        controllers[identifier] = controller
        delegate.pageController?(self, prepare: controller, with: object)
        let previous = shownController
        shownController = controller
        guard let container = viewIfLoaded else { return }
        if previous !== controller { previous?.viewIfLoaded?.removeFromSuperview() }
        let page = controller.view
        page.frame = container.bounds
        if page.superview !== container { container.addSubview(page) }
    }

    /// Tells the delegate the selected object is shown.
    private func finish() {
        guard objects.indices.contains(pages.navigation.selectedIndex) else { return }
        delegate?.pageController?(self, didTransitionTo: objects[pages.navigation.selectedIndex])
    }
}
#endif
