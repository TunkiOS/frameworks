import Foundation
import CoreGraphics
import UIKitPrivate

// What a navigation bar shows: the row with the back button, the items and the title, the large title under it, and
// the views it holds. The bar draws titles; the search bar and the views a program gives its items are subviews,
// placed by the same layout. All of it but the background keeps between the sides of the safe area, which a sidebar
// or an inspector over the content makes narrower than the bar.

/// The views a navigation bar holds besides its subviews.
final class NavigationBarViews {
    /// The search bar, and whether it goes in the row instead of below the title.
    var search: (bar: UISearchBar, inRow: Bool)?
    /// Clips the search bar to the part of it that scrolling left visible.
    lazy var searchHolder: UIView = {
        let holder = UIView(frame: .zero)
        holder.clipsToBounds = true
        return holder
    }()
    /// Fills what is above the bar, up to the screen's edge, with the bar's background.
    lazy var backdrop = UIView(frame: .zero)
    /// The buttons the bar makes itself, when it needs them.
    var own: NavigationBarOwnItems?
    /// The title being edited.
    var renaming: TitleRenaming?
    /// What opens items under a drag.
    var spring: BarSpringLoading?
    /// The title view and the custom views in the bar.
    var custom: [UIView] = []
    /// The groups that are shown by their representative items.
    var represented: [UIBarButtonItemGroup] = []
}

/// A navigation bar's row laid out: its items beside their frames, in the bar's coordinates.
struct NavigationBarRow {
    var top: UINavigationItem
    var back: (title: String, frame: CGRect)?
    var items: [(item: UIBarButtonItem, frame: CGRect)] = []
    var search: CGRect?
    var title: CGRect
    /// The items behind the overflow button.
    var overflowed: [UIBarButtonItem] = []
    /// The groups in whose place their representative item shows.
    var represented: [UIBarButtonItemGroup] = []
    /// Where a title that opens a menu is touched, its mark included.
    var titleButton: CGRect?
}

extension UINavigationBar {
    /// The width of a search bar in the row, as the system's is on Mac Catalyst 27.0.
    @nonobjc static let rowSearchWidth: CGFloat = 240
    /// Where a large title starts, across the bar and under its row, as the system's does on Mac Catalyst 27.0.
    @nonobjc static let largeTitleOrigin = CGPoint(x: 20, y: 3)

    /// Shows what the items hold now, and lets the navigation controller make room for it.
    @nonobjc func contentsChanged() {
        setNeedsDisplay()
        setNeedsLayout()
        if window != nil { _compatStyleBarItems() }
        (delegate as? UINavigationController)?.layoutBars()
    }

    /// The parts of the bar and their heights; the row is at the bottom of a bar on its own.
    @nonobjc private var parts: NavigationBarExpansion.Shown { shown ?? NavigationBarExpansion.Shown(row: bounds.height) }

    /// The text attributes of the buttons and of the title in the row.
    @nonobjc private func attributes(_ appearance: UINavigationBarAppearance) -> (button: [NSAttributedString.Key: Any], title: [NSAttributedString.Key: Any]) {
        (appearance.buttonAppearance.normal.titleTextAttributes.merging([.foregroundColor: tintColor as Any]) { $1 },
         titleTextAttributes ?? appearance.titleTextAttributes)
    }

