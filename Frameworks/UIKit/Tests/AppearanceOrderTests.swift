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
// The expectations of runAppearanceBarItemDesignTests are not observed and
// not documented: they pin a choice of this implementation. The documentation
// marks a bar item's setters as appearance selectors and says no more. On Mac
// Catalyst 27.0 the system leaves a bar item's own properties (and the views
// that draw it) untouched by its proxies, so nothing there shows when, or
// through which getter, a proxy's value reaches an item. Here an item takes
// its proxies' values into its own properties when the bar that shows it
// enters a window, as a view does, or when it is given to a bar already in one.
// Whether iOS does the same is unconfirmed.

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
    runAppearanceBarItemDesignTests(window)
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

// Our own design, not iOS behaviour that was observed or is documented: see
// the head of this file. These checks fail on the system's UIKit on Mac
// Catalyst 27.0, which leaves the items as they were. They use the proxies
// runAppearanceBarItemTests set.
private func runAppearanceBarItemDesignTests(_ window: UIWindow) {
    let item = titledItem("A")
    let bar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    bar.items = [item]
    window.addSubview(bar)
    check(foreground(item.titleTextAttributes(for: .normal)) == .red, "an item takes its attributes when its bar enters a window")
    check(foreground(item.titleTextAttributes(for: .highlighted)) == .green, "each state takes its own attributes")

    let direct = titledItem("B")
    direct.setTitleTextAttributes([.foregroundColor: UIColor.blue], for: .normal)
    let directBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    directBar.items = [direct]
    window.addSubview(directBar)
    check(foreground(direct.titleTextAttributes(for: .highlighted)) == .green, "the states the program did not set still take the proxy's")

    TitledItem.appearance(whenContainedInInstancesOf: [TitledToolbar.self]).setTitleTextAttributes([.foregroundColor: UIColor.purple], for: .normal)
    let contained = titledItem("C")
    let styledBar = TitledToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    styledBar.items = [contained]
    window.addSubview(styledBar)
    check(foreground(contained.titleTextAttributes(for: .normal)) == .purple, "an item is contained in the bar that shows it")
    check(foreground(contained.titleTextAttributes(for: .highlighted)) == .green, "a contained proxy leaves the states it did not record")

    TitledItem.appearance(whenContainedInInstancesOf: [TintBox.self]).setTitleTextAttributes([.foregroundColor: UIColor.yellow], for: .normal)
    let box = TintBox(), boxBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    let boxed = titledItem("D")
    boxBar.items = [boxed]
    box.addSubview(boxBar)
    window.addSubview(box)
    check(foreground(boxed.titleTextAttributes(for: .normal)) == .yellow, "an item is contained in what contains its bar")

    TitledItem.appearance(whenContainedInInstancesOf: [TitledNavigationBar.self]).setTitleTextAttributes([.foregroundColor: UIColor.cyan], for: .normal)
    let navigationBar = TitledNavigationBar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    let navigationItem = UINavigationItem(title: "T")
    let shown = titledItem("E")
    navigationItem.rightBarButtonItem = shown
    navigationBar.items = [navigationItem]
    window.addSubview(navigationBar)
    check(foreground(shown.titleTextAttributes(for: .normal)) == .cyan, "a navigation bar's items are styled with it")

    TitledTabItem.appearance().setTitleTextAttributes([.foregroundColor: UIColor.orange], for: .normal)
    let tabBar = UITabBar(frame: CGRect(x: 0, y: 0, width: 300, height: 49))
    let tab = titledTabItem("F")
    tabBar.items = [tab]
    window.addSubview(tabBar)
    check(foreground(tab.titleTextAttributes(for: .normal)) == .orange, "a tab bar's items are styled with it")

    let tinted = titledItem("H")
    let tintBar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 300, height: 44))
    tintBar.items = [tinted]
    window.addSubview(tintBar)
    check(tinted.tintColor == .red, "a bar item takes its proxy's tint")

    // Items a bar in a window is given later.
    let late = titledItem("I")
    contained.setTitleTextAttributes([.foregroundColor: UIColor.brown], for: .normal)
    styledBar.items = [contained, late]
    check(foreground(late.titleTextAttributes(for: .normal)) == .purple, "an item added to a bar in a window is styled as it is added")
    check(foreground(contained.titleTextAttributes(for: .normal)) == .brown, "the items the bar had are left alone")
    let lateLeft = titledItem("J"), latePushed = titledItem("K")
    navigationItem.leftBarButtonItem = lateLeft
    check(foreground(lateLeft.titleTextAttributes(for: .normal)) == .cyan, "so is one added to a navigation item")
    let next = UINavigationItem(title: "U")
    next.rightBarButtonItem = latePushed
    navigationBar.pushItem(next, animated: false)
    check(foreground(latePushed.titleTextAttributes(for: .normal)) == .cyan, "and those of an item pushed on a navigation bar")
    let lateTab = titledTabItem("L")
    tabBar.setItems([tab, lateTab], animated: false)
    check(foreground(lateTab.titleTextAttributes(for: .normal)) == .orange, "and one added to a tab bar")
    let outside = UIToolbar(frame: .zero), untouched = titledItem("M")
    outside.items = [untouched]
    check(untouched.titleTextAttributes(for: .normal) == nil, "a bar outside a window styles nothing")
}
