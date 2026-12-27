import Foundation
import CoreGraphics
import UIKitPrivate

// A navigation controller's bars around its content: the height of the navigation bar for the top item's large
// title, prompt and search bar, how scrolling collapses and opens it, and the safe area the content is given.

/// What a navigation controller remembers of the content its navigation bar follows.
final class NavigationBarFollowing {
    /// The scroll view whose content moves the bar.
    weak var scrollView: UIScrollView?
    /// What the bar's height was last worked out from: a change shows the bar whole over content at its top.
    var basis: Basis?
    var layingOut = false
    /// Where the shown controller's view belongs.
    var contentFrame = CGRect.zero
    /// The view of the search presented over the content.
    weak var searchView: UIView?

    struct Basis: Equatable {
        var item: ObjectIdentifier
        var scrollView: ObjectIdentifier?
        var expansion: NavigationBarExpansion
    }
}

extension UINavigationController {
    /// Places the bars, and gives the content the safe area they leave it.
    ///
    /// The heights, and the content's insets for each, are those of the system on Mac Catalyst 27.0, where a bar
    /// that hides leaves the content only the safe area around the controller, and a program that lets no content
    /// under its bars, or has an opaque one, has its view placed below them (NavigationBarScrollingTests).
    @nonobjc func layoutBars() {
        guard let container = viewIfLoaded, let shown = nav.displayed, !nav.following.layingOut else { return }
        hideBarsForHeight()
        nav.following.layingOut = true
        defer { nav.following.layingOut = false }
        let bar = navigationBar, item = shown.navigationItem, around = container.safeAreaInsets, bounds = container.bounds
        let compact = BarSizes.isCompactWidth(bounds.width)
        let search = placeSearch(of: item, in: bar, compact: compact)
        let scrollView = shown.viewIfLoaded.flatMap { shown.contentScrollView(for: .top) ?? firstScrollView(in: $0) }
        follow(scrollView)
        let expansion = expansion(of: item, stackedSearch: search, scrolls: scrollView != nil)
        let parts = parts(of: expansion, item: item, over: scrollView, top: around.top)
        if bar.shown != parts.shown || bar.atScrollEdge != parts.atEdge {
            bar.shown = parts.shown
            bar.atScrollEdge = parts.atEdge
            bar.setNeedsDisplay()
            bar.setNeedsLayout()
        }
        let height = parts.shown.height
        place(bar, CGRect(x: 0, y: around.top, width: bounds.width, height: height))
        let toolbarHeight = nav.toolbarHidden ? 0 : BarSizes.toolbar
        place(toolbar, CGRect(x: 0, y: bounds.height - around.bottom - BarSizes.toolbar, width: bounds.width, height: BarSizes.toolbar))
        layOut(shown, in: bounds, around: around, top: nav.barHidden ? 0 : height, bottom: toolbarHeight)
        placeSearchPresentation(for: item, in: container, top: nav.barHidden ? 0 : height)
    }

    /// Keeps the view of a search the shown controller presents under the bars and over the content, and takes out
    /// that of another controller's.
    @nonobjc private func placeSearchPresentation(for item: UINavigationItem, in container: UIView, top: CGFloat) {
        let search = item.searchController.flatMap { $0.state.presenting != nil && $0.isBarSearch ? $0 : nil }
        if let old = nav.following.searchView, old !== search?.view { old.removeFromSuperview(); nav.following.searchView = nil }
        guard let search, let view = search.view else { return }
        nav.following.searchView = view
        if view.superview !== container { container.insertSubview(view, belowSubview: navigationBar) }
        if view.frame != container.bounds { view.frame = container.bounds }
        view.setBarInsets(UIEdgeInsets(top: top, left: 0, bottom: 0, right: 0))
    }

    /// Gives a view a frame when it is another one, laying it out if its size changed.
    @nonobjc private func place(_ view: UIView, _ frame: CGRect) {
        guard view.frame != frame else { return }
        let resized = view.frame.size != frame.size
        view.frame = frame
        if resized { view.setNeedsLayout(); view.setNeedsDisplay() }
    }

    /// Places the content under the bars, with a safe area between them; at an edge it does not extend under, between
    /// them.
    @nonobjc private func layOut(_ shown: UIViewController, in bounds: CGRect, around: UIEdgeInsets, top: CGFloat, bottom: CGFloat) {
        guard let content = shown.viewIfLoaded else { return }
        let edges = shown.edgesForExtendedLayout, underOpaque = shown.extendedLayoutIncludesOpaqueBars
        let underTop = top == 0 || (edges.contains(.top) && (navigationBar.isTranslucent || underOpaque))
        let underBottom = bottom == 0 || (edges.contains(.bottom) && (toolbar.isTranslucent || underOpaque))
        var frame = bounds
        if !underTop { frame.origin.y += around.top + top; frame.size.height -= around.top + top }
        if !underBottom { frame.size.height -= around.bottom + bottom }
        nav.following.contentFrame = frame
        // While it moves, its animator places it.
        if nav.transition == nil, content.frame != frame { content.frame = frame; content.setNeedsLayout() }
        content.setBarInsets(UIEdgeInsets(top: underTop ? top : 0, left: 0, bottom: underBottom ? bottom : 0, right: 0))
        content.reportSafeAreaChanges()
    }

    // MARK: The bar's height