    /// Lays the row out for the top item.
    @nonobjc func rowLayout() -> NavigationBarRow? {
        guard let top = stack.last, parts.row > 0 else { return nil }
        let room = boundsBetweenSafeEdges
        let row = CGRect(x: room.minX, y: parts.row - BarSizes.navigationBar, width: room.width, height: BarSizes.navigationBar)
        let text = attributes(currentAppearance().appearance ?? standard)
        let measure: (String) -> CGFloat = { ($0 as NSString).size(withAttributes: text.button).width }
        let look = currentAppearance().appearance ?? standard
        let width: (UIBarButtonItem) -> CGFloat = { $0.barWidth(Self.look(of: $0, in: look)) }
        let back = backItem
        let searches = hosted.search?.inRow == true, opensMenu = top.opensTitleMenu && parts.title <= 0
        var titleSize = top.titleView.map(\.bounds.size) ?? ((top.title ?? "") as NSString).size(withAttributes: text.title)
        if opensMenu { titleSize.width += NavigationBarOwnItems.mark }
        let searchWidth = searches ? min(Self.rowSearchWidth, row.width / 2) : 0
        // What the back button and a part of the title need stays free of items.
        let kept = min(titleSize.width, 100) + (back == nil ? 0 : BarSizes.backIndicator) + 2 * (BarSizes.edgeMargin + BarSizes.titleSpacing) + searchWidth
        let items = top.shownItems(room: row.width - kept, title: min(titleSize.width, 100) + 2 * BarSizes.titleSpacing, own: ownItems, width: width)
        let leading = items.leading, trailing = items.trailing
        let showsBack = NavigationBarLayout.showsBackButton(hasBackItem: back != nil, hidesBackButton: top.hidesBackButton,
                                                            hasLeadingItems: !leading.isEmpty,
                                                            leadingItemsSupplementBackButton: top.leftItemsSupplementBackButton)
        let backTitles = showsBack ? back.map {
            BackButtonTitle.candidates(customItemTitle: $0.backBarButtonItem?.title, backButtonTitle: $0.backButtonTitle,
                                       title: $0.title, mode: BackButtonDisplayMode(rawValue: $0.backButtonDisplayMode.rawValue) ?? .default)
        } : nil
        // A title at the leading side comes after the items there; the middle is then the center items'.
        let centerWidths = items.center.map(width), centerWidth = centerWidths.reduce(CGFloat(max(0, centerWidths.count - 1)) * BarSizes.itemSpacing, +)
        let titleLeads = top.hasLeadingTitle && parts.title <= 0
        let sides = leading.map(width) + (titleLeads ? [min(titleSize.width, max(100, row.width / 3))] : [])
        let layout = NavigationBarLayout.layout(width: row.width, height: row.height, backTitles: backTitles,
                                                leadingWidths: sides,
                                                trailingWidths: (searches ? [searchWidth] : []) + trailing.map(width),
                                                titleSize: titleLeads ? CGSize(width: centerWidth, height: row.height) : titleSize, measure: measure)
        let placed = { (frame: CGRect) in frame.offsetBy(dx: row.minX, dy: row.minY) }
        var trailingFrames = layout.trailing.map(placed)
        // The search bar is nearer the bar's end than a button, and as tall as a bar's controls.
        let search = searches ? trailingFrames.removeFirst().offsetBy(dx: 6, dy: 0).insetBy(dx: 0, dy: 5) : nil
        var title = placed(layout.title), middle: [(UIBarButtonItem, CGRect)] = []
        if titleLeads {
            var x = title.minX
            for (item, width) in zip(items.center, centerWidths) {
                middle.append((item, CGRect(x: x, y: row.minY, width: width, height: row.height)))
                x += width + BarSizes.itemSpacing
            }
            title = layout.leading.last.map(placed) ?? .zero
            title = CGRect(x: title.minX, y: row.midY - titleSize.height / 2, width: title.width, height: titleSize.height)
        }
        let button = opensMenu ? CGRect(x: title.minX, y: row.minY, width: title.width, height: row.height) : nil
        if opensMenu { title.size.width = max(0, title.width - NavigationBarOwnItems.mark) }
        return NavigationBarRow(top: top, back: layout.back.map { ($0.title, placed($0.frame)) },
                                items: Array(zip(leading, layout.leading.map(placed))) + middle + Array(zip(trailing, trailingFrames)),
                                search: search, title: title, overflowed: items.overflowed, represented: items.represented, titleButton: button)
    }

    /// The buttons the bar makes itself.
    @nonobjc final var ownItems: NavigationBarOwnItems {
        if let own = hosted.own { return own }
        let made = NavigationBarOwnItems(self)
        hosted.own = made
        return made
    }

