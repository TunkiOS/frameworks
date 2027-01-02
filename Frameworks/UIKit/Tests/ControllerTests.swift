import Foundation
import UIKit

// UIViewController: view loading, appearance, containment, presentation, the responder chain,
// and UIWindow.rootViewController.

final class Logged: UIViewController {
    var log: [String] = []
    var custom = false
    var touched = 0
    override init(nibName: String?, bundle: Bundle?) { super.init(nibName: nibName, bundle: bundle) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func loadView() {
        log.append("loadView")
        if custom { view = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 60)) } else { super.loadView() }
    }
    override func viewDidLoad() { super.viewDidLoad(); log.append("didLoad") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); log.append("willAppear \(animated)") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); log.append("didAppear") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); log.append("willDisappear") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); log.append("didDisappear") }
    override func viewWillLayoutSubviews() { log.append("willLayout") }
    override func viewDidLayoutSubviews() { log.append("didLayout") }
    override func willMove(toParent parent: UIViewController?) { log.append("willMove \(parent == nil ? "nil" : "parent")") }
    override func didMove(toParent parent: UIViewController?) { log.append("didMove \(parent == nil ? "nil" : "parent")") }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { touched += 1 }
}

func runControllerTests() {
    // Loading the view.
    let plain = Logged(nibName: "Name", bundle: nil)
    check(plain.nibName == "Name" && plain.nibBundle === Bundle.main, "the nib name is kept, in the program's bundle (system)")
    check(!plain.isViewLoaded && plain.viewIfLoaded == nil && plain.log.isEmpty, "a new controller has no view")
    let loaded = plain.view
    check(plain.isViewLoaded && loaded === plain.viewIfLoaded && plain.log == ["loadView", "didLoad"], "asking for the view loads it, then viewDidLoad")
    check(loaded?.frame == UIScreen.main.bounds, "the default view is the size of the screen")
    _ = plain.view
    plain.loadViewIfNeeded()
    check(plain.log == ["loadView", "didLoad"], "the view loads once")
    check(loaded?._compatOwningResponder() === plain, "the controller owns its view")
    check(loaded?.next === plain, "the next responder of the view is the controller")
    plain.title = "Home"
    check(plain.title == "Home", "the title reads back")
    let own = Logged()
    own.custom = true
    check(own.view.frame.size == CGSize(width: 50, height: 60) && own.log == ["loadView", "didLoad"], "loadView can set the view")
    let swapped = UIView()
    own.view = swapped
    check(own.view === swapped && swapped.next === own, "a view can be set")
    check(loaded?._compatOwningResponder() === plain, "views of other controllers are untouched")
    plain.view = nil
    check(!plain.isViewLoaded && loaded?._compatOwningResponder() == nil, "setting nil unloads the view")

    // A root view controller.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let root = Logged()
    window.rootViewController = root
    check(window.rootViewController === root, "the root controller reads back")
    // Corrected to what was observed: a hidden window does not load its root's view (Mac Catalyst 27.0).
    check(root.log.isEmpty && !root.isViewLoaded, "a hidden window does not load the controller's view or make it appear (system)")
    window.makeKeyAndVisible()
    check(root.view.superview === window && root.view.frame == window.bounds, "its view fills the window")
    check(root.log == ["loadView", "didLoad", "willAppear false"] && !root.isViewAppeared, "it is about to appear (system)")
    check(root.view.autoresizingMask == [.flexibleWidth, .flexibleHeight], "the view follows the window's size")
    root.log = []
    finishChanges()
    root.log.removeAll { $0.hasSuffix("Layout") }
    check(root.log == ["didAppear"] && root.isViewAppeared, "showing the window appears the root controller")
    check(root.next === window && window.next === UIApplication.shared, "the chain goes controller, window, application")
    check(root.view.next === root, "view, then controller")
    let inner = UIView(frame: CGRect(x: 10, y: 10, width: 50, height: 50))
    root.view.addSubview(inner)
    check(inner.next === root.view, "subview, then the root view")

    // Layout hooks.
    root.log = []
    root.view.setNeedsLayout()
    root.view.layoutIfNeeded()
    check(root.log == ["willLayout", "didLayout"], "the controller is told around the layout")

    // Touches the views do not take reach the controller.
    let touch = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 100, y: 300), timestamp: 1, tapCount: 1)
    window.sendEvent(UIEvent._compatEvent(withTouches: [touch], timestamp: 1))
    check(root.touched == 1, "an unhandled touch goes up to the controller")

    // Replacing the root.
    let second = Logged()
    root.log = []
    window.rootViewController = second
    check(root.log == ["willDisappear"] && second.log == ["loadView", "didLoad", "willAppear false"], "both hear what begins (system)")
    finishChanges()
    second.log.removeAll { $0.hasSuffix("Layout") }
    check(root.log == ["willDisappear", "didDisappear"] && !root.isViewAppeared, "the old root disappears")
    check(root.view.superview == nil && second.view.superview === window, "its view is replaced")
    check(second.log == ["loadView", "didLoad", "willAppear false", "didAppear"], "the new root appears in a shown window")
    window.rootViewController = nil
    finishChanges()
    check(window.rootViewController == nil && second.view.superview == nil && second.log.last == "didDisappear", "clearing the root")

    // Containment.
    let parent = Logged(), childA = Logged(), childB = Logged()
    window.rootViewController = parent
    finishChanges()
    parent.log = []
    parent.addChild(childA)
    check(childA.parent === parent && parent.children.count == 1 && childA.log == ["willMove parent"], "addChild makes a child and calls willMove")
    // Corrected to what was observed: a controller says so inside its appearance callbacks only (runParentMoveTests).
    check(!childA.isMovingToParentViewController, "a new child does not say it moves before it appears (Mac Catalyst 27.0)")
    parent.view.addSubview(childA.view)
    childA.didMove(toParent: parent)
    check(childA.log.last == "didMove parent" && childA.next === parent.view, "the child's next responder is its view's superview")
    parent.addChild(childA)
    check(parent.children.count == 1, "adding twice changes nothing")
    parent.addChild(childB)
    check(parent.children.count == 2 && parent.children[0] === childA && parent.children[1] === childB, "children keep their order")
    // A child moved to another parent leaves the first.
    let other = Logged()
    other.addChild(childB)
    check(childB.parent === other && parent.children.count == 1, "adding to a new parent removes from the old")
    check(childB.log.suffix(3) == ["willMove parent", "didMove nil", "willMove parent"], "removing from the old parent calls didMove(nil)")
    // Cycles are refused.
    childA.addChild(parent)
    check(parent.parent == nil && childA.children.isEmpty, "a controller cannot become a child of its own descendant")
    parent.addChild(parent)
    check(parent.parent == nil && !parent.children.contains { $0 === parent }, "a controller cannot be its own child")
    // Appearance goes to children.
    let shown = Logged(), kid = Logged()
    shown.addChild(kid)
    shown.view.addSubview(kid.view)
    shown.log = []; kid.log = []
    shown._compatAppear(animated: true)
    check(shown.log.contains("willAppear true") && kid.log.suffix(2) == ["willAppear true", "didAppear"], "children appear with the parent")
    check(kid.isMovingToParentViewController == false, "a child that appeared is no longer moving in")
    shown._compatDisappear(animated: false)
    check(kid.log.suffix(2) == ["willDisappear", "didDisappear"] && !kid.isViewAppeared, "children disappear with the parent")
    kid.willMove(toParent: nil)
    kid.removeFromParent()
    check(kid.parent == nil && shown.children.isEmpty && kid.log.suffix(2) == ["willMove nil", "didMove nil"], "removeFromParent")
    kid.removeFromParent()
    check(kid.log.last == "didMove nil" && kid.log.filter { $0 == "didMove nil" }.count == 1, "removing a controller with no parent does nothing")

    // Presentation.
    window.rootViewController = nil
    let host = Logged()
    window.rootViewController = host
    finishChanges()
    host.log = []
    let modal = Logged()
    var completed = false
    host.present(modal, animated: true) { completed = true }
    check(host.presentedViewController === modal && modal.presentingViewController === host, "the presented and presenting controllers")
    check(!completed && modal.isBeingPresented && modal.log == ["loadView", "didLoad"], "it goes on in the run loop (system)")
    finishChanges(0.6)
    check(completed, "the completion runs once it is there")
    modal.log.removeAll { $0.hasSuffix("Layout") }
    host.log.removeAll { $0.hasSuffix("Layout") }
    check(modal.view.window === window && modal.presentationController?.containerView?.superview === window && modal.view.superview !== window,
          "the presented view is in the presentation's container, over the window (system)")
    check(modal.log == ["loadView", "didLoad", "willAppear true", "didAppear"], "the presented controller appears")
    check(host.log.isEmpty && host.isViewAppeared, "an automatic (sheet-like) presentation leaves the presenter on screen")
    check(!modal.isBeingPresented, "the presentation is over")
    modal.log = []
    host.dismiss(animated: false, completion: nil)
    check(host.presentedViewController === modal && modal.isBeingDismissed && modal.log.isEmpty, "so does a dismissal (system)")
    finishChanges()
    check(host.presentedViewController == nil && modal.presentingViewController == nil && modal.view.superview == nil, "dismissing")
    check(modal.log == ["willDisappear", "didDisappear"], "the dismissed controller disappears")

    let full = Logged()
    full.modalPresentationStyle = .fullScreen
    host.log = []
    host.present(full, animated: false, completion: nil)
    finishChanges()
    check(host.log == ["willDisappear", "didDisappear"] && !host.isViewAppeared, "a full-screen presentation covers the presenter")
    let third = Logged()
    full.present(third, animated: false, completion: nil)
    finishChanges()
    check(full.presentedViewController === third && full.isViewAppeared, "a presented controller can present")
    host.present(Logged(), animated: false, completion: nil)
    finishChanges()
    check(host.presentedViewController === full, "a controller already presenting refuses another")
    host.log = []
    full.dismiss(animated: false, completion: nil)
    finishChanges()
    check(third.presentingViewController == nil && full.presentedViewController == nil && host.presentedViewController === full, "dismissing from the presented controller dismisses what it presented")
    full.dismiss(animated: false, completion: nil)
    finishChanges()
    host.log.removeAll { $0.hasSuffix("Layout") }
    check(host.presentedViewController == nil && host.log == ["willAppear false", "didAppear"] && host.isViewAppeared, "a presented controller dismisses itself, and the presenter appears again")
    var dismissed = false
    host.dismiss(animated: false) { dismissed = true }
    check(dismissed, "dismissing nothing still completes")
    // Presentation chain unwinds from the bottom.
    let a = Logged(), b = Logged()
    a.modalPresentationStyle = .fullScreen; b.modalPresentationStyle = .fullScreen
    host.present(a, animated: false, completion: nil)
    a.present(b, animated: false, completion: nil)
    host.dismiss(animated: false, completion: nil)
    finishChanges()
    check(host.presentedViewController == nil && a.presentedViewController == nil && host.isViewAppeared && !a.isViewAppeared && !b.isViewAppeared, "dismissing the first dismisses the whole chain")
    check(a.view.superview == nil && b.view.superview == nil, "the views leave the window")
    window.rootViewController = nil
}
