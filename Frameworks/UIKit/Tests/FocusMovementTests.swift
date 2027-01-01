import Foundation
import UIKit

// Focus movement. The system's focus engine works only in a program in front, so how focus moves is checked
// against the documentation; the values UIKit's own views give were observed on Mac Catalyst 27.0.

/// A view that can have focus, logs what it is asked and told, and can refuse.
private final class FocusView: UIView {
    static var log: [String] = []
    let name: String
    var allows = true
    var focusable = true
    var prefers: [any UIFocusEnvironment] = []
    init(_ name: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat = 40, _ height: CGFloat = 40, group: String? = nil) {
        self.name = name
        super.init(frame: CGRect(x: x, y: y, width: width, height: height))
        focusGroupIdentifier = group
    }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override var canBecomeFocused: Bool { focusable }
    override var canBecomeFirstResponder: Bool { focusable }
    override var preferredFocusEnvironments: [any UIFocusEnvironment] { prefers }
    override func shouldUpdateFocus(in context: UIFocusUpdateContext) -> Bool { FocusView.log.append("should \(name)"); return allows }
    override func didUpdateFocus(in context: UIFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {
        FocusView.log.append("did \(name) \(context.focusHeading.rawValue)")
        coordinator.addCoordinatedAnimations({ FocusView.log.append("animate \(self.name)") }, completion: { FocusView.log.append("done \(self.name)") })
    }
}

@MainActor
func runFocusMovementTests() {
    runFocusValueTests()
    // Focus belongs to a window scene, so the program is launched again with one.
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
    let a = FocusView("a", 0, 0, group: "one"), b = FocusView("b", 60, 0, group: "one"), c = FocusView("c", 0, 100, group: "two"), d = FocusView("d", 60, 100, group: "two")
    for view in [a, b, c, d] { controller.view.addSubview(view) }

    check(system.focusedItem == nil, "nothing has focus at first")
    controller.setNeedsFocusUpdate()
    controller.updateFocusIfNeeded()
    check(system.focusedItem == nil, "an environment without the focused item cannot ask for an update")
    system.requestFocusUpdate(to: b)
    check(system.focusedItem == nil, "a request waits for the next update")
    var told: [String] = []
    let observer = NotificationCenter.default.addObserver(forName: UIFocusSystem.didUpdateNotification, object: system, queue: nil) { note in
        MainActor.assumeIsolated {
            let context = note.userInfo?[UIFocusSystem.focusUpdateContextUserInfoKey] as? UIFocusUpdateContext
            told.append((context?.nextFocusedItem as? FocusView)?.name ?? "none")
        }
    }
    system.updateFocusIfNeeded()
    check(system.focusedItem === b && b.isFocused && !a.isFocused, "the update gives the item focus")
    check(FocusView.log == ["should b", "did b 0", "animate b", "done b"], "it is asked, told, and animated along: \(FocusView.log)")
    check(b.isFirstResponder, "the first responder goes with focus")

    var time = 5000.0
    func press(_ usage: UIKeyboardHIDUsage, _ modifiers: UIKeyModifierFlags = []) -> (any UIFocusItem)? {
        time += 1
        FocusView.log = []
        if usage == .keyboardTab { Key.tap(.keyboardTab, "\t", modifiers, at: time) } else { Key.arrow(usage, at: time) }
        return system.focusedItem
    }
    check(press(.keyboardLeftArrow) === a, "an arrow moves focus that way")
    check(FocusView.log.prefix(4) == ["should b", "should a", "did b 4", "did a 4"], "the item losing it is asked and told first, with the heading: \(FocusView.log)")
    var failed = 0
    let failure = NotificationCenter.default.addObserver(forName: UIFocusSystem.movementDidFailNotification, object: system, queue: nil) { _ in failed += 1 }
    check(press(.keyboardDownArrow) === a && failed == 1, "an arrow stays in the focus group, and a move that fails is told")
    check(press(.keyboardTab) === c, "Tab goes to the next group")
    check(press(.keyboardRightArrow) === d && press(.keyboardTab, .shift) === a, "Shift and Tab to the one before, at the item that had focus last")
    check(press(.keyboardTab) === d, "and back to where it was")
    b.focusGroupPriority = .prioritized
    check(press(.keyboardTab) === b, "an item can ask for more than having been last")
    c.allows = false
    d.allows = false
    check(press(.keyboardTab) === b && b.isFocused, "an environment can refuse a move")
    c.allows = true
    d.allows = true
    check(told == ["b", "a", "c", "d", "a", "d", "b"], "observers hear of each move: \(told)")

    // A guide between groups.
    let guide = UIFocusGuide()
    controller.view.addLayoutGuide(guide)
    let holder = FocusView("holder", 0, 200, 200, 40, group: "one")
    holder.focusable = false
    controller.view.addSubview(holder)
    holder.addLayoutGuide(guide)
    NSLayoutConstraint.activate([guide.leadingAnchor.constraint(equalTo: holder.leadingAnchor), guide.topAnchor.constraint(equalTo: holder.topAnchor),
                                 guide.widthAnchor.constraint(equalToConstant: 200), guide.heightAnchor.constraint(equalToConstant: 40)])
    window.layoutIfNeeded()
    guide.preferredFocusEnvironments = [c]
    check(press(.keyboardDownArrow) === c, "a guide leads to what it prefers: \(guide.layoutFrame) \(UIFocusDebugger.status().description)")

    // Requests follow what environments prefer.
    holder.prefers = [d]
    system.requestFocusUpdate(to: holder)
    system.updateFocusIfNeeded()
    check(system.focusedItem === d, "a request follows the preferred environments")
    check(UIFocusDebugger.simulateFocusUpdateRequest(from: holder).description.contains("would move focus to"), "the debugger can say so")
    check(UIFocusDebugger.checkFocusability(for: d).description.contains("can become focused"), "and that an item can have focus")
    check(UIFocusDebugger.status().description.contains("The focused item is"), "and what has it: \(UIFocusDebugger.status().description)")
    d.isUserInteractionEnabled = false
    system.requestFocusUpdate(to: d)
    system.updateFocusIfNeeded()
    check(!UIFocusDebugger.checkFocusability(for: d).description.contains("can become focused"), "an item that takes no touches cannot")
    d.isUserInteractionEnabled = true
    system.requestFocusUpdate(to: a)
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    check(system.focusedItem === a, "a request is carried out by itself")
    a.removeFromSuperview()
    check(system.focusedItem == nil, "an item that leaves the window loses focus")

    // An item scrolled out of sight is scrolled in.
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 250, width: 200, height: 100))
    scroll.contentSize = CGSize(width: 200, height: 1000)
    let near = FocusView("near", 0, 0), far = FocusView("far", 0, 500)
    scroll.addSubview(near)
    scroll.addSubview(far)
    controller.view.addSubview(scroll)
    system.requestFocusUpdate(to: near)
    system.updateFocusIfNeeded()
    check(press(.keyboardDownArrow) === far, "items out of sight in a scroll view can have focus")
    // Scrolling goes by the latest time seen, which other tests have put far ahead.
    app._compatAdvanceTime(to: 1e7)
    check(scroll.contentOffset.y == 440, "and are scrolled into view: \(scroll.contentOffset)")

    // Tab goes through text fields, which have focus of their own.
    let first = UITextField(frame: CGRect(x: 250, y: 0, width: 100, height: 30)), second = UITextField(frame: CGRect(x: 250, y: 50, width: 100, height: 30))
    let form = UIViewController()
    form.view.addSubview(first)
    form.view.addSubview(second)
    window.rootViewController = form
    _ = first.becomeFirstResponder()
    Key.tap(.keyboardTab, "\t", at: 6000)
    check(second.isFirstResponder && second.isFocused && first.text == "", "Tab in a text field goes to the next")
    Key.tap(.keyboardA, "a", at: 6001)
    check(second.text == "a", "which takes the typing")

    // Focus follows the first responder, as it moves when a field is tapped.
    let fields = (0..<4).map { UITextField(frame: CGRect(x: 0, y: 100 + 50 * CGFloat($0), width: 100, height: 30)) }
    let tapped = UIViewController()
    fields.forEach(tapped.view.addSubview)
    window.rootViewController = tapped
    _ = fields[0].becomeFirstResponder()
    Key.tap(.keyboardTab, "\t", at: 6100)
    check(fields[1].isFocused && fields[1].isFirstResponder, "Tab goes to the second field")
    _ = fields[2].becomeFirstResponder()
    check(fields[2].isFocused && !fields[1].isFocused, "a field that becomes first responder takes focus along")
    Key.tap(.keyboardTab, "\t", at: 6101)
    check(fields[3].isFocused && fields[3].isFirstResponder, "and Tab goes on from it: \(fields.map(\.isFocused))")

    // Nor does an environment that keeps focus where it is lead Tab astray.
    let keeper = FocusView("keeper", 0, 300, group: "keeper")
    tapped.view.addSubview(keeper)
    system.requestFocusUpdate(to: keeper)
    system.updateFocusIfNeeded()
    keeper.allows = false
    _ = fields[1].becomeFirstResponder()
    check(keeper.isFocused && fields[1].isFirstResponder, "focus can be kept from following")
    keeper.allows = true
    Key.tap(.keyboardTab, "\t", at: 6102)
    check(fields[2].isFocused, "Tab goes from the first responder all the same: \(fields.map(\.isFocused))")

    // The text between a date picker's fields is passed over.
    let dates = UIViewController(), picker = UIDatePicker()
    picker.datePickerMode = .date
    picker.preferredDatePickerStyle = .compact
    picker.locale = Locale(identifier: "en_US")
    picker.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
    dates.view.addSubview(picker)
    window.rootViewController = dates
    window.layoutIfNeeded()
    let parts = picker.subviews.compactMap { $0 as? UITextField }
    guard parts.count == 5 else { return check(false, "a compact date has five parts: \(parts.count)") }
    _ = parts[0].becomeFirstResponder()
    Key.tap(.keyboardTab, "\t", at: 6200)
    check(parts[2].isFirstResponder && parts[2].isFocused && !parts[1].canBecomeFocused, "Tab goes from the month to the day: \(parts.map(\.isFirstResponder))")
    Key.arrow(.keyboardRightArrow, at: 6201)
    check(parts[4].isFirstResponder && parts[4].isFocused, "and an arrow to the year, with focus")

    runGuideLoopTests(window, system)
    NotificationCenter.default.removeObserver(observer)
    NotificationCenter.default.removeObserver(failure)
    window.isHidden = true
}

