import Foundation
import UIKit

// Appearance proxies: tint colour, the order in which containments and trait
// conditions win, and bar items. Only classes of this file are styled, so no
// other test sees the values.
//
// The view expectations, and the bar item expectations of
// runAppearanceBarItemTests, were recorded from the system's UIKit on Mac
// Catalyst 27.0 and hold there.
//
// The expectations of runAppearanceBarItemDrawingTests are those of a
// navigation bar there, whose labels were read: an item's properties stay as
// the program set them, and its title is drawn with its own attributes over
// those of its proxies, key by key. A toolbar and a tab bar draw nothing of
// it there; the documentation marks their items' setters as appearance
// selectors too, and here they follow them.

private class TintedView: UIView {}
private class TintedSubview: TintedView {}
private class TintBox: UIView {}
private class TintOuter: UIView {}
private class PlainThenTrait: UIView {}
private class TraitThenPlain: UIView {}
private class TraitSubview: PlainThenTrait {}
private class TraitContained: UIView {}
private class TitledItem: UIBarButtonItem {}
private class TitledTabItem: UITabBarItem {}
private class TitledToolbar: UIToolbar {}
private class TitledNavigationBar: UINavigationBar {}

private func foreground(_ attributes: [NSAttributedString.Key: Any]?) -> UIColor? {
    attributes?[.foregroundColor] as? UIColor
}

private func titledItem(_ title: String) -> TitledItem {
    let item = TitledItem()
    item.title = title
    return item
}

private func titledTabItem(_ title: String) -> TitledTabItem {
    let item = TitledTabItem()
    item.title = title
    return item
}

func runAppearanceOrderTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    runAppearanceTintTests(window)
    runAppearanceContainmentOrderTests(window)
    runAppearanceTraitOrderTests(window)
    runAppearanceBarItemTests(window)
    MainActor.assumeIsolated { runAppearanceBarItemDrawingTests(window) }
}

private func runAppearanceTintTests(_ window: UIWindow) {
    TintedView.appearance().tintColor = .red
    check(TintedView.appearance().tintColor == .red, "a proxy answers the tint it recorded")

    let fresh = TintedView()
    check(fresh.tintColor != .red, "a view outside a window keeps its own tint")
    window.addSubview(fresh)
    check(fresh.tintColor == .red, "a view takes its proxy's tint on entering a window")

    let parent = TintedView(), child = UIView()
    parent.addSubview(child)
    window.addSubview(parent)
    check(child.tintColor == .red, "an unstyled subview inherits the tint its superview took")

    let direct = TintedView()
    direct.tintColor = .blue
    window.addSubview(direct)
    check(direct.tintColor == .blue, "a tint the program set before entering a window is kept")

    let cleared = TintedView()
    cleared.tintColor = nil
    window.addSubview(cleared)
    check(cleared.tintColor != .red, "setting the tint to nil also keeps the proxy's tint away")

    let reset = TintedView()
    window.addSubview(reset)
    reset.tintColor = .green
    reset.removeFromSuperview()
    window.addSubview(reset)
    check(reset.tintColor == .green, "a tint set after the proxy's is kept when the view comes back")

    let hosted = TintedView(), host = UIView()
    host.addSubview(hosted)
    check(hosted.tintColor != .red, "a view in a superview outside a window is not styled yet")
    window.addSubview(host)
    check(hosted.tintColor == .red, "it is styled when the superview enters the window")

    TintedView.appearance().tintColor = .white
    let replaced = TintedView()
    window.addSubview(replaced)
    check(replaced.tintColor == .white, "setting a proxy's property again replaces the value")
}

private func runAppearanceContainmentOrderTests(_ window: UIWindow) {
    TintedView.appearance(whenContainedInInstancesOf: [TintBox.self]).tintColor = .purple
    TintedView.appearance(whenContainedInInstancesOf: [TintOuter.self]).tintColor = .yellow

    let outer = TintOuter(), box = TintBox(), view = TintedView()
    outer.addSubview(box)
    box.addSubview(view)
    window.addSubview(outer)
    check(view.tintColor == .yellow, "the container found farther out wins over a nearer one")

    let boxOutside = TintBox(), outerInside = TintOuter(), inverted = TintedView()
    boxOutside.addSubview(outerInside)
    outerInside.addSubview(inverted)
    window.addSubview(boxOutside)
    check(inverted.tintColor == .purple, "which container wins follows the nesting, not the order of setting")

    TintedView.appearance(whenContainedInInstancesOf: [TintBox.self, TintOuter.self]).tintColor = .cyan
    let chainOuter = TintOuter(), chainBox = TintBox(), chained = TintedView()
    chainOuter.addSubview(chainBox)
    chainBox.addSubview(chained)
    window.addSubview(chainOuter)
    check(chained.tintColor == .cyan, "a matching chain of containers wins over a single container")

    TintedView.appearance(whenContainedInInstancesOf: [TintOuter.self, TintBox.self]).tintColor = .magenta
    let againOuter = TintOuter(), againBox = TintBox(), again = TintedView()
    againOuter.addSubview(againBox)
    againBox.addSubview(again)
    window.addSubview(againOuter)
    check(again.tintColor == .cyan, "a chain listed outermost first does not match")
    let otherBox = TintBox(), otherOuter = TintOuter(), other = TintedView()
    otherBox.addSubview(otherOuter)
    otherOuter.addSubview(other)
    window.addSubview(otherBox)
    check(other.tintColor == .magenta, "it matches the nesting its innermost-first list names")

    TintedSubview.appearance().tintColor = .orange
    let inBox = TintBox(), sub = TintedSubview()
    inBox.addSubview(sub)
    window.addSubview(inBox)
    check(sub.tintColor == .purple, "a superclass's contained tint wins over a subclass's plain one")
    let plainSub = TintedSubview()
    window.addSubview(plainSub)
    check(plainSub.tintColor == .orange, "outside the container the subclass's own tint applies")

    let directBox = TintBox(), direct = TintedView()
    direct.tintColor = .brown
    directBox.addSubview(direct)
    window.addSubview(directBox)
    check(direct.tintColor == .brown, "a tint the program set wins over a contained one")

    TitledToolbar.appearance().barTintColor = .gray
    let bar = TitledToolbar()
    window.addSubview(bar)
    check(bar.barTintColor == .gray, "a bar takes its proxy's bar tint")
}

