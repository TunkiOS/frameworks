import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The heights and spacings of the system bars.
///
/// The heights are those the bars give from `sizeThatFits:` on Mac Catalyst
/// 27.0, read by black-box programs (navigation bar 54, toolbar 44, tab bar
/// 64, search bar 54, with 47 more for a scope bar and 34 for a prompt). The
/// spacings are this implementation's own.
public enum BarSizes {
    /// A navigation bar's row.
    public static let navigationBar: CGFloat = 54
    /// A toolbar.
    public static let toolbar: CGFloat = 44
    /// A tab bar.
    public static let tabBar: CGFloat = 64
    /// A search bar's field row.
    public static let searchBar: CGFloat = 54
    /// What a shown scope bar adds below a search bar.
    public static let scopeBar: CGFloat = 47
    /// What a prompt adds above a search bar's field.
    public static let prompt: CGFloat = 34

    /// The margin between a bar's edge and its first or last item.
    public static let edgeMargin: CGFloat = 16
    /// The gap between two items of a bar.
    public static let itemSpacing: CGFloat = 8
    /// The gap between the title and the items around it.
    public static let titleSpacing: CGFloat = 8
    /// The width of the back chevron and the gap after it.
    public static let backIndicator: CGFloat = 20

    /// How long hiding or showing a navigation controller's bars takes, in
    /// seconds (`UINavigationControllerHideShowBarDuration`).
    public static let hideShowDuration: CGFloat = 0.2

    /// Whether a width counts as compact for bars and containers: the
    /// More tab, and whether a split view collapses. Widths under 700 points
    /// are compact (phones); wider ones are regular (tablets and Mac windows).
    public static func isCompactWidth(_ width: CGFloat) -> Bool { width < 700 }
}
