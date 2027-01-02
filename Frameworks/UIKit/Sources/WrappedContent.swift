import Foundation
import CoreGraphics

// Views whose text takes as many lines as it needs in the width constraints give them, and is that much taller.

extension UIView {
    /// Whether the height of the view goes by the width it gets: a label that may have several lines and was given no
    /// width to wrap at, a text view that does not scroll, a configured button and the content of a list row.
    @nonobjc var wrapsAtLayoutWidth: Bool {
        switch self {
        case let label as UILabel: return label.numberOfLines != 1 && !label.hasPreferredWidth
        case let textView as UITextView: return !textView.isScrollEnabled
        case let button as UIButton: return button.buttonRecord.configuration != nil
        default: return self is UIListContentView
        }
    }

    /// The width the last layout gave the text of the view, or nil before one and for a view whose text it does not wrap.
    @nonobjc var wrapWidth: CGFloat? {
        get { hasLayoutRecord ? layoutRecord.wrapWidth : nil }
        set { if newValue != nil || hasLayoutRecord { layoutRecord.wrapWidth = newValue } }
    }

    /// The size of a view without constraints in a width.
    ///
    /// QUIRK: a label and a text view are as wide as the longest of their lines even for a width that is required, and the
    /// content of a list row takes all of that one. Observed with `systemLayoutSizeFitting(_:)` and its priorities on Mac
    /// Catalyst 27.0, pinned by runWrappedTextLayoutTests.
    @nonobjc func wrappedFittingSize(_ target: CGSize, fillsWidth: Bool) -> CGSize {
        let before = wrapWidth
        defer { wrapWidth = before }
        wrapWidth = target.width > 0 ? target.width : nil
        let size = intrinsicContentSize
        return fillsWidth && target.width > 0 && self is UIListContentView ? CGSize(width: target.width, height: size.height) : size
    }
}
