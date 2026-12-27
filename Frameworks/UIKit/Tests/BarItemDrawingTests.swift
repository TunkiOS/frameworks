import Foundation
import UIKit

// Bar items as they are drawn, what bars are told of drags held over them, and their hints. "(system)" marks what was
// read on Mac Catalyst 27.0; the system draws its bars on glass, so where a badge or an image goes is this
// implementation's.

@MainActor private func drawn(_ view: UIView) -> UIImage {
    view.layoutIfNeeded()
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { context in
        UIColor.white.setFill()
        context.fill(view.bounds)
        view.draw(view.bounds)
    }
}

/// Where a bar has an item.
@MainActor private func place(_ item: UIBarButtonItem, _ view: UIView) -> CGRect { item.frame(in: view) ?? .null }

/// How many pixels of a frame have a color.
private func count(_ image: UIImage, _ frame: CGRect, _ color: [Int]) -> Int {
    var found = 0
    for y in Int(max(0, frame.minY))..<Int(min(image.size.height, frame.maxY)) {
        for x in Int(max(0, frame.minX))..<Int(min(image.size.width, frame.maxX)) where near(pixel(image, x, y), color, 12) { found += 1 }
    }
    return found
}

private func square(_ side: CGFloat, _ color: UIColor = .black) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
        color.setFill()
        context.fill(CGRect(x: 0, y: 0, width: side, height: side))
    }
}

private let red = [255, 0, 0, 255], green = [0, 255, 0, 255], blue = [0, 0, 255, 255]

@MainActor func runBarItemDrawingTests() {
    runTabItemDrawingTests()
    runButtonItemDrawingTests()
    runOldBarLookTests()
}

@MainActor private func runTabItemDrawingTests() {
    let bar = UITabBar(frame: CGRect(x: 0, y: 0, width: 300, height: 64))
    bar.overrideUserInterfaceStyle = .light
    bar.tintColor = .red
    bar.unselectedItemTintColor = .blue
    let first = UITabBarItem(title: nil, image: square(20), tag: 0), second = UITabBarItem(title: nil, image: square(20), tag: 1)
    let third = UITabBarItem(title: nil, image: square(20, .green).withRenderingMode(.alwaysOriginal), tag: 2)
    bar.items = [first, second, third]
    bar.selectedItem = first
    let left = CGRect(x: 0, y: 0, width: 100, height: 64), middle = left.offsetBy(dx: 100, dy: 0), right = left.offsetBy(dx: 200, dy: 0)
    var image = drawn(bar)
    check(count(image, left, red) >= 390 && count(image, middle, blue) >= 390, "images are in the tint, the others' in theirs: \(count(image, left, red)) \(count(image, middle, blue))")
    check(count(image, right, green) >= 390, "an original image keeps its colors: \(count(image, right, green))")

    second.selectedImage = square(30)
    bar.selectedItem = second
    image = drawn(bar)
    check(count(image, middle, red) >= 890 && count(image, left, blue) >= 390, "the selected image shows while selected: \(count(image, middle, red))")
    first.isEnabled = false
    image = drawn(bar)
    check(count(image, left, blue) == 0, "an item that is off is dim")
    first.isEnabled = true

    first.badgeValue = "8"
    first.badgeColor = .green
    image = drawn(bar)
    check(count(image, left, green) > 100, "a badge is in its color: \(count(image, left, green))")
    first.badgeValue = nil
    check(count(drawn(bar), left, green) == 0, "and goes with its text")

    bar.selectionIndicatorImage = square(60, .green)
    image = drawn(bar)
    check(count(image, middle, green) > 2000 && count(image, left, green) == 0, "the indicator is behind the selected item: \(count(image, middle, green))")
    bar.selectionIndicatorImage = nil

    // A change of an item shows on the bar.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 64))
    window.addSubview(bar)
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    func onScreen() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: bar.bounds.size, format: format).image { _ in _ = bar.drawHierarchy(in: bar.bounds, afterScreenUpdates: true) }
    }
    check(count(onScreen(), left, green) == 0, "nothing green on screen")
    first.image = square(20, .green).withRenderingMode(.alwaysOriginal)
    check(count(onScreen(), left, green) >= 300, "a new image shows at once: \(count(onScreen(), left, green)) \(pixel(onScreen(), 50, 32))")
    window.isHidden = true
}

