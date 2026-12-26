import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a table cell's built-in image and labels go in its content view, for each cell style.
///
/// The rules come from frames measured on Mac Catalyst 27 for cells 320 by 44 and 400 by 60 points
/// with a content view whose side margins are 8 points:
///
/// - The image, when there is one, sits at the leading margin, centred down the cell; the text starts
///   15 points after it.
/// - `default`: the title fills the rest of the width and the whole height.
/// - `value1`: both labels take their fitting size, centred down the cell; the title starts at the
///   leading edge and the detail ends at the trailing margin. The title is fitted first, and the
///   detail gets what width is left.
/// - `value2`: the title is a column 91 points wide, and the detail starts 6 points after it; there
///   is no image.
/// - `subtitle`: the title sits above the detail, the pair centred down the cell; with no detail
///   text the title is centred alone.
///
/// A label's offset down the cell is rounded up to a whole point.
public enum CellLabelLayout {
    /// The cell styles, by their `UITableViewCellStyle` values.
    public enum Style: Int, Sendable {
        case `default`, value1, value2, subtitle
    }

    /// The space between the image and the text.
    public static let imageSpacing: CGFloat = 15
    /// The width of a `value2` cell's title column.
    public static let value2TitleWidth: CGFloat = 91
    /// The space between a `value2` cell's title column and its detail.
    public static let value2Spacing: CGFloat = 6

    /// The frames of the image and labels, in the content view's bounds.
    /// - Parameters:
    ///   - bounds: the content view's bounds.
    ///   - leadingMargin: the content view's leading margin.
    ///   - trailingMargin: the content view's trailing margin.
    ///   - imageSize: the image's size, or nil without an image.
    ///   - titleSize: the title's fitting size.
    ///   - detailSize: the detail's fitting size, or nil when the detail has no text.
    public static func frames(style: Style, in bounds: CGRect, leadingMargin: CGFloat, trailingMargin: CGFloat,
                              imageSize: CGSize?, titleSize: CGSize, detailSize: CGSize?)
        -> (image: CGRect?, title: CGRect, detail: CGRect?) {
        let trailing = bounds.maxX - trailingMargin
        var leading = bounds.minX + leadingMargin
        var image: CGRect?
        if style != .value2, let size = imageSize {
            let frame = CGRect(x: leading, y: centred(size.height, in: bounds), width: size.width, height: size.height)
            image = frame
            leading = frame.maxX + imageSpacing
        }
        let room = max(0, trailing - leading)
        switch style {
        case .default:
            return (image, CGRect(x: leading, y: bounds.minY, width: room, height: bounds.height), nil)
        case .value1:
            let titleWidth = min(titleSize.width, room)
            let title = CGRect(x: leading, y: centred(titleSize.height, in: bounds), width: titleWidth, height: titleSize.height)
            guard let detailSize else { return (image, title, nil) }
            let detailWidth = max(0, min(detailSize.width, trailing - title.maxX))
            let detail = CGRect(x: trailing - detailWidth, y: centred(detailSize.height, in: bounds),
                                width: detailWidth, height: detailSize.height)
            return (image, title, detail)
        case .value2:
            let titleWidth = min(value2TitleWidth, room)
            let title = CGRect(x: leading, y: centred(titleSize.height, in: bounds), width: titleWidth, height: titleSize.height)
            guard let detailSize else { return (image, title, nil) }
            let start = title.maxX + value2Spacing
            let detail = CGRect(x: start, y: centred(detailSize.height, in: bounds),
                                width: max(0, min(detailSize.width, trailing - start)), height: detailSize.height)
            return (image, title, detail)
        case .subtitle:
            guard let detailSize else {
                return (image, CGRect(x: leading, y: centred(titleSize.height, in: bounds), width: min(titleSize.width, room),
                                      height: titleSize.height), nil)
            }
            let top = centred(titleSize.height + detailSize.height, in: bounds)
            let title = CGRect(x: leading, y: top, width: min(titleSize.width, room), height: titleSize.height)
            let detail = CGRect(x: leading, y: title.maxY, width: min(detailSize.width, room), height: detailSize.height)
            return (image, title, detail)
        }
    }

    /// The space a self-sized cell in the body font keeps above and below its text together.
    public static let bodyPadding: CGFloat = 22.5
    /// The height of a line of the body font.
    public static let bodyLineHeight: CGFloat = 20.5
    /// The least a self-sized cell's content takes.
    public static let minimumHeight: CGFloat = 40

    /// The height the content of a cell needs to show its image and labels in full.
    ///
    /// QUIRK: observed on Mac Catalyst 27.0 by fitting cells of each style with one and several lines and
    /// with an image. The title and, in a subtitle cell, the detail under it, or the image when it is taller,
    /// keep a padding of 22.5 points in the body font and of one line of the title's font in others; an
    /// empty title counts as one line, and the least height is 40 points. A value cell's detail adds
    /// nothing. Pinned by `CellLabelLayoutTests` and by runTableSelfSizingTests.
    /// - Parameters:
    ///   - imageHeight: the image's height, or nil without an image.
    ///   - titleHeight: the title's height at the width it gets.
    ///   - detailHeight: the detail's, or nil when it has no text.
    ///   - lineHeight: one line of the title's font.
    ///   - bodyFont: whether the title is in the font a new cell gives it.
    public static func fittingHeight(style: Style, imageHeight: CGFloat?, titleHeight: CGFloat, detailHeight: CGFloat?,
                                     lineHeight: CGFloat, bodyFont: Bool) -> CGFloat {
        var text = max(titleHeight, bodyFont ? bodyLineHeight : lineHeight)
        if style == .subtitle, let detailHeight { text += detailHeight }
        let content = max(text, imageHeight ?? 0)
        return max(minimumHeight, content + (bodyFont ? bodyPadding : lineHeight))
    }

    /// The width the title gets in a content view of a width, which a self-sized cell wraps it at.
    public static func titleWidth(style: Style, width: CGFloat, leadingMargin: CGFloat, trailingMargin: CGFloat,
                                  imageWidth: CGFloat?) -> CGFloat {
        let room = max(0, width - leadingMargin - trailingMargin)
        if style == .value2 { return min(value2TitleWidth, room) }
        return max(0, room - (imageWidth.map { $0 + imageSpacing } ?? 0))
    }

    /// The offset down the bounds that centres a height, rounded up to a whole point.
    static func centred(_ height: CGFloat, in bounds: CGRect) -> CGFloat {
        bounds.minY + ((bounds.height - height) / 2).rounded(.up)
    }
}
