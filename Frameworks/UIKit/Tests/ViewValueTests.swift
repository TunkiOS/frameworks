import Foundation
import UIKit

// Values that UIKit keeps for whoever asks, a window's aspect-fit guide, and an effect view between rows. Recorded from the
// system's UIKit on Mac Catalyst 27.0.

private func reread<T: NSObject & NSCoding>(_ object: T) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? T
}

@MainActor func runAccessibilityIdentifierTests() {
    let view = UIView(), item = UIBarButtonItem(title: "a", style: .plain, target: nil, action: nil), image = UIImage()
    let action = UIAction(title: "a") { _ in }, tab = UITab(title: "t", image: nil, identifier: "one") { _ in UIViewController() }
    let element = UIAccessibilityElement(accessibilityContainer: view)
    let named: [any UIAccessibilityIdentification & NSObject] = [view, item, image, action, tab, element]
    for object in named {
        check(object.accessibilityIdentifier == nil, "\(type(of: object)) has no identifier at first")
        let name = NSMutableString(string: "name")
        object.accessibilityIdentifier = name as String
        object.setValue(name, forKey: "accessibilityIdentifier")
        name.append("changed")
        check(object.accessibilityIdentifier == "name", "\(type(of: object)) keeps a copy of one")
    }
    check(tab.identifier == "one", "a tab's own identifier is another")

    // Copies of a menu element have it; an image made from another, and an archive, do not.
    check((action.copy() as? UIAction)?.accessibilityIdentifier == "name", "an action's copy")
    let key = UIKeyCommand(input: "k", modifierFlags: .command, action: Selector(("run:")))
    key.accessibilityIdentifier = "key"
    check((key.copy() as? UIKeyCommand)?.accessibilityIdentifier == "key", "a key command's copy")
    let menu = UIMenu(title: "m", children: [])
    menu.accessibilityIdentifier = "menu"
    check(menu.replacingChildren([action]).accessibilityIdentifier == "menu", "a menu with other children")
    check(image.withRenderingMode(.alwaysTemplate).accessibilityIdentifier == nil, "an image made from one with a name")
    check(reread(view)?.accessibilityIdentifier == nil && reread(item)?.accessibilityIdentifier == nil, "an archive leaves it out")

    let inner = UIView()
    view.addSubview(inner)
    check(!view.accessibilityIgnoresInvertColors, "colors are inverted at first")
    view.accessibilityIgnoresInvertColors = true
    check(view.accessibilityIgnoresInvertColors && !inner.accessibilityIgnoresInvertColors, "a view's wish is its own")
    check(reread(view)?.accessibilityIgnoresInvertColors == false, "and is not archived")
}

@MainActor func runKeptValueTests() {
    // Kept, and without effect on the system.
    let label = UILabel()
    label.font = UIFont(name: "Zapfino", size: 20) ?? .systemFont(ofSize: 20)
    label.text = "fight"
    let size = label.intrinsicContentSize
    check(label.sizingRule.rawValue == 0, "a label sizes by its line metrics at first")
    label.sizingRule = .oversize
    check(label.sizingRule == .oversize && label.intrinsicContentSize == size, "another rule is kept and the size stays")

    let responder = UIView()
    check(responder.activityItemsConfiguration == nil, "no activity items at first")
    let items = UIActivityItemsConfiguration(objects: [])
    responder.activityItemsConfiguration = items
    check(responder.activityItemsConfiguration === items, "they are kept")

    let context = NSStringDrawingContext()
    check(context.value(forKey: "minimumTrackingAdjustment") as? Double == 0 && context.value(forKey: "actualTrackingAdjustment") as? Double == 0,
          "no tracking adjustment at first")
    let text = NSAttributedString(string: "tracking", attributes: [.font: UIFont.systemFont(ofSize: 20)])
    let plain = text.boundingRect(with: CGSize(width: 40, height: 40), options: .usesLineFragmentOrigin, context: context)
    context.setValue(-0.5, forKey: "minimumTrackingAdjustment")
    check(context.value(forKey: "minimumTrackingAdjustment") as? Double == -0.5
            && text.boundingRect(with: CGSize(width: 40, height: 40), options: .usesLineFragmentOrigin, context: context) == plain
            && context.value(forKey: "actualTrackingAdjustment") as? Double == 0, "one is kept and not applied")

    // The order of a button's menu reaches the menu's configuration.
    let button = UIButton()
    check(button.preferredMenuElementOrder == .automatic, "a button's menu is in the automatic order at first")
    button.preferredMenuElementOrder = .fixed
    button.menu = UIMenu(title: "", children: [UIAction(title: "a") { _ in }])
    let shown = button.contextMenuInteraction.flatMap { button.contextMenuInteraction($0, configurationForMenuAtLocation: .zero) }
    check(shown?.preferredMenuElementOrder == .fixed, "its menu is shown in the order asked for")

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        var configuration = UIButton.Configuration.plain()
        check(configuration.symbolContentTransition == nil, "no symbol transition at first")
        let other = configuration
        configuration.symbolContentTransition = UISymbolContentTransition(.replace)
        check(configuration.symbolContentTransition != nil && other.symbolContentTransition == nil && configuration != other, "one counts in what is equal")
        button.configuration = configuration
        check(button.configuration?.symbolContentTransition != nil, "and a button's configuration has it")
    }

    // A list content view's configuration through the property Objective-C reads.
    var content = UIListContentConfiguration.cell()
    content.text = "one"
    let list = UIListContentView(configuration: content)
    let object = list.value(forKey: "configuration") as? __UIListContentConfiguration
    check(object?.text == "one", "Objective-C reads the content shown")
    object?.text = "two"
    list.setValue(object, forKey: "configuration")
    check((list.configuration as? UIListContentConfiguration)?.text == "two", "and sets it")
}

