import Foundation
import CoreGraphics

@objc @implementation
extension UITabBarController {
    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UITabBarController initWithCoder: is declared but has no implementation yet")
    }

    /// A tab bar controller with no tabs.
    @objc override init() { super.init() }

    /// A tab bar controller with no tabs; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    @nonobjc private let tabs = TabRecord()

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UITabBarControllerDelegate)?

    /// The tabs in order; nil until some are set, and an empty list after they are removed.
    @objc var viewControllers: [UIViewController]? {
        get { tabs.list }
        set { setViewControllers(newValue, animated: false) }
    }

    /// Replaces the tabs. Controllers no longer there leave as children, new ones join and are done
    /// moving at once; the selected controller stays selected if it is still a tab, else the first is.
    @objc(setViewControllers:animated:) func setViewControllers(_ viewControllers: [UIViewController]?, animated: Bool) {
        var wanted: [UIViewController] = []
        for controller in viewControllers ?? [] where !wanted.contains(where: { $0 === controller }) { wanted.append(controller) }
        let kept = selectedViewController
        let old = tabs.list ?? []
        let leaving = old.filter { controller in !wanted.contains { $0 === controller } }
        for controller in leaving { controller.willMove(toParent: nil) }
        tabs.list = wanted
        for controller in wanted where !old.contains(where: { $0 === controller }) {
            addChild(controller)
            controller.didMove(toParent: self)
        }
        if let kept, let index = wanted.firstIndex(where: { $0 === kept }) {
            tabs.index = index
        } else {
            tabs.index = wanted.isEmpty ? Int.max : 0
        }
        updateDisplay(animated: animated)
        for controller in leaving {
            if tabs.displayed === controller {
                controller.viewIfLoaded?.removeFromSuperview()
                tabs.displayed = nil
            }
            controller.removeFromParent()
        }
    }

    /// The position of the selected tab; the largest integer (as `NSNotFound`) with no tabs.
    @objc var selectedIndex: UInt {
        get { UInt(tabs.index) }
        set {
            guard newValue < UInt(tabs.list?.count ?? 0) else { return }
            tabs.index = Int(newValue)
            updateDisplay(animated: false)
        }
    }

    /// The selected controller. Setting a controller that is not a tab raises an exception.
    @objc var selectedViewController: UIViewController? {
        get {
            guard let list = tabs.list, list.indices.contains(tabs.index) else { return nil }
            return list[tabs.index]
        }
        set {
            guard let newValue else { return }
            guard let index = tabs.list?.firstIndex(where: { $0 === newValue }) else {
                NSException(name: .invalidArgumentException,
                            reason: "only a view controller in the tab bar controller's list of view controllers can be selected",
                            userInfo: nil).raise()
                return
            }
            selectedIndex = UInt(index)
        }
    }

    /// Does what choosing a tab does: asks the delegate, selects, then tells the delegate. Choosing the
    /// tab that is selected already takes a navigation controller there back to its root.
    @objc(_compatUserSelectIndex:) func _compatUserSelect(_ index: UInt) -> Bool {
        guard let list = tabs.list, index < UInt(list.count) else { return false }
        let controller = list[Int(index)]
        if !(delegate?.tabBarController?(self, shouldSelect: controller) ?? true) { return false }
        if Int(index) == tabs.index {
            _ = (controller as? UINavigationController)?.popToRootViewController(animated: false)
        } else {
            selectedIndex = index
        }
        delegate?.tabBarController?(self, didSelect: controller)
        return true
    }

    /// Only the selected controller takes part in this one's appearance.
    @objc(_compatAppearingChildren) public override func _compatAppearingChildren() -> [UIViewController] {
        tabs.displayed.map { [$0] } ?? []
    }

    /// As the controller is about to appear, the selected controller's view is put in place.
    @objc(viewWillAppear:) public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        install(selectedViewController)
    }
}

extension UITabBarController {
    /// Puts a controller's view in this one, in place of the view that was there.
    @nonobjc fileprivate func install(_ selected: UIViewController?) {
        if let shown = tabs.displayed, shown !== selected { shown.viewIfLoaded?.removeFromSuperview() }
        tabs.displayed = selected
        guard let selected else { return }
        let content = selected.view!
        guard let container = viewIfLoaded else { return }
        content.frame = container.bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if content.superview !== container { container.addSubview(content) }
    }

    /// Loads the selected controller's view, and while this controller is on screen swaps what is shown,
    /// with the appearance of the two controllers.
    @nonobjc fileprivate func updateDisplay(animated: Bool) {
        let selected = selectedViewController
        selected?.loadViewIfNeeded()
        guard isViewAppeared, tabs.displayed !== selected else { return }
        let old = tabs.displayed
        old?._compatDisappear(animated: animated)
        install(selected)
        selected?._compatAppear(animated: animated)
    }
}

@objc(UITabBarControllerItem) @implementation
extension UIViewController {
    /// The nearest tab bar controller above this one, itself if it is one.
    @objc var tabBarController: UITabBarController? {
        var current: UIViewController? = self
        while let controller = current {
            if let found = controller as? UITabBarController { return found }
            current = controller.parent
        }
        return nil
    }
}

/// A tab bar controller's values, in an object of their own.
final class TabRecord {
    var list: [UIViewController]?
    var index = Int.max
    var displayed: UIViewController?
}