    /// Draws the background and the titles of the row, the prompt and the large title.
    @nonobjc func drawContents() {
        let look = currentAppearance()
        let appearance = look.appearance ?? standard
        drawBackground(appearance, transparent: look.transparentBackground, tint: barTintColor, old: standardSet ? nil : legacyLook)
        guard let row = rowLayout() else { return }
        let text = attributes(appearance)
        if let prompt = row.top.prompt {
            let size = (prompt as NSString).size(withAttributes: appearance.extras.subtitleAttributes)
            (prompt as NSString).draw(at: CGPoint(x: boundsBetweenSafeEdges.midX - size.width / 2, y: (BarSizes.prompt - size.height) / 2),
                                      withAttributes: appearance.extras.subtitleAttributes)
        }
        if let (title, frame) = row.back {
            (("‹ " + title) as NSString).draw(at: CGPoint(x: frame.minX, y: frame.midY - 10), withAttributes: text.button)
        }
        if hosted.renaming == nil, let button = row.titleButton, let mark = UIImage(systemName: "chevron.down", withConfiguration: UIImage.SymbolConfiguration(pointSize: 10)) {
            let room = CGRect(x: row.title.maxX + 4, y: button.midY - mark.size.height / 2, width: mark.size.width, height: mark.size.height)
            mark.drawInBar(room, color: tintColor)
        }
        let rightToLeft = effectiveUserInterfaceLayoutDirection == .rightToLeft
        for (item, frame) in row.items where item.customView == nil {
            item.draw(in: frame, look: Self.look(of: item, in: appearance), tint: tintColor, rightToLeft: rightToLeft)
        }
        if parts.title > 0 {
            drawLargeTitle(of: row.top, appearance)
        } else if row.top.titleView == nil, hosted.renaming == nil {
            drawTitle(of: row.top, in: row.title.offsetBy(dx: 0, dy: titleVerticalPositionAdjustment(for: .default)), appearance, text.title)
        }
    }

    /// The look of an item's button: the one for the done style, or the plain one.
    @nonobjc fileprivate static func look(of item: UIBarButtonItem, in appearance: UINavigationBarAppearance) -> UIBarButtonItemAppearance {
        item.isDone ? appearance.doneButtonAppearance : appearance.buttonAppearance
    }

    /// The old customization values of the background.
    @nonobjc fileprivate var legacyLook: LegacyBarLook {
        LegacyBarLook(background: backgroundImage(for: barPosition, barMetrics: .default) ?? backgroundImage(for: .any, barMetrics: .default), shadow: shadowImage, style: barStyle, opaque: !isTranslucent)
    }

    /// Draws the title in the row, over its subtitle if it has one.
    @nonobjc private func drawTitle(of item: UINavigationItem, in frame: CGRect, _ appearance: UINavigationBarAppearance,
                                    _ attributes: [NSAttributedString.Key: Any]) {
        let title = item.keptAttributedTitle.map { $0.addingMissing(attributes) } ?? NSAttributedString(string: item.title ?? "", attributes: attributes)
        guard item.shownSubtitleView == nil, let subtitle = item.plainSubtitle, !subtitle.isEmpty else { return title.draw(in: frame) }
        let small = item.keptAttributedSubtitle.map { $0.addingMissing(appearance.extras.subtitleAttributes) }
            ?? NSAttributedString(string: subtitle, attributes: appearance.extras.subtitleAttributes)
        let size = small.size()
        title.draw(in: frame.offsetBy(dx: 0, dy: -size.height / 2))
        small.draw(at: CGPoint(x: frame.midX - size.width / 2, y: frame.maxY - size.height / 2))
    }

    /// The attributes of a large title: the bar's own, over those of its look.
    @nonobjc func largeAttributes(_ appearance: UINavigationBarAppearance) -> [NSAttributedString.Key: Any] {
        appearance.largeTitleTextAttributes.merging(largeTitleTextAttributes ?? [:]) { $1 }
    }