/// Guides that lead back to where they are come to an end.
@MainActor
private func runGuideLoopTests(_ window: UIWindow, _ system: UIFocusSystem) {
    let controller = UIViewController()
    window.rootViewController = controller
    let panels = [0, 200].map { x in UIView(frame: CGRect(x: x, y: 0, width: 150, height: 200)) }
    let left = FocusView("left", 0, 0, group: "panels"), right = FocusView("right", 0, 100, group: "panels")
    panels[0].addSubview(left)
    panels[1].addSubview(right)
    for (panel, other) in [(panels[0], panels[1]), (panels[1], panels[0])] {
        panel.focusGroupIdentifier = "panels"
        controller.view.addSubview(panel)
        addGuide(to: panel, leadingTo: other)
    }
    window.layoutIfNeeded()
    system.requestFocusUpdate(to: left)
    system.updateFocusIfNeeded()
    Key.arrow(.keyboardRightArrow, at: 6300)
    check(right.isFocused, "of two panels whose guides lead to each other, one leads to the other: \(UIFocusDebugger.status().description)")

    let own = UIViewController()
    window.rootViewController = own
    let only = FocusView("only", 0, 0)
    own.view.addSubview(only)
    addGuide(to: own.view, leadingTo: own.view)
    window.layoutIfNeeded()
    system.requestFocusUpdate(to: own)
    system.updateFocusIfNeeded()
    check(only.isFocused, "a guide may lead to the view it is in")
    Key.arrow(.keyboardDownArrow, at: 6301)
    check(only.isFocused, "which is no way out of the only item")
}

