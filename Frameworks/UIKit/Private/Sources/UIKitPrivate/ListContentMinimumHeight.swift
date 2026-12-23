import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The least height a list row keeps for its content, by the content's style and the idiom it
/// shows in, as observed on Mac Catalyst 27.0 through `UIListContentConfiguration`'s
/// `_minimumHeight(for:)`. Neither the content nor the content size category changes it.
///
/// - Cells (plain, subtitle and value) keep 52 points on a phone, 24 on a Mac, 22 on a TV and 44
///   in CarPlay.
/// - Sidebar rows, the sidebar header among them, keep 44 points on a phone, 24 on a Mac, 22 on a
///   TV and 44 in CarPlay.
/// - Section headers and footers keep nothing.
/// - Under Mac Catalyst the iPad idiom, and an unspecified one, keep 77% of the phone height:
///   40.04 points for a cell and 33.88 for a sidebar row. On an iPad itself, which can't be
///   observed here, they are taken to keep the phone height.
public enum ListContentMinimumHeight {
    /// The kind of content a row shows.
    public enum Style: Sendable {
        case cell, sidebar, section
    }

    /// `UIUserInterfaceIdiom`'s raw values.
    public enum Idiom: Int, Sendable {
        case unspecified = -1, phone, pad, tv, carPlay, mac = 5, vision
    }

    /// The scale Mac Catalyst shows the iPad idiom at.
    public static let catalystPadScale: CGFloat = 0.77

    /// The least height of a row of a style in an idiom. `padScale` is the scale the iPad idiom is
    /// shown at: 1 on an iPad, `catalystPadScale` under Mac Catalyst. An unspecified idiom is
    /// measured as the iPad idiom is.
    public static func height(style: Style, idiom: Idiom, padScale: CGFloat) -> CGFloat {
        let phone: CGFloat
        switch style {
        case .section: return 0
        case .cell: phone = 52
        case .sidebar: phone = 44
        }
        switch idiom {
        case .mac: return 24
        case .tv: return 22
        case .carPlay: return 44
        case .pad: return phone * padScale
        // The system raises an exception for the vision idiom, which has no list metrics
        // (Mac Catalyst 27.0); a vision row keeps the phone height here instead.
        case .phone, .vision: return phone
        case .unspecified: return phone * padScale
        }
    }
}