// Recorded from the system's UIKit on Mac Catalyst 27.0: a proxy whose trait
// collection the view's traits contain wins over the class's plain proxy,
// whichever was set first, and loses to a subclass's plain proxy and to a
// contained one.
private func runAppearanceTraitOrderTests(_ window: UIWindow) {
    let traits = UITraitCollection(userInterfaceStyle: window.traitCollection.userInterfaceStyle)

    PlainThenTrait.appearance().tintColor = .red
    PlainThenTrait.appearance(for: traits).tintColor = .blue
    let later = PlainThenTrait()
    window.addSubview(later)
    check(later.tintColor == .blue, "a matching trait proxy wins over a plain one set before it")

    TraitThenPlain.appearance(for: traits).tintColor = .blue
    TraitThenPlain.appearance().tintColor = .red
    let earlier = TraitThenPlain()
    window.addSubview(earlier)
    check(earlier.tintColor == .blue, "a matching trait proxy wins over a plain one set after it")

    TraitSubview.appearance().tintColor = .green
    let sub = TraitSubview()
    window.addSubview(sub)
    check(sub.tintColor == .green, "a subclass's plain tint wins over a superclass's trait one")

    TraitContained.appearance(for: traits).tintColor = .blue
    TraitContained.appearance(whenContainedInInstancesOf: [TintBox.self]).tintColor = .yellow
    let box = TintBox(), contained = TraitContained()
    box.addSubview(contained)
    window.addSubview(box)
    check(contained.tintColor == .yellow, "a contained tint wins over a trait one")
}

// Bar item checks that also hold on the system's UIKit on Mac Catalyst 27.0.
private func runAppearanceBarItemTests(_ window: UIWindow) {
    TitledItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.red], for: .normal)
    TitledItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.green], for: .highlighted)
    check(foreground(TitledItem.appearance().titleTextAttributes(for: .normal)) == .red,
          "a bar item proxy answers the attributes it recorded for a state")
    check(TitledItem.appearance().titleTextAttributes(for: .disabled) == nil,
          "a bar item proxy answers nil for a state it did not record")

    let outside = titledItem("O")
    let outsideBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    outsideBar.items = [outside]
    check(outside.titleTextAttributes(for: .normal) == nil, "an item in a bar outside a window is not styled")

    let direct = titledItem("B")
    direct.setTitleTextAttributes([.foregroundColor: UIColor.blue], for: .normal)
    let directBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    directBar.items = [direct]
    window.addSubview(directBar)
    check(foreground(direct.titleTextAttributes(for: .normal)) == .blue, "attributes the program set for a state are kept")

    // Views' `setTintColor:` is already recorded above; a bar item's is another class's method.
    TitledItem.appearance().tintColor = .red
    let ownTint = titledItem("I")
    ownTint.tintColor = .yellow
    let tintBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    tintBar.items = [ownTint]
    window.addSubview(tintBar)
    check(ownTint.tintColor == .yellow, "a tint the program set on a bar item is kept")

    let lone = titledItem("G")
    check(lone.titleTextAttributes(for: .normal) == nil, "an item in no bar is never styled")
}

/// How many pixels of a bar have a color as it is drawn.
@MainActor private func count(_ color: UIColor, _ bar: UIView) -> Int {
    bar.layoutIfNeeded()
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let image = UIGraphicsImageRenderer(size: bar.bounds.size, format: format).image { context in
        UIColor.white.setFill()
        context.fill(bar.bounds)
        bar.draw(bar.bounds)
    }
    var (red, green, blue, alpha): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
    color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    let parts = [red, green, blue, alpha]
    var found = 0
    for y in 0..<Int(bar.bounds.height) {
        for x in 0..<Int(bar.bounds.width) where zip(pixel(image, x, y), parts).allSatisfy({ abs($0 - Int($1 * 255)) < 16 }) { found += 1 }
    }
    return found
}