@MainActor func runAspectFitGuideTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
    let guide = window.safeAreaAspectFitLayoutGuide
    check(window.safeAreaAspectFitLayoutGuide === guide && guide.owningView === window && window.layoutGuides.contains(guide), "a window has one guide")
    check(guide.identifier == "UIWindowSafeAreaAspectFitLayoutGuide" && guide.aspectRatio == 1, "square at first")
    let safe = window.safeAreaInsets
    let height = 200 - 2 * max(safe.top, safe.bottom)
    check(guide.layoutFrame == CGRect(x: 150 - height / 2, y: 100 - height / 2, width: height, height: height), "around the middle: \(guide.layoutFrame)")

    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    window.addSubview(view)
    NSLayoutConstraint.activate([
        view.leadingAnchor.constraint(equalTo: guide.leadingAnchor), view.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
        view.topAnchor.constraint(equalTo: guide.topAnchor), view.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
    ])
    window.layoutIfNeeded()
    check(view.frame == guide.layoutFrame, "constraints follow it: \(view.frame)")
    guide.aspectRatio = 3
    window.layoutIfNeeded()
    check(guide.layoutFrame == CGRect(x: 0, y: 50, width: 300, height: 100) && view.frame == guide.layoutFrame, "and its ratio: \(view.frame)")
    window.frame.size = CGSize(width: 150, height: 200)
    window.layoutIfNeeded()
    check(guide.layoutFrame == CGRect(x: 0, y: 75, width: 150, height: 50) && view.frame == guide.layoutFrame, "and the window's size: \(view.frame)")
}

private final class Touched: UIView {
    nonisolated(unsafe) static var log: [String] = []
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { Self.log.append("began \(tag) \(touches.count)") }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { Self.log.append("moved \(tag) \(touches.count)") }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { Self.log.append("ended \(tag) \(touches.count)") }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { Self.log.append("cancelled \(tag) \(touches.count)") }
}

private final class TouchedScroll: UIScrollView {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { Touched.log.append("began \(tag) \(touches.count)") }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { Touched.log.append("ended \(tag) \(touches.count)") }
}

/// Which views take several touches from the start, recorded on Mac Catalyst 27.0.
@MainActor func runTouchDefaultTests() {
    let collection = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    for view in [UIScrollView(), UIScrollView(frame: .zero), UITextView(), collection] as [UIView] {
        check(view.isMultipleTouchEnabled, "\(type(of: view)) takes several touches")
    }
    for view in [UITableView(), UITableView(frame: .zero), UITableView(frame: .zero, style: .grouped), UIView(), UIButton(), UISlider(),
                 UITextField(), UILabel(), UICollectionViewCell(), UIWindow()] as [UIView] {
        check(!view.isMultipleTouchEnabled, "\(type(of: view)) takes one touch")
    }
    // An archive keeps a value other than the one a view starts with.
    for (view, value) in [(UIScrollView(), true), (UIScrollView(), false), (UITableView(), true), (UITableView(), false)] {
        view.isMultipleTouchEnabled = value
        let data = try? NSKeyedArchiver.archivedData(withRootObject: view, requiringSecureCoding: false)
        let reader = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
        reader?.requiresSecureCoding = false
        let read = reader?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UIView
        check(read?.isMultipleTouchEnabled == value, "\(type(of: view)) reads back \(value)")
    }
}