@MainActor private func runButtonItemDrawingTests() {
    let bar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    bar.overrideUserInterfaceStyle = .light
    bar.tintColor = .red
    let item = UIBarButtonItem(image: square(20), style: .plain, target: nil, action: nil)
    let space = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
    let tinted = UIBarButtonItem(image: square(20), style: .plain, target: nil, action: nil)
    tinted.tintColor = .blue
    bar.items = [item, space, tinted]
    let left = CGRect(x: 0, y: 0, width: 150, height: 44), right = left.offsetBy(dx: 150, dy: 0)
    var image = drawn(bar)
    check(count(image, left, red) >= 390 && count(image, right, blue) >= 390, "images are in the bar's tint or the item's: \(count(image, left, red)) \(count(image, right, blue))")
    item.title = "A long title"
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    window.addSubview(bar)
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    check(place(item, bar).width == 36, "an item with an image shows no title (system): \(place(item, bar))")
    let add = UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)
    let loose = UIBarButtonItem(title: "x", style: .plain, target: nil, action: nil)
    check(place(loose, bar) == .zero, "an item in no bar has no place (system)")
    bar.items = [add, space, item]
    window.layoutIfNeeded()
    check(place(add, bar).width >= 30, "a system item has its picture's room: \(place(add, bar))")
    // The strokes of a symbol are thin, and lighter at their sides.
    let plus = drawn(bar), strokes = (0..<44).reduce(0) { sum, y in sum + (0..<100).filter { x in let p = pixel(plus, x, y); return p[0] > 200 && p[1] < 170 }.count }
    check(strokes > 10, "and is drawn: \(strokes)")
    item.isEnabled = false
    check(count(drawn(bar), right, red) == 0, "an item that is off is dim")
    item.isEnabled = true
    item.isSelected = true
    image = drawn(bar)
    check(count(image, right, red) > 700, "a selected one is on its tint: \(count(image, right, red))")
    item.isSelected = false
    item.setBackgroundImage(square(36, .green), for: .normal, barMetrics: .default)
    check(count(drawn(bar), right, green) > 500, "a background is behind the image: \(count(drawn(bar), right, green))")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        item.setBackgroundImage(nil, for: .normal, barMetrics: .default)
        item.badge = .count(3)
        item.badge?.backgroundColor = .green
        check(count(drawn(bar), right, green) > 100, "a badge shows over it: \(count(drawn(bar), right, green))")
    }
    window.isHidden = true

    // The same in a navigation bar, with the look of the prominent item.
    let top = UINavigationBar(frame: CGRect(x: 0, y: 0, width: 300, height: 54))
    top.overrideUserInterfaceStyle = .light
    top.tintColor = .red
    let look = UINavigationBarAppearance()
    look.configureWithTransparentBackground()
    look.doneButtonAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.blue, .font: UIFont.boldSystemFont(ofSize: 30)]
    top.standardAppearance = look
    let page = UINavigationItem(title: nil as String? ?? "")
    let done = UIBarButtonItem(title: "HHH", style: .done, target: nil, action: nil), plain = UIBarButtonItem(title: "HHH", style: .plain, target: nil, action: nil)
    page.leftBarButtonItems = [plain]
    page.rightBarButtonItems = [done]
    top.items = [page]
    image = drawn(top)
    check(count(image, CGRect(x: 0, y: 0, width: 150, height: 54), red) > 20, "a plain item has the tint")
    check(count(image, CGRect(x: 150, y: 0, width: 150, height: 54), blue) > 60, "a prominent one its own look: \(count(image, CGRect(x: 150, y: 0, width: 150, height: 54), blue))")
}

