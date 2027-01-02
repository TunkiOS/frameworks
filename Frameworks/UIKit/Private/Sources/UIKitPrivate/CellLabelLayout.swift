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
///   15 points after it. One taller than the cell is made smaller to fit.
/// - `default`: the title fills the rest of the width and the whole height.
/// - `value1`: both labels take their fitting size, centred down the cell; the title starts at the
///   leading edge and the detail ends at the trailing margin. The title is fitted first, and the
///   detail gets what width is left.
/// - `value2`: the title is a column 91 points wide, and the detail starts 6 points after it; there
///   is no image.
/// - `subtitle`: the title sits above the detail, which is where it would be if the two touched and
///   were centred as a pair down the cell; `subtitleGap` moves the title up from it. With no detail text
///   the title is centred alone.
/// - The text starts where the separator does and the indentation moves it to, where that is after the margin and the
///   image. Beside an image and a separator that goes by it, it is always moved in. The image never is.
/// - `value1` and `value2` have the texts of both labels on one line: the higher label is centred and the other one's
///   baseline goes to the same place.
///
/// A label's offset down the cell is rounded up to a whole point, an image's to half of one.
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
    ///   - titlePointSize: the size of the title's font.
    ///   - baselines: how far the title's and the detail's baselines are under the tops of the labels.
    ///   - textStart: where a separator has the text begin without an indentation, or nil where it goes by the image.
    ///   - indentation: how far the text is moved in.
    public static func frames(style: Style, in bounds: CGRect, leadingMargin: CGFloat, trailingMargin: CGFloat,
                              imageSize: CGSize?, titleSize: CGSize, detailSize: CGSize?, titlePointSize: CGFloat = 17,
                              baselines: (title: CGFloat, detail: CGFloat) = (0, 0), textStart: CGFloat? = nil, indentation: CGFloat = 0)
        -> (image: CGRect?, title: CGRect, detail: CGRect?) {
        let trailing = bounds.maxX - trailingMargin
        var leading = bounds.minX + leadingMargin
        var image: CGRect?
        if style != .value2, let given = imageSize {
            let size = fittedImage(given, height: bounds.height)
            let top = bounds.minY + (bounds.height - size.height).rounded(.up) / 2
            let frame = CGRect(x: leading, y: top, width: size.width, height: size.height)
            image = frame
            leading = frame.maxX + imageSpacing
        }
        leading = textOffset(after: leading, textStart: textStart.map { $0 + bounds.minX }, indentation: indentation)
        let room = max(0, trailing - leading)
        var titleTop = centred(titleSize.height, in: bounds), detailTop = centred(detailSize?.height ?? 0, in: bounds)
        if let detailSize, titleSize.height > detailSize.height {
            detailTop = (titleTop + baselines.title - baselines.detail).rounded()
        } else if let detailSize, titleSize.height < detailSize.height {
            titleTop = (detailTop + baselines.detail - baselines.title).rounded()
        }
        switch style {
        case .default:
            return (image, CGRect(x: leading, y: bounds.minY, width: room, height: bounds.height), nil)
        case .value1:
            let titleWidth = min(titleSize.width, room)
            let title = CGRect(x: leading, y: titleTop, width: titleWidth, height: titleSize.height)
            guard let detailSize else { return (image, title, nil) }
            let detailWidth = max(0, min(detailSize.width, trailing - title.maxX))
            let detail = CGRect(x: trailing - detailWidth, y: detailTop,
                                width: detailWidth, height: detailSize.height)
            return (image, title, detail)
        case .value2:
            let titleWidth = min(value2TitleWidth, room)
            let title = CGRect(x: leading, y: titleTop, width: titleWidth, height: titleSize.height)
            guard let detailSize else { return (image, title, nil) }
            let start = title.maxX + value2Spacing
            let detail = CGRect(x: start, y: detailTop,
                                width: max(0, min(detailSize.width, trailing - start)), height: detailSize.height)
            return (image, title, detail)
        case .subtitle:
            guard let detailSize else {
                return (image, CGRect(x: leading, y: centred(titleSize.height, in: bounds), width: min(titleSize.width, room),
                                      height: titleSize.height), nil)
            }
            let top = centred(titleSize.height + detailSize.height, in: bounds)
            let title = CGRect(x: leading, y: top - subtitleGap(pointSize: titlePointSize, height: bounds.height),
                               width: min(titleSize.width, room), height: titleSize.height)
            let detail = CGRect(x: leading, y: top + titleSize.height, width: min(detailSize.width, room), height: detailSize.height)
            return (image, title, detail)
        }
    }

    /// The size an image is shown at in a cell of a height: its own, or smaller and as wide as a whole point allows.
    ///
    /// QUIRK: an image taller than the cell is made to fit it; observed with images of 40 to 100 points in cells 30 to 80
    /// points high on Mac Catalyst 27.0, pinned by `CellLabelLayoutTests`.
    public static func fittedImage(_ size: CGSize, height: CGFloat) -> CGSize {
        guard size.height > height, size.height > 0, height > 0 else { return size }
        return CGSize(width: (size.width * height / size.height).rounded(.up), height: height)
    }

    /// The space between a subtitle cell's title and its detail in a cell of a height.
    ///
    /// QUIRK: 3 points for a 17-point title and in proportion for others, to the nearest half point, whatever the font or
    /// the detail's size. In a cell lower than 56.5 points, in the same proportion, there is a point less for each point
    /// that is missing, and none in a row of 44. Observed with titles of 4 to 80 points of four fonts, and in cells of
    /// 15 to 150 points for 19 sizes, on Mac Catalyst 27.0, pinned by `CellLabelLayoutTests` and runCellImageAndSubtitleTests.
    public static func subtitleGap(pointSize: CGFloat, height: CGFloat) -> CGFloat {
        let gap = (pointSize * 3 / 17 * 2).rounded() / 2
        let missing = pointSize * 57.5 / 17 - 1 - height
        return missing < 0 ? gap : max(0, gap - missing.rounded(.down) - 1)
    }

    /// The least a self-sized cell's content takes.
    public static let minimumHeight: CGFloat = 40

    /// The height the content of a cell needs to show its image and labels in full.
    ///
    /// QUIRK: the title and, in a subtitle cell, the detail under it keep a padding of the distance between two lines of
    /// the title's font, its line height and leading, and the whole is taken up to a whole point, to 40 points at least.
    /// An image counts where it is taller, but only if the title may have more than one line. A title of one line, in the
    /// other styles, takes two of those distances less a point instead, empty or not. A value cell's detail adds nothing.
    /// Observed by fitting cells of each style in 9 text styles and in sizes of 6 to 50 points of the system font,
    /// Helvetica and Georgia, on Mac Catalyst 27.0, pinned by `CellLabelLayoutTests` and runCellHeightTests.
    /// - Parameters:
    ///   - imageHeight: the image's height, or nil without an image.
    ///   - titleLines: the most lines the title may have, 0 for any number.
    ///   - titleHeight: the title's height at the width it gets, 0 when it is empty.
    ///   - detailHeight: the detail's, or nil when it has no text.
    ///   - lineSpacing: the distance between two lines of the title's font.
    public static func fittingHeight(style: Style, imageHeight: CGFloat?, titleLines: Int = 0, titleHeight: CGFloat, detailHeight: CGFloat?,
                                     lineSpacing: CGFloat, separator: CGFloat = TableMetrics.separatorHeight) -> CGFloat {
        let content: CGFloat
        if style == .subtitle {
            let text = titleHeight + (detailHeight ?? 0)
            content = titleLines == 1 ? text : max(text, imageHeight ?? 0)
        } else {
            content = titleLines == 1 ? lineSpacing - separator : max(titleHeight, imageHeight ?? 0)
        }
        return max(minimumHeight + TableMetrics.separatorHeight - separator, (content + lineSpacing).rounded(.up))
    }

    /// The width the title gets in a content view of a width, which a self-sized cell wraps it at.
    public static func titleWidth(style: Style, width: CGFloat, leadingMargin: CGFloat, trailingMargin: CGFloat,
                                  imageWidth: CGFloat?, textStart: CGFloat? = nil, indentation: CGFloat = 0) -> CGFloat {
        let image = style == .value2 ? 0 : imageWidth.map { $0 + imageSpacing } ?? 0
        let room = max(0, width - textOffset(after: leadingMargin + image, textStart: textStart, indentation: indentation) - trailingMargin)
        return style == .value2 ? min(value2TitleWidth, room) : room
    }

    /// Where the text begins after the margin and the image.
    ///
    /// QUIRK: an indentation counts from where the separator begins, so that it does not move text that is further in already;
    /// beside an image it counts from there unless the separator was given an inset. Observed with insets of 0 to 90 points,
    /// margins of 0 to 40 and indentations of 0 to 80 on Mac Catalyst 27.0, pinned by `CellLabelLayoutTests` and runIndentedCellTests.
    static func textOffset(after leading: CGFloat, textStart: CGFloat?, indentation: CGFloat) -> CGFloat {
        textStart.map { max(leading, $0 + indentation) } ?? leading + indentation
    }

    /// The offset down the bounds that centres a height, rounded up to a whole point.
    static func centred(_ height: CGFloat, in bounds: CGRect) -> CGFloat {
        bounds.minY + ((bounds.height - height) / 2).rounded(.up)
    }
}