/// Fills a view with a focus guide.
@MainActor
private func addGuide(to view: UIView, leadingTo target: UIView) {
    let guide = UIFocusGuide()
    view.addLayoutGuide(guide)
    NSLayoutConstraint.activate([guide.leadingAnchor.constraint(equalTo: view.leadingAnchor), guide.topAnchor.constraint(equalTo: view.topAnchor),
                                 guide.widthAnchor.constraint(equalTo: view.widthAnchor), guide.heightAnchor.constraint(equalTo: view.heightAnchor)])
    guide.preferredFocusEnvironments = [target]
}

@MainActor
private func runFocusValueTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
    func shown<V: UIView>(_ view: V) -> V { window.addSubview(view); return view }
    let field = UITextField()
    check(!field.canBecomeFocused && !UITextView().canBecomeFocused && !UISearchTextField().canBecomeFocused, "nothing outside a window can have focus")
    check(shown(field).canBecomeFocused && shown(UITextView()).canBecomeFocused && shown(UISearchTextField()).canBecomeFocused, "text fields and text views in one can")
    field.isEnabled = false
    check(!field.canBecomeFocused, "but not a disabled field")
    check(!shown(UIButton()).canBecomeFocused && !shown(UISwitch()).canBecomeFocused && !shown(UIScrollView()).canBecomeFocused
          && !shown(UITableView()).canBecomeFocused, "no other control or scroll view can")
    check(!UITextView().isTransparentFocusItem && !UITableView().isTransparentFocusItem && field.isTransparentFocusItem && UIButton().isTransparentFocusItem,
          "text views and tables are not transparent")
    check(field.focusItemDeferralMode == .always && UITextView().focusItemDeferralMode == .always && UIButton().focusItemDeferralMode == .automatic, "text always defers")
    let button = UIButton()
    let address = String(describing: Unmanaged.passUnretained(button).toOpaque())
    check(button.focusGroupIdentifier == nil && UIScrollView().focusGroupIdentifier == nil, "outside a window a control has no group")
    check(shown(button).focusGroupIdentifier == "<UIButton: \(address)>", "in one it is its own group: \(button.focusGroupIdentifier ?? "nil")")
    check(shown(UIScrollView()).focusGroupIdentifier != nil && shown(UILabel()).focusGroupIdentifier == nil && shown(UIDatePicker()).focusGroupIdentifier == nil
          && shown(UIPickerView()).focusGroupIdentifier == nil, "and so is a scroll view, but not other views")
    button.focusGroupIdentifier = "mine"
    check(button.focusGroupIdentifier == "mine", "a control takes another group")
    button.focusGroupIdentifier = nil
    check(button.focusGroupIdentifier == nil, "or none, for good")
    check(UITextField().focusEffect == nil && UITextView().focusEffect == nil && UISegmentedControl().focusEffect == nil, "text and segments have no effect")
    check(UISearchTextField().focusEffect is UIFocusHaloEffect && UIButton().focusEffect != nil && !(UIButton().focusEffect is UIFocusHaloEffect),
          "a search field has a ring, a button a plain effect")
    let ringed = UITextField()
    ringed.focusEffect = UIFocusHaloEffect.effect()
    check(ringed.focusEffect is UIFocusHaloEffect, "a field takes one")
}