@MainActor private func runOldBarLookTests() {
    for bar in [UITabBar(), UIToolbar(), UINavigationBar()] as [UIView] {
        bar.frame = CGRect(x: 0, y: 0, width: 100, height: 60)
        let name = "\(type(of: bar))", at = CGRect(x: 0, y: 0, width: 100, height: 60)
        func set(_ background: UIImage?, _ shadow: UIImage?, _ style: UIBarStyle) {
            if let bar = bar as? UITabBar { bar.backgroundImage = background; bar.shadowImage = shadow; bar.barStyle = style }
            if let bar = bar as? UIToolbar { bar.setBackgroundImage(background, forToolbarPosition: .any, barMetrics: .default); bar.setShadowImage(shadow, forToolbarPosition: .any); bar.barStyle = style }
            if let bar = bar as? UINavigationBar { bar.setBackgroundImage(background, for: .default); bar.shadowImage = shadow; bar.barStyle = style }
        }
        set(square(10, .red), square(4, .green), .default)
        let image = drawn(bar)
        check(count(image, at, red) > 5000 && count(image, at, green) == 400, "\(name) draws an old background and its shadow: \(count(image, at, red)) \(count(image, at, green))")
        set(nil, nil, .black)
        check(count(drawn(bar), at, [0, 0, 0, 255]) > 5000, "\(name) is black in the black style")
    }
}

@MainActor func runBarSpringLoadingTests() {
    let bar = UITabBar(), first = UITabBarItem(title: "a", image: nil, tag: 0), second = UITabBarItem(title: "b", image: nil, tag: 1)
    let button = UIBarButtonItem(title: "x", style: .plain, target: nil, action: nil)
    check(!bar.isSpringLoaded && !first.isSpringLoaded && !button.isSpringLoaded, "bars and items do not spring open at first (system)")
    bar.items = [first]
    bar.isSpringLoaded = true
    check(first.isSpringLoaded, "a bar's value is its items' (system)")
    bar.items = [first, second]
    check(second.isSpringLoaded, "also of one added later (system)")
    bar.items = [first]
    check(second.isSpringLoaded, "which keeps it (system)")
    first.isSpringLoaded = false
    check(bar.isSpringLoaded && !first.isSpringLoaded, "an item can be told otherwise (system)")
    check(!bar.interactions.contains { $0 is UISpringLoadedInteraction }, "the bar lists no interaction for it (system)")

    let tabs = UITabBarController(tabs: ["a", "b", "c"].map { name in UITab(title: name, image: nil, identifier: name) { _ in page(name) } })
    check(tabs.tabs[0].isSpringLoaded && tabs.tabBar.items?[0].isSpringLoaded == true, "a tab springs open, and its item (system)")
    tabs.tabs[0].isSpringLoaded = false
    check(tabs.tabBar.items?[0].isSpringLoaded == false, "which follows it (system)")
    tabs.tabBar.items?[0].isSpringLoaded = true
    check(!tabs.tabs[0].isSpringLoaded, "but not the other way round (system)")
    tabs.tabBar.isSpringLoaded = true
    check(tabs.tabs[0].isSpringLoaded, "the bar's value is the tabs' too (system)")

    // A drag held over an item.
    final class Source: NSObject, UIDragInteractionDelegate {
        func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: any UIDragSession) -> [UIDragItem] {
            [UIDragItem(itemProvider: NSItemProvider(object: "one" as NSString))]
        }
    }
    final class Target: NSObject { var hits = 0; @objc func hit() { hits += 1 } }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 600)), source = Source(), target = Target()
    window.rootViewController = tabs
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    let handle = UIView(frame: CGRect(x: 100, y: 200, width: 100, height: 100)), drag = UIDragInteraction(delegate: source)
    drag.isEnabled = true
    handle.addInteraction(drag)
    window.addSubview(handle)
    let tools = UIToolbar(frame: CGRect(x: 0, y: 300, width: 390, height: 44))
    let springs = UIBarButtonItem(title: "springs", style: .plain, target: target, action: #selector(Target.hit))
    springs.isSpringLoaded = true
    tools.items = [springs]
    window.addSubview(tools)
    window.layoutIfNeeded()
    func hold(_ item: UIBarItem, _ frame: CGRect, at time: TimeInterval) {
        let finger = Finger(window, 150, 250, at: time)
        UIApplication.shared._compatAdvanceTime(to: time + 0.6)
        finger.move(frame.midX, frame.midY, at: time + 1)
        for step in 1...60 { UIApplication.shared._compatAdvanceTime(to: time + 1 + Double(step) / 20) }
        finger.cancel(at: time + 5)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.4))
    }
    let items = tabs.tabBar.items ?? []
    hold(items[2], items[2].frame(in: window) ?? .null, at: 6000)
    check(tabs.selectedIndex == 2, "a drag held over a tab's item selects the tab: \(tabs.selectedIndex)")
    items[1].isSpringLoaded = false
    hold(items[1], items[1].frame(in: window) ?? .null, at: 6010)
    check(tabs.selectedIndex == 2, "but not over one that does not spring open")
    hold(springs, springs.frame(in: window) ?? .null, at: 6020)
    check(target.hits == 1, "over a button it does what a tap does, once: \(target.hits)")
    window.isHidden = true

    // What a bar makes for the drag goes with it.
    weak var made: AnyObject?
    weak var gone: UIToolbar?
    autoreleasepool {
        let passing = UIToolbar(frame: CGRect(x: 0, y: 400, width: 390, height: 44)), item = UIBarButtonItem(title: "springs", style: .plain, target: target, action: #selector(Target.hit))
        item.isSpringLoaded = true
        passing.items = [item]
        window.addSubview(passing)
        window.isHidden = false
        window.layoutIfNeeded()
        hold(item, item.frame(in: window) ?? .null, at: 6030)
        let spring = class_getInstanceVariable(UIToolbar.self, "barSpring").flatMap { object_getIvar(passing, $0) }
        made = spring.flatMap { Mirror(reflecting: $0).children.first { $0.label == "interaction" }?.value as? UISpringLoadedInteraction }
        check(target.hits == 2 && made != nil, "a drag over it has the bar make an interaction")
        gone = passing
        passing.removeFromSuperview()
        window.isHidden = true
    }
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    check(gone == nil && made == nil, "which is let go with the bar: \(String(describing: gone)) \(String(describing: made))")
}

