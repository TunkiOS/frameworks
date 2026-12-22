// The values each background configuration factory starts with, shared by the
// Objective-C class factories and the Swift ones so that the two agree.

/// A background configuration factory, by the values it starts with.
///
/// QUIRK: every factory starts with a clear stroke color, no insets, no
/// transformers and no image, effect or view. The list cells (plain, grouped
/// and the generic one) are white with square corners; the sidebar cells
/// (accompanied or not) are clear with a corner radius of 26; the grouped and
/// sidebar headers are clear with a corner radius of 26; the clear
/// configuration and the other headers and footers are clear with square
/// corners. A button's background is clear with a clear stroke one point
/// wide and a corner radius of 17. Observed through the class factories and
/// the Swift factories on Mac Catalyst 27.0, pinned by
/// runBackgroundPresetTests and backgroundPresetValues.
public enum BackgroundPreset: Int, CaseIterable, Sendable {
    /// Nothing drawn: `clearConfiguration`.
    case clear
    /// A list cell: `listCellConfiguration`.
    case listCell
    /// A list's section header: `listHeaderConfiguration`.
    case listHeader
    /// A list's section footer: `listFooterConfiguration`.
    case listFooter
    /// A sidebar cell beside a secondary column: `listAccompaniedSidebarCellConfiguration`.
    case listAccompaniedSidebarCell
    /// A plain list's cell: `listPlainCellConfiguration`.
    case listPlainCell
    /// A grouped list's cell: `listGroupedCellConfiguration`.
    case listGroupedCell
    /// A sidebar's cell: `listSidebarCellConfiguration`.
    case listSidebarCell
    /// A plain list's header or footer: `listPlainHeaderFooterConfiguration`.
    case listPlainHeaderFooter
    /// A grouped list's header or footer: `listGroupedHeaderFooterConfiguration`.
    case listGroupedHeaderFooter
    /// A sidebar's header: `listSidebarHeaderConfiguration`.
    case listSidebarHeader
    /// A button configuration's background.
    case button

    /// A gray at an opacity, as a white level and an alpha from 0 to 1.
    public struct Gray: Equatable, Sendable {
        /// How light the gray is: 0 black, 1 white.
        public var white: Double
        /// How opaque it is.
        public var alpha: Double

        /// No color at all.
        public static let clear = Gray(white: 0, alpha: 0)
        /// Opaque white.
        public static let white = Gray(white: 1, alpha: 1)
    }

    /// The fill color the factory starts with.
    public var backgroundColor: Gray {
        switch self {
        case .listCell, .listPlainCell, .listGroupedCell: return .white
        default: return .clear
        }
    }

    /// The radius of the corners the factory starts with.
    public var cornerRadius: Double {
        switch self {
        case .listAccompaniedSidebarCell, .listSidebarCell, .listGroupedHeaderFooter, .listSidebarHeader: return 26
        case .button: return 17
        default: return 0
        }
    }

    /// The outline's color the factory starts with.
    public var strokeColor: Gray { .clear }

    /// The outline's width the factory starts with.
    public var strokeWidth: Double { self == .button ? 1 : 0 }
}