    /// Draws the large title under the row, and its subtitle under that.
    @nonobjc private func drawLargeTitle(of item: UINavigationItem, _ appearance: UINavigationBarAppearance) {
        let attributes = largeAttributes(appearance)
        let title = NSAttributedString(string: item.shownLargeTitle ?? item.title ?? "", attributes: attributes)
        let sides = largeTitleSides, left = sides.minX, room = sides.width, top = parts.row + Self.largeTitleOrigin.y
        let height = title.size().height
        title.draw(in: CGRect(x: left, y: top, width: room, height: height))
        guard item.shownLargeSubtitleView == nil, let subtitle = item.plainLargeSubtitle ?? item.plainSubtitle, !subtitle.isEmpty else { return }
        let small = (item.keptLargeAttributedSubtitle ?? item.keptAttributedSubtitle).map { $0.addingMissing(appearance.extras.largeSubtitleAttributes) }
            ?? NSAttributedString(string: subtitle, attributes: appearance.extras.largeSubtitleAttributes)
        small.draw(in: CGRect(x: left, y: top + height, width: room, height: small.size().height))
    }

    /// From where to where a large title and its subtitle go across the bar.
    @nonobjc private var largeTitleSides: CGRect {
        let room = boundsBetweenSafeEdges, inset = Self.largeTitleOrigin.x
        return CGRect(x: room.minX + inset, y: 0, width: max(0, room.width - 2 * inset), height: room.height)
    }

    /// Whether the item has a line under its large title.
    @nonobjc static func hasLargeSubtitle(_ item: UINavigationItem) -> Bool {
        item.shownLargeSubtitleView != nil || item.shownSubtitleView != nil || !(item.plainLargeSubtitle ?? item.plainSubtitle ?? "").isEmpty
    }

