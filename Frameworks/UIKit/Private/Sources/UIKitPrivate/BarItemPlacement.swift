import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where the parts of a bar's item go in the item's frame. The distances are this implementation's.
public enum BarItemPlacement {
    /// How far a tab's title is from the bottom of its frame.
    public static let tabTitleMargin: CGFloat = 8
    /// The gap between a tab's image and its title.
    public static let tabImageGap: CGFloat = 4
    /// The height of a badge with a short text, and its least width.
    public static let badgeHeight: CGFloat = 18
    /// The room at each side of a badge's text.
    public static let badgePadding: CGFloat = 5
    /// How much of a badge is over the corner of what it is on.
    public static let badgeOverlap: CGFloat = 8
    /// The size of a badge without a text.
    public static let dot: CGFloat = 8
    /// The least width of a bar button item with an image, which the image is in the middle of; as on Mac Catalyst
    /// 27.0, where an item with both shows its image alone.
    public static let imageButton: CGFloat = 36
    /// The least width of a bar button item whose padding is removed, which is otherwise as wide as what it shows; as on
    /// Mac Catalyst 27.0.
    public static let unpaddedButton: CGFloat = 44

    /// A tab's image and title: the title near the bottom and the image over it, or either alone, an image in the
    /// middle of the frame.
    public static func tab(frame: CGRect, image: CGSize?, title: CGSize?) -> (image: CGRect?, title: CGRect?) {
        let text = title.map { CGRect(x: frame.midX - $0.width / 2, y: frame.maxY - $0.height - tabTitleMargin, width: $0.width, height: $0.height) }
        guard let image else { return (nil, text) }
        let y = text.map { $0.minY - tabImageGap - image.height } ?? frame.midY - image.height / 2
        return (CGRect(x: frame.midX - image.width / 2, y: y, width: image.width, height: image.height), text)
    }

    /// A badge over the top trailing corner of what it is on: a capsule around its text, or a dot for none.
    public static func badge(on content: CGRect, text: CGSize?, rightToLeft: Bool) -> CGRect {
        let height = text.map { max(badgeHeight, $0.height + 2) } ?? dot
        let width = text.map { max(height, $0.width + 2 * badgePadding) } ?? dot
        let overlap = min(badgeOverlap, width / 2)
        let x = rightToLeft ? content.minX + overlap - width : content.maxX - overlap
        return CGRect(x: x, y: content.minY - height / 3, width: width, height: height)
    }
}
