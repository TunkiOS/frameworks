#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

// The arithmetic of a view's insets: the safe area it inherits from its
// superview, its layout margins as they take the safe area and the
// superview's margins into account, and the dimmed form of a tint color.

public enum ViewInsets {
    /// The part of an inset band of the superview that reaches into a view: for each side, the superview's inset less the
    /// view's distance from that edge. `frame` is the view's in the superview's bounds coordinates.
    ///
    /// QUIRK: a view that goes past the superview's edge has the inset and no more, and one that is smaller than the inset
    /// has all of it, even outside the superview; observed on Mac Catalyst 27.0, pinned by
    /// `inheritedInsetsAreNoMoreThanTheSuperviews`.
    public static func inherited(_ insets: LayoutInsets, superviewBounds bounds: (x: Double, y: Double, width: Double, height: Double),
                                 frame: (x: Double, y: Double, width: Double, height: Double)) -> LayoutInsets {
        func reach(_ inset: Double, gap: Double) -> Double { min(inset, max(0, inset - gap)) }
        return LayoutInsets(top: reach(insets.top, gap: frame.y - bounds.y),
                            left: reach(insets.left, gap: frame.x - bounds.x),
                            bottom: reach(insets.bottom, gap: bounds.y + bounds.height - frame.y - frame.height),
                            right: reach(insets.right, gap: bounds.x + bounds.width - frame.x - frame.width))
    }

    /// Adds two sets of insets side by side.
    public static func sum(_ a: LayoutInsets, _ b: LayoutInsets) -> LayoutInsets {
        LayoutInsets(top: a.top + b.top, left: a.left + b.left, bottom: a.bottom + b.bottom, right: a.right + b.right)
    }

    /// The larger of two sets of insets, side by side.
    public static func largest(_ a: LayoutInsets, _ b: LayoutInsets) -> LayoutInsets {
        LayoutInsets(top: max(a.top, b.top), left: max(a.left, b.left), bottom: max(a.bottom, b.bottom), right: max(a.right, b.right))
    }

    /// The margins a view lays out with: its own margins, measured from the safe area when it insets them from it,
    /// and no less than the superview's margins reach into it when it preserves those.
    public static func effectiveMargins(own: LayoutInsets, safeArea: LayoutInsets, insetFromSafeArea: Bool,
                                        superviewMargins: LayoutInsets?) -> LayoutInsets {
        var margins = insetFromSafeArea ? sum(own, safeArea) : own
        if let superviewMargins { margins = largest(margins, superviewMargins) }
        return margins
    }

    /// Insets with leading and trailing resolved to left and right for a reading direction.
    public static func resolve(top: Double, leading: Double, bottom: Double, trailing: Double, rightToLeft: Bool) -> LayoutInsets {
        rightToLeft ? LayoutInsets(top: top, left: trailing, bottom: bottom, right: leading)
            : LayoutInsets(top: top, left: leading, bottom: bottom, right: trailing)
    }

    /// The gray a dimmed tint becomes: the color's luminance, with four fifths of its opacity.
    ///
    /// QUIRK: a dimmed tint is a gray whose alpha is 0.8 of the color's; a
    /// gray stays its own level. Observed through `tintColor` with
    /// `tintAdjustmentModeDimmed` for blue, green and a gray of 0.1 at half
    /// opacity on Mac Catalyst 27.0 (0.524, 0.863 and 0.1 at 0.4); the level
    /// here is the color's relative luminance, which comes within 0.02 of
    /// those. Pinned by `dimmedTint` in UIKitPrivateTests.
    public static func dimmed(red: Double, green: Double, blue: Double, alpha: Double) -> (white: Double, alpha: Double) {
        func linear(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        func encoded(_ c: Double) -> Double { c <= 0.0031308 ? c * 12.92 : 1.055 * pow(c, 1 / 2.4) - 0.055 }
        let white: Double
        if red == green, green == blue {
            white = red
        } else {
            white = encoded(0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue))
        }
        return (white, alpha * 0.8)
    }
}
