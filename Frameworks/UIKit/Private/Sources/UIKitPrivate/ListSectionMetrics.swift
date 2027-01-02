import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The insets and boundary items of a list section, by appearance, as measured on Mac Catalyst 27
/// in collection views 320 to 700 points wide:
///
/// - Plain lists have no insets; their headers and footers are estimated at 28 points and pinned,
///   and do not follow the content insets.
/// - Grouped and inset grouped lists put 35 points above the first section and 17.5 above the
///   others, 20 below the last and 17.5 below the others; a header (or a first item shown as one)
///   takes the place of the space above, a footer that of the space below. Inset grouped lists are
///   inset 16 points at each side up to 402 points wide, 20 beyond. Headers and footers are
///   estimated at 17.5 points, not pinned, and follow the content insets.
/// - Sidebars are inset 12.987 points at each side, with 10 below each section unless it has a
///   footer; plain sidebars have no space above or below and treat headers as plain lists do.
public enum ListSectionMetrics {
    /// The appearances, in the order of their raw values.
    public enum Appearance: Int, Sendable {
        case plain, grouped, insetGrouped, sidebar, sidebarPlain
    }

    /// What a section needs: its insets, and its headers' and footers' estimate and pinning.
    public struct Metrics: Equatable, Sendable {
        public var top: CGFloat
        public var leading: CGFloat
        public var bottom: CGFloat
        public var trailing: CGFloat
        public var boundaryEstimate: CGFloat
        public var pinsBoundaryItems: Bool
        public var boundaryItemsFollowInsets: Bool
    }

    /// The sidebars' inset at each side.
    public static let sidebarInset: CGFloat = 12.987012987012987

    /// The space above a section's header, in a list that does not say.
    ///
    /// QUIRK: only plain lists have some; a list's own `headerTopPadding` takes its place, and is added in the other
    /// appearances. Observed on Mac Catalyst 27.0, pinned by `ListSectionMetricsTests` and runCollectionSizingTests.
    public static func headerTopPadding(_ appearance: Appearance) -> CGFloat { appearance == .plain ? 22 : 0 }

    /// The margin at the sides of a list's rows, beside the safe area.
    ///
    /// QUIRK: 16 points, 20 in a view wider than 402, but 16 again when both of its sides are in the safe area's insets.
    /// Observed with lists of 300 to 600 points and six safe areas on Mac Catalyst 27.0, pinned by `ListSectionMetricsTests`
    /// and runListMarginTests.
    public static func rowMargin(width: CGFloat, safeLeft: CGFloat, safeRight: CGFloat) -> CGFloat {
        width > 402 && !(safeLeft > 0 && safeRight > 0) ? 20 : 16
    }

    /// The margin of a sidebar's rows, and of a plain sidebar's headers, which begin at the view's side.
    public static let sidebarRowMargin: CGFloat = 7.792
    public static let sidebarHeaderMargin: CGFloat = 20.779

    /// The metrics of a section of a list.
    ///
    /// - Parameters:
    ///   - hasHeader: Whether the section shows a header, as a supplementary view or its first item.
    ///   - hasFooter: Whether the section shows a footer.
    public static func metrics(_ appearance: Appearance, section: Int, sectionCount: Int, width: CGFloat,
                               hasHeader: Bool, hasFooter: Bool) -> Metrics {
        let first = section == 0
        let last = section >= sectionCount - 1
        switch appearance {
        case .plain:
            return Metrics(top: 0, leading: 0, bottom: 0, trailing: 0, boundaryEstimate: 28, pinsBoundaryItems: true,
                           boundaryItemsFollowInsets: false)
        case .sidebarPlain:
            return Metrics(top: 0, leading: sidebarInset, bottom: 0, trailing: sidebarInset, boundaryEstimate: 28,
                           pinsBoundaryItems: true, boundaryItemsFollowInsets: false)
        case .sidebar:
            return Metrics(top: 0, leading: sidebarInset, bottom: hasFooter ? 0 : 10, trailing: sidebarInset,
                           boundaryEstimate: 17.5, pinsBoundaryItems: false, boundaryItemsFollowInsets: true)
        case .grouped, .insetGrouped:
            let side: CGFloat = appearance == .grouped ? 0 : (width > 402 ? 20 : 16)
            return Metrics(top: hasHeader ? 0 : (first ? 35 : 17.5), leading: side, bottom: hasFooter ? 0 : (last ? 20 : 17.5),
                           trailing: side, boundaryEstimate: 17.5, pinsBoundaryItems: false, boundaryItemsFollowInsets: true)
        }
    }
}