// They use the proxies runAppearanceBarItemTests set.
@MainActor private func runAppearanceBarItemDrawingTests(_ window: UIWindow) {
    func toolbar(_ items: [UIBarButtonItem], _ bar: UIToolbar = UIToolbar()) -> UIToolbar {
        bar.frame = CGRect(x: 0, y: 0, width: 300, height: 44)
        bar.items = items
        return bar
    }
    let item = titledItem("WWWW"), bar = toolbar([item])
    check(count(.red, bar) == 0, "a bar outside a window draws nothing of a proxy")
    window.addSubview(bar)
    check(count(.red, bar) > 30, "an item is drawn in its proxy's attributes once its bar is in a window")
    check(item.titleTextAttributes(for: .normal) == nil && item.titleTextAttributes(for: .highlighted) == nil && item.tintColor == nil,
          "and has none of them itself (system)")

    // A navigation bar, as on the system.
    TitledItem.appearance(whenContainedInInstancesOf: [TitledNavigationBar.self]).setTitleTextAttributes([.foregroundColor: UIColor.cyan, .font: UIFont.boldSystemFont(ofSize: 23)], for: .normal)
    let navigationBar = TitledNavigationBar(frame: CGRect(x: 0, y: 0, width: 300, height: 44)), navigationItem = UINavigationItem(title: "")
    let shown = titledItem("WWWW"), own = titledItem("WWWW")
    own.setTitleTextAttributes([.font: UIFont.systemFont(ofSize: 11)], for: .normal)
    navigationItem.rightBarButtonItem = shown
    navigationBar.items = [navigationItem]
    window.addSubview(navigationBar)
    let large = count(.cyan, navigationBar)
    check(large > 30 && shown.titleTextAttributes(for: .normal) == nil, "a navigation bar's items are drawn so (system)")
    navigationItem.rightBarButtonItem = own
    let small = count(.cyan, navigationBar)
    check(small > 0 && small < large / 2, "an item's own font leaves it the proxy's color (system): \(small) \(large)")
    check(own.titleTextAttributes(for: .normal)?.count == 1, "and its attributes are its own (system)")
    own.setTitleTextAttributes([.foregroundColor: UIColor.blue], for: .normal)
    check(count(.cyan, navigationBar) == 0 && count(.blue, navigationBar) > 30, "its own color is drawn")
    own.isEnabled = false
    TitledItem.appearance(whenContainedInInstancesOf: [TitledNavigationBar.self]).setTitleTextAttributes([.foregroundColor: UIColor.magenta], for: .disabled)
    let off = titledItem("WWWW")
    off.isEnabled = false
    navigationItem.rightBarButtonItem = off
    check(count(.magenta, navigationBar) > 30, "an item that is off is drawn in the attributes of that state (system)")

    // Backgrounds.
    let blank = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { context in
        UIColor.brown.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
    }
    TitledItem.appearance(whenContainedInInstancesOf: [TitledToolbar.self]).setBackgroundImage(blank, for: .normal, barMetrics: .default)
    TitledItem.appearance(whenContainedInInstancesOf: [TitledToolbar.self]).setTitleTextAttributes([.foregroundColor: UIColor.purple], for: .normal)
    let contained = titledItem("WWWW"), styledBar = toolbar([contained], TitledToolbar())
    window.addSubview(styledBar)
    check(count(.brown, styledBar) > 200 && contained.backgroundImage(for: .normal, barMetrics: .default) == nil, "a proxy's background is drawn behind the item (system)")
    check(count(.purple, styledBar) > 30 && count(.red, styledBar) == 0, "an item is contained in the bar that shows it")

    TitledItem.appearance(whenContainedInInstancesOf: [TintBox.self]).setTitleTextAttributes([.foregroundColor: UIColor.yellow], for: .normal)
    let box = TintBox(), boxBar = toolbar([titledItem("WWWW")])
    box.addSubview(boxBar)
    window.addSubview(box)
    check(count(.yellow, boxBar) > 30, "an item is contained in what contains its bar")

    TitledTabItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.orange], for: .normal)
    let tabBar = UITabBar(frame: CGRect(x: 0, y: 0, width: 300, height: 49)), tab = titledTabItem("WWWW")
    tabBar.items = [tab]
    window.addSubview(tabBar)
    let one = count(.orange, tabBar)
    check(one > 10 && tab.titleTextAttributes(for: .normal) == nil, "a tab bar's items are styled with it")

    // Items a bar in a window is given later.
    let tintItem = titledItem("WWWW")
    bar.items = [item, tintItem]
    check(count(.red, bar) > 60, "an item added to a bar in a window is styled as it is added")
    let next = UINavigationItem(title: "")
    next.rightBarButtonItem = titledItem("WWWW")
    navigationBar.pushItem(next, animated: false)
    check(count(.cyan, navigationBar) > 30, "so are those of an item pushed on a navigation bar")
    tabBar.setItems([tab, titledTabItem("WWWW")], animated: false)
    check(count(.orange, tabBar) > one * 3 / 2, "and one added to a tab bar")
}
