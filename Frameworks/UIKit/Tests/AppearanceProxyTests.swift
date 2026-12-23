import Foundation
import UIKit

// Appearance proxies: what they record and when it reaches a view. Expected
// values were recorded from the system's UIKit on Mac Catalyst 27.0. Only
// classes of this file are styled, so no other test sees the values.

private class StyledView: UIView {}
private class StyledSubview: StyledView {}
private class StyleBox: UIView {}
private class StyleOuter: UIView {}
private class StyleController: UIViewController {
    override init(nibName: String?, bundle: Bundle?) { super.init(nibName: nibName, bundle: bundle) }
    required init?(coder: NSCoder) { nil }
}

func runAppearanceProxyTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    check(StyledView.appearance() === StyledView.appearance(), "a class has one proxy")
    check(StyledView.appearance() !== StyledSubview.appearance(), "a subclass has its own proxy")
    check(StyledView.appearance(whenContainedInInstancesOf: [StyleBox.self]) === StyledView.appearance(whenContainedInInstancesOf: [StyleBox.self]),
          "a containment has one proxy")

    StyledView.appearance().backgroundColor = .red
    check(StyledView.appearance().backgroundColor == .red, "a proxy answers the value it recorded")
    check(StyledView.appearance(whenContainedInInstancesOf: [StyleBox.self]).alpha == 0, "a proxy answers zero for what it did not record")

    let fresh = StyledView()
    check(fresh.backgroundColor == nil, "a view outside a window has no appearance yet")
    window.addSubview(fresh)
    check(fresh.backgroundColor == .red, "a view takes its appearance on entering a window")

    let explicit = StyledView()
    explicit.backgroundColor = .blue
    window.addSubview(explicit)
    check(explicit.backgroundColor == .blue, "a value the program set is kept")
    let later = StyledView()
    window.addSubview(later)
    later.removeFromSuperview()
    later.backgroundColor = .green
    window.addSubview(later)
    check(later.backgroundColor == .green, "a value set after an appearance is kept")

    let sub = StyledSubview()
    window.addSubview(sub)
    check(sub.backgroundColor == .red, "a subclass takes its superclass's appearance")
    StyledSubview.appearance().backgroundColor = .yellow
    let ownSub = StyledSubview()
    window.addSubview(ownSub)
    check(ownSub.backgroundColor == .yellow, "a subclass's own appearance wins")
    let plain = StyledView()
    window.addSubview(plain)
    check(plain.backgroundColor == .red, "a subclass's appearance leaves its superclass alone")

    let existing = StyledView()
    window.addSubview(existing)
    StyledView.appearance().backgroundColor = .orange
    check(existing.backgroundColor == .red, "a new value does not reach a view already in a window")
    existing.removeFromSuperview()
    window.addSubview(existing)
    check(existing.backgroundColor == .orange, "it reaches the view when it enters a window again")

    StyledView.appearance(whenContainedInInstancesOf: [StyleBox.self]).backgroundColor = .purple
    let box = StyleBox(), inBox = StyledSubview(), deep = StyledView(), middle = UIView()
    box.addSubview(inBox)
    box.addSubview(middle)
    middle.addSubview(deep)
    window.addSubview(box)
    check(inBox.backgroundColor == .purple, "a contained superclass appearance beats a subclass's plain one")
    check(deep.backgroundColor == .purple, "containment looks through any number of views")
    check(box.backgroundColor == nil, "a container is not styled as what it contains")

    StyledView.appearance(whenContainedInInstancesOf: [StyleBox.self, StyleOuter.self]).backgroundColor = .cyan
    StyledView.appearance(whenContainedInInstancesOf: [StyleOuter.self, StyleBox.self]).backgroundColor = .magenta
    let outer = StyleOuter(), innerBox = StyleBox(), nested = StyledView()
    outer.addSubview(innerBox)
    innerBox.addSubview(nested)
    window.addSubview(outer)
    check(nested.backgroundColor == .cyan, "containers are listed from the innermost out")

    StyledView.appearance(whenContainedInInstancesOf: [StyleController.self]).backgroundColor = .brown
    let controller = StyleController(nibName: nil, bundle: nil), shown = StyledView()
    controller.view.addSubview(shown)
    window.addSubview(controller.view)
    check(shown.backgroundColor == .brown, "a view controller contains its view's subviews")

    StyledView.appearance().alpha = 0.5
    let kept = StyledView()
    kept.alpha = 1
    let parent = UIView(), child = StyledView()
    parent.addSubview(child)
    window.addSubview(kept)
    window.addSubview(parent)
    check(kept.alpha == 1, "setting a property to its default still keeps it")
    check(child.alpha == 0.5, "a subtree entering a window is styled throughout")

    // Trait appearances need a view's traits, which views here do not have yet.
    let windowTraits: UITraitCollection? = window.traitCollection
    guard let traits = windowTraits else { return }
    let style = traits.userInterfaceStyle
    let other: UIUserInterfaceStyle = style == .dark ? .light : .dark
    StyledView.appearance(for: UITraitCollection(userInterfaceStyle: other)).tintColor = .gray
    let unmatched = StyledView()
    window.addSubview(unmatched)
    check(unmatched.tintColor != .gray, "a trait appearance skips views without the trait")
    StyledView.appearance(for: UITraitCollection(userInterfaceStyle: style)).tintColor = .white
    let matched = StyledView()
    window.addSubview(matched)
    check(style == .unspecified || matched.tintColor == .white, "a trait appearance reaches views with the trait")
}