@MainActor func runBarBehaviorTests() {
    let bar = UINavigationBar()
    check(bar.behavioralStyle == .pad && bar.preferredBehavioralStyle == .automatic, "a navigation bar has the iPad's style (system)")
    bar.preferredBehavioralStyle = .mac
    check(bar.behavioralStyle == .pad && bar.preferredBehavioralStyle == .mac, "whatever is preferred (system)")
    let item = UIBarButtonItem(title: "x", style: .plain, target: nil, action: nil), page = UINavigationItem(title: "p")
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        check(!item.isPaddingRemoved, "an item has its padding (system)")
        item.isPaddingRemoved = true
        check(item.isPaddingRemoved, "or not (system)")
        let kept = page.value(forKey: "navigationBarMinimization") as? NSObject
        check(kept != nil && kept?.value(forKey: "minimizationBehavior") as? Int == 0 && kept?.value(forKey: "restorationBehavior") as? Int == 0,
              "a navigation item has a minimization with automatic choices (system)")
        check(page.value(forKey: "navigationBarMinimization") as? NSObject === kept, "the same one each time")
    }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 600, height: 400)), shown = UINavigationBar(frame: CGRect(x: 0, y: 0, width: 600, height: 54))
    window.addSubview(shown)
    window.isHidden = false
    shown.items = [page]
    page.rightBarButtonItem = item
    shown.layoutIfNeeded()
    let own = place(item, shown).width
    item.possibleTitles = ["x", "something much longer"]
    shown.setNeedsLayout()
    shown.layoutIfNeeded()
    check(own > 0 && place(item, shown).width == own, "titles an item may show do not widen it (system): \(own)")
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        func width(_ title: String?, _ side: CGFloat, removed: Bool) -> CGFloat {
            item.title = title
            item.image = title == nil ? square(side) : nil
            item.isPaddingRemoved = removed
            shown.layoutIfNeeded()
            return place(item, shown).width
        }
        check(width(nil, 20, removed: false) == 36 && width(nil, 20, removed: true) == 44, "an image without padding has 44 points (system): \(width(nil, 20, removed: true))")
        check(width(nil, 70, removed: true) == 70, "or its own width (system)")
        check(width("x", 0, removed: true) == 44 && width("abcdefghijkl", 0, removed: true) > 90, "and so has a title (system)")
    }
    if #available(iOS 27.1, macCatalyst 27.1, *) {
        item.axisBehavior = .verticalPreferred
        page.verticalBarCompressionBehavior = .prefersTabBar
        check(item.axisBehavior == .verticalPreferred && page.verticalBarCompressionBehavior == .prefersTabBar, "hints for upright bars are kept")
    }
}
