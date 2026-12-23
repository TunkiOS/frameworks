import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a list content view puts its image, text and secondary text.
///
/// The rules come from frames measured on Mac Catalyst 27 with the cell, subtitle cell, value cell
/// and header configurations:
///
/// - The content sits inside the layout margins. The image comes first at the leading margin; the
///   texts start `imageToTextPadding` after it, or after the reserved width when that is wider.
/// - The text is above the secondary text with `textToSecondaryTextVerticalPadding` between them.
///   With `prefersSideBySideTextAndSecondaryText`, the secondary text instead ends at the trailing
///   margin on the text's line, when both fit on the line with the horizontal padding between them.
/// - The image and the block of text are each centred down the space inside the margins; offsets
///   down the view are rounded up to a whole point.
/// - The fitting size is the margins plus the larger of the image's and the texts' extents.
public enum ListContentLayout {
    /// The content to place.
    public struct Content: Sendable {
        /// The layout margins: top, leading, bottom, trailing.
        public var margins: (top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat)
        /// The image's size, or nil without an image.
        public var imageSize: CGSize?
        /// The space kept for the image; zero in a dimension keeps none.
        public var reservedImageSize: CGSize
        /// The space between the image and the texts.
        public var imageToTextPadding: CGFloat
        /// The space between the text and secondary text side by side.
        public var horizontalPadding: CGFloat
        /// The space between the text and secondary text stacked.
        public var verticalPadding: CGFloat
        /// Whether the texts go side by side when they fit.
        public var prefersSideBySide: Bool

        /// Content with the given margins and paddings and no image.
        public init(margins: (top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat), imageSize: CGSize? = nil,
                    reservedImageSize: CGSize = .zero, imageToTextPadding: CGFloat = 16, horizontalPadding: CGFloat = 8,
                    verticalPadding: CGFloat = 4, prefersSideBySide: Bool = false) {
            self.margins = margins
            self.imageSize = imageSize
            self.reservedImageSize = reservedImageSize
            self.imageToTextPadding = imageToTextPadding
            self.horizontalPadding = horizontalPadding
            self.verticalPadding = verticalPadding
            self.prefersSideBySide = prefersSideBySide
        }
    }

    /// The frames of the parts that are shown, and the size the content needs.
    public struct Frames: Equatable, Sendable {
        public var image: CGRect?
        public var text: CGRect?
        public var secondaryText: CGRect?
        public var fittingSize: CGSize
    }

    /// The width left for the texts in a view of the given width.
    public static func textWidth(_ content: Content, width: CGFloat) -> CGFloat {
        max(0, width - content.margins.leading - content.margins.trailing - imageColumn(content))
    }

    /// Places the parts in bounds. `measure` gives a text's size for the width it may take, the first
    /// argument saying whether it is the secondary text; a nil result means that text is not shown.
    public static func frames(_ content: Content, in bounds: CGRect, measure: (_ secondary: Bool, _ width: CGFloat) -> CGSize?) -> Frames {
        let margins = content.margins
        let leading = bounds.minX + margins.leading
        let trailing = bounds.maxX - margins.trailing
        let column = imageColumn(content)
        let textLeading = leading + column
        let room = max(0, trailing - textLeading)

        var text = measure(false, room).map { CGSize(width: min($0.width, room), height: $0.height) }
        var secondary: CGSize?
        var sideBySide = false
        if content.prefersSideBySide, let first = text, let second = measure(true, room),
           first.width + content.horizontalPadding + second.width <= room {
            secondary = second
            sideBySide = true
        } else {
            secondary = measure(true, room).map { CGSize(width: min($0.width, room), height: $0.height) }
        }
        if text == nil && secondary == nil { text = nil }

        let textsHeight: CGFloat
        switch (text, secondary) {
        case let (first?, second?):
            textsHeight = sideBySide ? max(first.height, second.height) : first.height + content.verticalPadding + second.height
        case let (only?, nil), let (nil, only?):
            textsHeight = only.height
        default:
            textsHeight = 0
        }
        let imageHeight = content.imageSize.map { max($0.height, content.reservedImageSize.height) } ?? 0
        let contentHeight = max(textsHeight, imageHeight)
        let innerTop = bounds.minY + margins.top
        let innerHeight = max(0, bounds.height - margins.top - margins.bottom)

        var frames = Frames(image: nil, text: nil, secondaryText: nil,
                            fittingSize: CGSize(width: margins.leading + column + textsWidth(text, secondary, sideBySide, content)
                                                    + margins.trailing,
                                                height: margins.top + contentHeight + margins.bottom))
        if let size = content.imageSize {
            let columnWidth = max(size.width, content.reservedImageSize.width)
            frames.image = CGRect(x: leading + (columnWidth - size.width) / 2, y: innerTop + centred(size.height, in: innerHeight),
                                  width: size.width, height: size.height)
        }
        let top = innerTop + centred(textsHeight, in: innerHeight)
        if let first = text {
            frames.text = CGRect(x: textLeading, y: sideBySide ? top + centred(first.height, in: textsHeight) : top,
                                 width: first.width, height: first.height)
        }
        if let second = secondary {
            if sideBySide {
                frames.secondaryText = CGRect(x: trailing - second.width, y: top + centred(second.height, in: textsHeight),
                                              width: second.width, height: second.height)
            } else {
                let y = text.map { top + $0.height + content.verticalPadding } ?? top
                frames.secondaryText = CGRect(x: textLeading, y: y, width: second.width, height: second.height)
            }
        }
        return frames
    }

    /// The width the image and its padding take before the texts.
    static func imageColumn(_ content: Content) -> CGFloat {
        guard let size = content.imageSize else { return 0 }
        return max(size.width, content.reservedImageSize.width) + content.imageToTextPadding
    }

    static func textsWidth(_ text: CGSize?, _ secondary: CGSize?, _ sideBySide: Bool, _ content: Content) -> CGFloat {
        switch (text, secondary) {
        case let (first?, second?):
            return sideBySide ? first.width + content.horizontalPadding + second.width : max(first.width, second.width)
        case let (only?, nil), let (nil, only?):
            return only.width
        default:
            return 0
        }
    }

    /// The offset that centres a length in a space, rounded up to a whole point.
    static func centred(_ length: CGFloat, in space: CGFloat) -> CGFloat {
        max(0, ((space - length) / 2).rounded(.up))
    }
}