    /// What the bar shows for an item when it has room for all of it.
    @nonobjc private func expansion(of item: UINavigationItem, stackedSearch: UISearchBar?, scrolls: Bool) -> NavigationBarExpansion {
        var result = NavigationBarExpansion(prompt: item.prompt == nil ? 0 : BarSizes.prompt)
        let modes = nav.stack.map { LargeTitleMode(rawValue: $0.navigationItem.largeTitleDisplayMode.rawValue) ?? .automatic }
        if navigationBar.prefersLargeTitles, LargeTitleMode.showsLargeTitle(modes: modes) {
            let attributes = navigationBar.largeAttributes(item.standardAppearance ?? navigationBar.standardAppearance)
            result.title = NavigationBarExpansion.titleHeight(fontSize: (attributes[.font] as? UIFont)?.pointSize ?? 34,
                                                              hasSubtitle: UINavigationBar.hasLargeSubtitle(item))
        }
        if let stackedSearch {
            let searching = item.searchController?.isActive == true
            result.search = stackedSearch.sizeThatFits(navigationBar.bounds.size).height
            result.hidesSearch = scrolls && item.hidesSearchBarWhenScrolling && !searching
            result.searchOnly = searching && item.searchController?.hidesNavigationBarDuringPresentation == true
        }
        return result
    }

    /// The parts of the bar that show over the content where it is scrolled to, and whether it is at its top.
    @nonobjc private func parts(of expansion: NavigationBarExpansion, item: UINavigationItem, over scrollView: UIScrollView?,
                                top: CGFloat) -> (shown: NavigationBarExpansion.Shown, atEdge: Bool) {
        let basis = NavigationBarFollowing.Basis(item: ObjectIdentifier(item), scrollView: scrollView.map(ObjectIdentifier.init), expansion: expansion)
        let changed = nav.following.basis != basis
        nav.following.basis = basis
        guard let scrollView else { return (expansion.atRest, false) }
        let resting = scrollView.contentOffset.y <= -scrollView.adjustedContentInset.top
        if changed, resting { return (expansion.atRest, true) }
        let contentTop = contentTop(of: scrollView, expansion, top: top)
        let shown = expansion.shown(contentTop: contentTop)
        return (shown, contentTop >= shown.height)
    }

    /// How far below the bar's top edge the scroll view's content starts, the program's own inset left out. Content
    /// that is not inset by the bar is taken to start under the whole of it.
    @nonobjc private func contentTop(of scrollView: UIScrollView, _ expansion: NavigationBarExpansion, top: CGFloat) -> CGFloat {
        let own = scrollView.contentInset.top + scrollView.scroll.refreshInset
        let scrolled = scrollView.contentOffset.y + own
        return scrollView.contentInsetAdjustmentBehavior == .never ? expansion.atRest.height - scrolled : -scrolled - top
    }

    // MARK: The scroll view

    /// The scroll view the bar follows when the program names none: the content itself or its first subview, and so on
    /// down.
    ///
    /// QUIRK: a scroll view that is not the first subview is not found; observed by scrolling one under a large title
    /// on Mac Catalyst 27.0, pinned by NavigationBarScrollingTests.
    @nonobjc private func firstScrollView(in content: UIView) -> UIScrollView? {
        var view: UIView? = content
        while let each = view {
            if let found = each as? UIScrollView { return found }
            view = each.subviews.first
        }
        return nil
    }

    /// Makes the bar follow a scroll view in place of the one it followed.
    @nonobjc private func follow(_ scrollView: UIScrollView?) {
        let old = nav.following.scrollView
        guard old !== scrollView else { return }
        old?.scroll.barsFollow = nil
        old?.scroll.barsSettle = nil
        nav.following.scrollView = scrollView
        scrollView?.scroll.barsFollow = { [weak self] in self?.layoutBars() }
        scrollView?.scroll.barsSettle = { [weak self] in self?.settledOffset($0) ?? $0 }
    }

    /// Where content let go at an offset comes to rest, so that the large title and the search bar are shown whole or
    /// not at all.
    @nonobjc private func settledOffset(_ y: CGFloat) -> CGFloat {
        guard let scrollView = nav.following.scrollView, let expansion = nav.following.basis?.expansion, !nav.barHidden,
              scrollView.contentInsetAdjustmentBehavior != .never else { return y }
        let edge = scrollView.contentInset.top + scrollView.scroll.refreshInset + (viewIfLoaded?.safeAreaInsets.top ?? 0)
        return -edge - expansion.restingTop(-y - edge)
    }

    // MARK: The search bar

    /// Puts the item's search bar in the bar, and returns it if it goes under the title.
    @nonobjc private func placeSearch(of item: UINavigationItem, in bar: UINavigationBar, compact: Bool) -> UISearchBar? {
        guard let search = item.searchController?.searchBar else {
            if bar.hosted.search != nil { bar.hosted.search = nil; bar.setNeedsLayout(); bar.setNeedsDisplay() }
            return nil
        }
        let placement = (NavigationSearchPlacement(rawValue: item.preferredSearchBarPlacement.rawValue) ?? .automatic).resolved(compact: compact)
        item.placedSearchBar = placement
        let inRow = placement != .stacked
        if bar.hosted.search?.bar !== search || bar.hosted.search?.inRow != inRow {
            bar.hosted.search = (search, inRow)
            bar.setNeedsLayout()
            bar.setNeedsDisplay()
        }
        return inRow ? nil : search
    }
}
