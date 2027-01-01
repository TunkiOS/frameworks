import UIKit

// What bars, their items and their appearances print for themselves. Every text was recorded with UIKit on Mac Catalyst 27.0.

/// A description with the letter P for every address.
private func described(_ object: NSObject) -> String {
    object.description.replacingOccurrences(of: "0x[0-9a-f]{3,}", with: "P", options: .regularExpression)
}

/// What a bar says after its brackets.
private func tail(_ bar: UIView) -> String {
    let text = described(bar)
    guard let end = text.range(of: ">>", options: .backwards) else { return text }
    return String(text[end.upperBound...])
}

private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

private final class BarTarget: NSObject, UINavigationBarDelegate {
    @objc func go(_ sender: Any) {}
}

@MainActor func runBarDescriptionTests() {
    let frame = CGRect(x: 0, y: 0, width: 320, height: 44), target = BarTarget()
    // Bars list their appearances once they have any.
    let bar = UINavigationBar(frame: frame)
    expect("a new navigation bar", tail(bar), " no-scroll-edge-support")
    bar.standardAppearance = UINavigationBarAppearance()
    expect("one with an appearance", tail(bar), " standardAppearance=P no-scroll-edge-support")
    bar.delegate = target
    (bar.scrollEdgeAppearance, bar.compactAppearance, bar.compactScrollEdgeAppearance) = (UINavigationBarAppearance(), UINavigationBarAppearance(), UINavigationBarAppearance())
    expect("one with a delegate and all four", tail(bar), " delegate=P standardAppearance=P scrollEdgeAppearance=P compactAppearance=P compactScrollEdgeAppearance=P no-scroll-edge-support")
    let edge = UINavigationBar(frame: frame)
    edge.scrollEdgeAppearance = UINavigationBarAppearance()
    edge.barTintColor = .red
    expect("one with the scroll edge's alone", tail(edge), " standardAppearance=P scrollEdgeAppearance=P no-scroll-edge-support")
    let toolbar = UIToolbar(frame: frame)
    expect("a new toolbar", tail(toolbar), " standardAppearance=P")
    (toolbar.scrollEdgeAppearance, toolbar.compactAppearance, toolbar.compactScrollEdgeAppearance) = (UIToolbarAppearance(), UIToolbarAppearance(), UIToolbarAppearance())
    expect("one with all four", tail(toolbar), " standardAppearance=P compactAppearance=P scrollEdgeAppearance=P compactScrollEdgeAppearance=P")
    let tabs = UITabBar(frame: frame)
    expect("a new tab bar", tail(tabs), "")
    tabs.scrollEdgeAppearance = UITabBarAppearance()
    expect("one with the scroll edge's", tail(tabs), " standardAppearance=P scrollEdgeAppearance=P")

    // Navigation items.
    func button(_ title: String) -> UIBarButtonItem { UIBarButtonItem(title: title, style: .plain, target: nil, action: nil) }
    let item = UINavigationItem()
    expect("a new navigation item", described(item), "<UINavigationItem: P> style=navigator")
    (item.title, item.prompt, item.titleView) = ("Title", "Prompt", UIView())
    (item.leftBarButtonItems, item.rightBarButtonItems) = ([button("l")], [button("r")])
    (item.hidesBackButton, item.leftItemsSupplementBackButton, item.largeTitleDisplayMode) = (true, true, .always)
    item.customizationIdentifier = "c"
    item.standardAppearance = UINavigationBarAppearance()
    item.compactAppearance = UINavigationBarAppearance()
    expect("a full one", described(item), "<UINavigationItem: P> title='Title' titleView=P prompt='Prompt' style=navigator hidesBackButton customizationIdentifier='c' leftBarButtonItems=P leftItemsSupplementBackButton rightBarButtonItems=P largeTitleDisplayMode=always standardAppearance=P compactAppearance=P")
    let back = UINavigationItem()
    (back.backButtonTitle, back.backButtonDisplayMode, back.largeTitleDisplayMode, back.style) = ("Back", .minimal, .never, .editor)
    back.searchController = UISearchController(searchResultsController: nil)
    expect("one with a search field", described(back), "<UINavigationItem: P> style=editor backButtonTitle='Back' backButtonDisplayMode=minimal largeTitleDisplayMode=never searchController=P SearchBarHidesWhenScrolling-default")
    back.hidesSearchBarWhenScrolling = false
    back.backBarButtonItem = button("b")
    expect("one with a back button of its own", described(back), "<UINavigationItem: P> style=editor backBarButtonItem=P largeTitleDisplayMode=never searchController=P SearchBarPinnedWhenScrolling-explicit")

    // Items and their groups.
    expect("an item with a title", described(UIBarButtonItem(title: "t", style: .done, target: target, action: #selector(BarTarget.go(_:)))), "<UIBarButtonItem: P> target=P action=go: title='t'")
    expect("one of the system's", described(UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil)), "<UIBarButtonItem: P> systemItem=Add")
    expect("a fixed space", described(UIBarButtonItem.fixedSpace(4)), "<UIBarButtonItem: P> systemItem=FixedSpace width=4.000000")
    expect("a flexible one", described(UIBarButtonItem.flexibleSpace()), "<UIBarButtonItem: P> systemItem=FlexibleSpace")
    expect("a view", described(UIBarButtonItem(customView: UIView())), "<UIBarButtonItem: P> view=P")
    expect("an action", described(UIBarButtonItem(primaryAction: UIAction(title: "A") { _ in })), "<UIBarButtonItem: P> primaryAction=<UIAction: P; title = A> title='A'")
    expect("a menu", described(UIBarButtonItem(title: "m", menu: UIMenu(title: "", children: []))), "<UIBarButtonItem: P> menuOnTouchDown menu=P title='m'")
    let wide = button("w")
    wide.width = 2.5
    expect("a wide item", described(wide), "<UIBarButtonItem: P> title='w' width=2.500000")
    let tab = UITabBarItem(title: "t", image: nil, tag: 3)
    (tab.isEnabled, tab.standardAppearance) = (false, UITabBarAppearance())
    expect("a tab", described(tab), "<UITabBarItem: P> title='t' standardAppearance=P disabled")
    let group = UIBarButtonItemGroup(barButtonItems: [button("a"), button("b")], representativeItem: button("r"))
    expect("a group", described(group), "<UIBarButtonItemGroup: P> representativeItem=<UIBarButtonItem: P> title='r' barButtonItems={\n\t<UIBarButtonItem: P> title='a'\n\t<UIBarButtonItem: P> title='b'\n}")
    group.isHidden = true
    group.alwaysAvailable = true
    expect("a hidden one", described(group), "<UIBarButtonItemGroup: P> hidden alwaysAvailable representativeItem=<UIBarButtonItem: P> title='r' barButtonItems={\n\t<UIBarButtonItem: P> title='a'\n\t<UIBarButtonItem: P> title='b'\n}")

    // Appearances.
    let look = UINavigationBarAppearance()
    look.configureWithTransparentBackground()
    expect("a transparent appearance", described(look), "<UINavigationBarAppearance: P>\n\tBackground(P): visibility=hidden\n\tTitle(P): titleTextAttributes=default largeTitleTextAttributes=default\n\tPlain BarButtonItems(P): baseStyle=plain normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default)\n\tProminent BarButtonItems(P): baseStyle=prominent normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default)\n\tBack Buttons(P): baseStyle=backButton backIndicator=default mask=default normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default) basedOn=P")
    look.configureWithOpaqueBackground()
    (look.backgroundColor, look.shadowColor) = (nil, nil)
    look.titlePositionAdjustment = UIOffset(horizontal: 1, vertical: 2.5)
    look.buttonAppearance.normal.titlePositionAdjustment = UIOffset(horizontal: 3, vertical: 0)
    look.buttonAppearance.highlighted.backgroundImagePositionAdjustment = UIOffset(horizontal: 0, vertical: 4)
    look.buttonAppearance.disabled.titleTextAttributes = [.kern: 2]
    expect("an opaque one with offsets", described(look), "<UINavigationBarAppearance: P>\n\tBackground(P): visibility=visible\n\tTitle(P): titleTextAttributes=default titlePositionAdjustment={1, 2.5} largeTitleTextAttributes=default\n\tPlain BarButtonItems(P): baseStyle=plain normal=(titleTextAttributes=default, titlePositionAdjustment={3, 0}) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes={(NSKern=2)}) focused=(titleTextAttributes=default)\n\tProminent BarButtonItems(P): baseStyle=prominent normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default)\n\tBack Buttons(P): baseStyle=backButton backIndicator=default mask=default normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default) basedOn=P")
    let plain = UIToolbarAppearance()
    plain.configureWithTransparentBackground()
    expect("a toolbar's", described(plain), "<UIToolbarAppearance: P>\n\tBackground(P): visibility=hidden\n\tPlain BarButtonItems(P): baseStyle=plain normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default)\n\tProminent BarButtonItems(P): baseStyle=prominent normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default)")
    let base = UIBarAppearance()
    base.configureWithTransparentBackground()
    expect("a bar's", described(base), "<UIBarAppearance: P>\n\tBackground(P): visibility=hidden")
    let tabLook = UITabBarAppearance()
    tabLook.configureWithTransparentBackground()
    expect("a tab bar's", described(tabLook), "<UITabBarAppearance: P>\n\tBackground(P): visibility=hidden\n\tStackedItemAppearance(P): baseStyle=stacked normal=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) selected=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) disabled=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) focused=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default)\n\tInlineItemAppearance(P): baseStyle=inline normal=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) selected=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) disabled=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) focused=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default)\n\tCompactInlineItemAppearance(P): baseStyle=compactInline normal=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) selected=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) disabled=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) focused=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default)\n\tItemLayout(P): positioning=automatic")
    (tabLook.stackedItemPositioning, tabLook.stackedItemWidth, tabLook.stackedItemSpacing) = (.centered, 10, 3.5)
    tabLook.inlineLayoutAppearance.selected.badgePositionAdjustment = UIOffset(horizontal: 1, vertical: 1)
    expect("one with a layout", described(tabLook), "<UITabBarAppearance: P>\n\tBackground(P): visibility=hidden\n\tStackedItemAppearance(P): baseStyle=stacked normal=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) selected=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) disabled=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) focused=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default)\n\tInlineItemAppearance(P): baseStyle=inline normal=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) selected=(titleTextAttributes=default, iconColor=(null), badgePositionAdjustment={1, 1}, badgeBackgroundColor=(null), badgeTextAttributes=default) disabled=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) focused=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default)\n\tCompactInlineItemAppearance(P): baseStyle=compactInline normal=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) selected=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) disabled=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) focused=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default)\n\tItemLayout(P): positioning=centered itemWidth=10.000000 itemSpacing=3.500000")
    expect("a button's", described(UIBarButtonItemAppearance(style: .plain)), "<UIBarButtonItemAppearance: P> baseStyle=plain normal=(titleTextAttributes=default) highlighted=(titleTextAttributes=default) disabled=(titleTextAttributes=default) focused=(titleTextAttributes=default)")
    expect("a tab's", described(UITabBarItemAppearance(style: .compactInline)), "<UITabBarItemAppearance: P> baseStyle=compactInline normal=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) selected=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) disabled=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default) focused=(titleTextAttributes=default, iconColor=(null), badgeBackgroundColor=(null), badgeTextAttributes=default)")
    expect("a state's", described(UITabBarItemAppearance().normal), "<UITabBarItemStateAppearance: P>")
}