    /// Puts the search bar, the title views and the items' custom views where the layout says, and takes out those the
    /// top item no longer has.
    @nonobjc func placeViews() {
        let row = rowLayout()
        for item in stack.last?.everyItem ?? [] { item.holder = self }
        for group in stack.last?.everyGroup ?? [] { group.holder = self }
        markRepresented(row?.represented ?? [])
        if let row { hosted.own?.overflowed = row.overflowed }
        placeBackdrop()
        var wanted: [(view: UIView, frame: CGRect)] = []
        func center(_ view: UIView, in frame: CGRect) {
            let size = CGSize(width: min(view.bounds.width, frame.width), height: min(view.bounds.height, BarSizes.navigationBar))
            wanted.append((view, CGRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2, width: size.width, height: size.height)))
        }
        if let row {
            for (item, frame) in row.items { if let view = item.customView { center(view, in: frame) } }
            if let view = row.top.titleView { center(view, in: row.title) }
            if parts.title > 0, let view = row.top.shownLargeSubtitleView ?? row.top.shownSubtitleView {
                let sides = largeTitleSides
                wanted.append((view, CGRect(x: sides.minX, y: parts.row + parts.title - NavigationBarExpansion.largeSubtitle,
                                            width: min(view.bounds.width, sides.width), height: NavigationBarExpansion.largeSubtitle)))
            }
        }
        for view in hosted.custom where view.superview === self && !wanted.contains(where: { $0.view === view }) { view.removeFromSuperview() }
        hosted.custom = wanted.map(\.view)
        for (view, frame) in wanted {
            if view.superview !== self { addSubview(view) }
            if view.frame != frame { view.frame = frame }
        }
        placeSearchBar(inRow: row?.search)
        placeRenaming(row)
    }

    /// Has each group know whether its representative item shows, also one that is no longer in the bar or under another item.
    @nonobjc private func markRepresented(_ groups: [UIBarButtonItemGroup]) {
        for group in hosted.represented where group.holder === self && !groups.contains(where: { $0 === group }) { group.showsRepresentative = false }
        for group in stack.last?.everyGroup ?? [] { group.showsRepresentative = groups.contains { $0 === group } }
        hosted.represented = groups
    }

    /// Puts the search bar in the row or under the title, in the part of the bar that scrolling left it.
    @nonobjc private func placeSearchBar(inRow frame: CGRect?) {
        let holder = hosted.searchHolder
        guard let search = hosted.search else {
            for view in holder.subviews { view.removeFromSuperview() }
            return holder.removeFromSuperview()
        }
        for view in holder.subviews where view !== search.bar { view.removeFromSuperview() }
        if search.bar.superview !== holder { holder.addSubview(search.bar) }
        if holder.superview !== self { addSubview(holder) }
        if let frame {
            holder.isHidden = false
            holder.frame = frame
            search.bar.frame = holder.bounds
        } else {
            holder.isHidden = parts.search <= 0
            let room = boundsBetweenSafeEdges
            holder.frame = CGRect(x: room.minX, y: parts.row + parts.title, width: room.width, height: parts.search)
            let height = search.bar.sizeThatFits(room.size).height
            search.bar.frame = CGRect(x: 0, y: parts.search - height, width: room.width, height: height)
        }
    }

    /// Continues the background over the part of the screen above a bar that starts below its edge.
    @nonobjc private func placeBackdrop() {
        let above = shown == nil ? 0 : frame.minY
        guard above > 0 else { return hosted.backdrop.removeFromSuperview() }
        let look = currentAppearance()
        let backdrop = hosted.backdrop
        backdrop.frame = CGRect(x: 0, y: -above, width: bounds.width, height: above)
        backdrop.backgroundColor = look.transparentBackground ? nil : barTintColor ?? (look.appearance ?? standard).backgroundColor
        if backdrop.superview !== self { insertSubview(backdrop, at: 0) }
    }

    /// Does what the back button or the item at a point does, if there is one there.
    @nonobjc func tapped(at point: CGPoint) -> Bool {
        guard let row = rowLayout() else { return false }
        if let back = row.back, back.frame.contains(point) { return _compatTapBackButton() }
        return drawnItem(at: point)?.item._compatPerformFromSender(self) ?? false
    }
}

extension UINavigationBar: MenuShowingBar {
    /// The item drawn at a point of the row, and where; one with a view of its own is not drawn.
    @nonobjc func drawnItem(at point: CGPoint) -> (item: UIBarButtonItem, frame: CGRect)? {
        guard let row = rowLayout() else { return nil }
        if let found = row.items.first(where: { $0.frame.contains(point) && $0.item.customView == nil }) { return found }
        guard let button = row.titleButton, button.contains(point), hosted.renaming == nil else { return nil }
        // The document's commands are the controller's, if the bar is a navigation controller's.
        let content = (delegate as? UINavigationController)?.topViewController
        ownItems.title.menuResponder = content?.viewIfLoaded ?? content
        return (ownItems.title, button)
    }
}

extension UINavigationItem {
    /// The large title and the views in the subtitles' places, which a system before iOS 26 has not.
    @nonobjc fileprivate var shownLargeTitle: String? {
        if #available(iOS 26.0, macCatalyst 26.0, *) { return largeTitle }
        return nil
    }
    @nonobjc fileprivate var shownSubtitleView: UIView? {
        if #available(iOS 26.0, macCatalyst 26.0, *) { return subtitleView }
        return nil
    }
    @nonobjc fileprivate var shownLargeSubtitleView: UIView? {
        if #available(iOS 26.0, macCatalyst 26.0, *) { return largeSubtitleView }
        return nil
    }
}

extension NSAttributedString {
    /// The string with attributes for the ranges that have none of the same name.
    func addingMissing(_ attributes: [NSAttributedString.Key: Any]) -> NSAttributedString {
        let result = NSMutableAttributedString(string: string, attributes: attributes)
        enumerateAttributes(in: NSRange(location: 0, length: length)) { given, range, _ in result.addAttributes(given, range: range) }
        return result
    }
}