/// Follows Apple's documentation of both properties; touches could not be made for the system's UIKit.
@MainActor func runTouchSharingTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    let left = Touched(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), right = Touched(frame: CGRect(x: 100, y: 0, width: 100, height: 100))
    left.tag = 1
    right.tag = 2
    window.addSubview(left)
    window.addSubview(right)
    window.isHidden = false
    var time = 1.0
    func log(_ work: () -> Void) -> [String] { Touched.log = []; work(); return Touched.log }
    func press(_ x: CGFloat) -> UITouch { UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: x, y: 50), timestamp: time, tapCount: 1) }
    // An event has every touch that is down, the ones that did not change too.
    var down: [UITouch] = []
    func deliver() {
        time += 1
        window.sendEvent(UIEvent._compatEvent(withTouches: Set(down), timestamp: time))
        for touch in down where touch.phase == .began || touch.phase == .moved {
            touch._compatUpdate(with: .stationary, windowLocation: touch.location(in: nil), timestamp: time)
        }
        down.removeAll { $0.phase == .ended || $0.phase == .cancelled }
    }
    func send(_ touches: UITouch...) {
        down += touches
        deliver()
    }
    func go(_ phase: UITouch.Phase, _ touches: UITouch...) {
        for touch in touches {
            touch._compatUpdate(with: phase, windowLocation: touch.location(in: nil), timestamp: time)
            deliver()
        }
    }

    // One touch at a time, unless the view takes several.
    var first = press(20), second = press(80), third = press(150)
    check(log { send(first); send(second); send(third) } == ["began 1 1", "began 2 1"], "a view gets one touch: \(Touched.log)")
    check(log { go(.moved, second, first) } == ["moved 1 1"], "and never hears of the other: \(Touched.log)")
    check(log { go(.ended, first, second, third) } == ["ended 1 1", "ended 2 1"], "to its end: \(Touched.log)")
    first = press(20)
    check(log { send(first); go(.ended, first) } == ["began 1 1", "ended 1 1"], "the next touch is its own again")
    left.isMultipleTouchEnabled = true
    first = press(20)
    second = press(80)
    check(log { send(first, second); go(.ended, first, second) } == ["began 1 2", "ended 1 1", "ended 1 1"], "a view that takes several gets both: \(Touched.log)")

    // A scroll view takes several without being told to.
    let scroll = TouchedScroll(frame: left.frame)
    scroll.tag = 3
    window.addSubview(scroll)
    first = press(20)
    second = press(80)
    check(log { send(first); send(second); go(.ended, first, second) } == ["began 3 1", "began 3 1", "ended 3 1", "ended 3 1"],
          "a scroll view gets both: \(Touched.log)")
    scroll.removeFromSuperview()

    // An exclusive view and any other, whichever is first.
    left.isExclusiveTouch = true
    for order in [[20.0, 150.0], [150, 20]] {
        let touches = order.map { press(CGFloat($0)) }
        let tag = order[0] == 20 ? 1 : 2
        check(log { send(touches[0]); send(touches[1]); go(.ended, touches[0], touches[1]) } == ["began \(tag) 1", "ended \(tag) 1"], "one view alone: \(Touched.log)")
    }
    first = press(20)
    second = press(80)
    check(log { send(first); send(second) } == ["began 1 1", "began 1 1"], "an exclusive view still takes several touches of its own")
    go(.ended, first, second)

    // Gesture recognizers get the touches a view does not.
    left.isMultipleTouchEnabled = false
    let tap = UITapGestureRecognizer()
    tap.numberOfTouchesRequired = 2
    left.addGestureRecognizer(tap)
    first = press(20)
    second = press(80)
    send(first)
    send(second)
    check(tap.numberOfTouches == 2, "a recognizer of the view has both: \(tap.numberOfTouches)")
    go(.cancelled, first, second)
}
