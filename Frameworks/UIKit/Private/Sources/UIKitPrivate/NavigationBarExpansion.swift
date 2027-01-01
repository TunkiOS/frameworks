import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Whether a navigation item asks for a large title. The raw values are those of
/// `UINavigationItemLargeTitleDisplayMode`.
public enum LargeTitleMode: Int, Sendable {
    /// As the item below it on the stack.
    case automatic = 0
    case always = 1
    case never = 2
    /// Small for this item, without an effect on the automatic items above it.
    case inline = 3

    /// Whether the top item of a stack has a large title in a bar that prefers them.
    ///
    /// QUIRK: an automatic item over an inline one goes by the items below that one, and the first item of a
    /// stack counts as large; observed by pushing automatic items over items of each mode on Mac Catalyst 27.0,
    /// pinned by `automaticTitlesFollowTheItemBelow`.
    public static func showsLargeTitle(modes: [LargeTitleMode]) -> Bool {
        if modes.last == .inline { return false }
        for mode in modes.reversed() {
            switch mode {
            case .always: return true
            case .never: return false
            case .automatic, .inline: continue
            }
        }
        return !modes.isEmpty
    }
}

/// Where a navigation bar puts an item's search bar. The raw values are those of
/// `UINavigationItemSearchBarPlacement`.
public enum NavigationSearchPlacement: Int, Sendable {
    case automatic = 0
    /// In the bar's row, at the trailing edge: the integrated placement, under its old name too.
    case integrated = 1
    /// Below the title.
    case stacked = 2
    case integratedCentered = 3
    case integratedButton = 4

    /// The placement a bar uses for a preferred one. The other integrated placements are drawn as the integrated one.
    ///
    /// QUIRK: in a compact width only the integrated placement and its button are in the row; an automatic or centered
    /// one is under the title. Observed on Mac Catalyst 27.0, pinned by `searchBarPlacement` and runCompactSearchTests.
    public func resolved(compact: Bool) -> NavigationSearchPlacement {
        guard compact else { return self == .stacked ? .stacked : .integrated }
        return self == .integrated || self == .integratedButton ? self : .stacked
    }
}

/// The parts of a navigation bar under its row: how tall each is, and which of them show for the place its
/// content is scrolled to.
///
/// The heights were read from the system's bar on Mac Catalyst 27.0 in a window: a large title adds 52 points (more
/// for a font over 38 points), a subtitle under it 20, a stacked search bar 54 and a prompt 34.
public struct NavigationBarExpansion: Equatable, Sendable {
    /// What a large title adds at the usual font sizes.
    public static let largeTitle: CGFloat = 52
    /// What a subtitle adds under a large title.
    public static let largeSubtitle: CGFloat = 20

    /// The prompt's height, zero without one.
    public var prompt: CGFloat
    /// The large title's and its subtitle's height when shown, zero when the item has none.
    public var title: CGFloat
    /// The stacked search bar's height when shown, zero when there is none.
    public var search: CGFloat
    /// Whether scrolling hides the search bar.
    public var hidesSearch: Bool
    /// Whether the search bar takes the place of the row, prompt and title, as it does during a search that hides
    /// the navigation bar.
    public var searchOnly: Bool

    public init(prompt: CGFloat = 0, title: CGFloat = 0, search: CGFloat = 0, hidesSearch: Bool = false, searchOnly: Bool = false) {
        self.prompt = prompt
        self.title = title
        self.search = search
        self.hidesSearch = hidesSearch
        self.searchOnly = searchOnly
    }

    /// The height a large title of a font size adds.
    public static func titleHeight(fontSize: CGFloat, hasSubtitle: Bool) -> CGFloat {
        max(largeTitle, (fontSize + 14).rounded()) + (hasSubtitle ? largeSubtitle : 0)
    }

    /// How much of each part shows.
    public struct Shown: Equatable, Sendable {
        /// The height of the row, prompt included.
        public var row: CGFloat
        public var title: CGFloat
        public var search: CGFloat
        /// The bar's height.
        public var height: CGFloat { row + title + search }

        public init(row: CGFloat, title: CGFloat = 0, search: CGFloat = 0) {
            self.row = row
            self.title = title
            self.search = search
        }
    }

    private var row: CGFloat { BarSizes.navigationBar + prompt }

    /// The bar over content resting at its top, or that does not scroll: the large title shows, and the search bar
    /// unless scrolling hides it.
    ///
    /// QUIRK: a search bar that scrolling hides starts hidden, and shows once the content is pulled down; observed
    /// on Mac Catalyst 27.0, pinned by `hidingSearchBarStartsHidden`.
    public var atRest: Shown {
        if searchOnly { return Shown(row: 0, search: search) }
        return Shown(row: row, title: title, search: hidesSearch ? 0 : search)
    }

    /// The bar over scrolled content.
    ///
    /// - Parameters:
    ///   - contentTop: how far below the bar's top edge the content starts, negative once it is scrolled above it.
    ///
    /// The large title shows whole until the content's top passes under where the bar ends without it, and is then
    /// gone; the search bar that scrolling hides follows the content's top, once past the title.
    public func shown(contentTop: CGFloat) -> Shown {
        if searchOnly { return atRest }
        let fixed = row + (hidesSearch ? 0 : search)
        var shown = Shown(row: row, title: contentTop > fixed ? title : 0, search: hidesSearch ? 0 : search)
        if hidesSearch { shown.search = min(max(contentTop - row - title, 0), search) }
        return shown
    }

    /// Where content let go with its top between two states of the bar comes to rest: the nearer of the two.
    /// Elsewhere it stays.
    public func restingTop(_ contentTop: CGFloat) -> CGFloat {
        guard !searchOnly else { return contentTop }
        let fixed = row + (hidesSearch ? 0 : search)
        func snap(_ low: CGFloat, _ high: CGFloat) -> CGFloat? {
            guard contentTop > low, contentTop < high else { return nil }
            return contentTop - low < high - contentTop ? low : high
        }
        if title > 0, let top = snap(fixed, fixed + title) { return top }
        if hidesSearch, search > 0, let top = snap(fixed + title, fixed + title + search) { return top }
        return contentTop
    }
}
