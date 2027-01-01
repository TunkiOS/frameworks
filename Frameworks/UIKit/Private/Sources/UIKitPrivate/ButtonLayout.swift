/// Insets of the four edges of a rectangle, in plain numbers.
public struct EdgeInsets: Equatable, Sendable {
    /// The top inset.
    public var top: Double
    /// The left inset.
    public var left: Double
    /// The bottom inset.
    public var bottom: Double
    /// The right inset.
    public var right: Double

    /// Makes insets.
    public init(top: Double = 0, left: Double = 0, bottom: Double = 0, right: Double = 0) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
    }

    /// No insets.
    public static let zero = EdgeInsets()

    /// A rectangle made smaller by the insets; negative ones make it larger.
    public func inset(_ box: Box) -> Box {
        Box(x: box.x + left, y: box.y + top, width: box.width - left - right, height: box.height - top - bottom)
    }
}

/// Where a button puts its image and title: the image before the title (on its right from right to left), the
/// two side by side as one group, placed in the content rectangle by the
/// control's alignments. A title or image edge inset moves that part alone.
public struct ButtonLayout: Equatable {
    /// The horizontal alignment: center 0, left 1, right 2, fill 3 (leading and trailing already resolved).
    public var horizontalAlignment: Int
    /// The vertical alignment: center 0, top 1, bottom 2, fill 3.
    public var verticalAlignment: Int
    /// The insets of the content inside the bounds.
    public var contentInsets: EdgeInsets
    /// The insets that move the title.
    public var titleInsets: EdgeInsets
    /// The insets that move the image.
    public var imageInsets: EdgeInsets

    /// Whether the title is on the left of the image.
    ///
    /// QUIRK: the insets are not turned around with the two, and where the alignment fills the button, the image stays on the
    /// left. Observed with every alignment, with insets and without, on Mac Catalyst 27.0, pinned by `ConfiguredButtonLayoutTests` and
    /// runMirroredControlTests.
    public var rightToLeft: Bool

    /// Makes a layout.
    public init(horizontalAlignment: Int = 0, verticalAlignment: Int = 0, contentInsets: EdgeInsets = .zero,
                titleInsets: EdgeInsets = .zero, imageInsets: EdgeInsets = .zero, rightToLeft: Bool = false) {
        self.rightToLeft = rightToLeft
        self.horizontalAlignment = horizontalAlignment
        self.verticalAlignment = verticalAlignment
        self.contentInsets = contentInsets
        self.titleInsets = titleInsets
        self.imageInsets = imageInsets
    }

    /// The content rectangle: the bounds less the content insets.
    public func contentRect(bounds: Box) -> Box { contentInsets.inset(bounds) }

    /// The place of one part of the image and title group, `offset` from the start of the group; it keeps its height where
    /// it is taller than its room, unless it `fits`.
    private func place(width: Double, height: Double, groupWidth: Double, offset: Double, in content: Box, insets: EdgeInsets, fits: Bool) -> Box {
        let area = insets.inset(content)
        let groupX: Double
        var w = width
        switch horizontalAlignment {
        case 1: groupX = area.x
        case 2: groupX = area.maxX - groupWidth
        case 3:
            groupX = area.x
            if groupWidth > 0 { w = max(width + (area.width - groupWidth) * (width / groupWidth), 0) }
        default: groupX = area.x + (area.width - groupWidth) / 2
        }
        let fittedHeight = fits ? min(height, max(area.height, 0)) : height
        let y: Double, h: Double
        switch verticalAlignment {
        case 1: y = area.y; h = fittedHeight
        case 2: y = area.maxY - fittedHeight; h = fittedHeight
        case 3: y = area.y; h = max(area.height, 0)
        default: y = area.y + (area.height - fittedHeight) / 2; h = fittedHeight
        }
        return Box(x: groupX + offset, y: y, width: w, height: h)
    }

    /// The title's rectangle in a content rectangle, after an image of a width.
    ///
    /// QUIRK: a title taller than the content is not cut: it reaches out of it, and of the button, on both sides, or past
    /// the edge it is not aligned to. Observed with fonts of 18 and 30 points in buttons 10 to 60 points high, in each
    /// vertical alignment, on Mac Catalyst 27.0, pinned by `ConfiguredButtonLayoutTests` and runButtonKindPictureTests.
    public func titleRect(content: Box, titleWidth: Double, titleHeight: Double, imageWidth: Double) -> Box {
        let room = titleInsets.inset(content).width - imageWidth
        let width = max(min(titleWidth, room), 0)
        let group = imageWidth + width
        var rect = place(width: width, height: titleHeight, groupWidth: group, offset: rightToLeft && horizontalAlignment != 3 ? 0 : imageWidth, in: content, insets: titleInsets, fits: false)
        if horizontalAlignment == 3 { rect.x = titleInsets.inset(content).x + imageWidth; rect.width = max(room, 0) }
        return rect
    }

    /// The image's rectangle in a content rectangle, before a title of a width; it is no taller than the content.
    public func imageRect(content: Box, imageWidth: Double, imageHeight: Double, titleWidth: Double) -> Box {
        let area = imageInsets.inset(content)
        let width = min(imageWidth, max(area.width, 0))
        let title = max(min(titleWidth, area.width - width), 0)
        var rect = place(width: width, height: imageHeight, groupWidth: width + title, offset: rightToLeft && horizontalAlignment != 3 ? title : 0, in: content, insets: imageInsets, fits: true)
        if horizontalAlignment == 3 { rect.x = area.x; rect.width = width }
        return rect
    }

    /// The size that fits a title and an image: both side by side, the taller one's height, with the content insets around.
    public func fittingSize(titleWidth: Double, titleHeight: Double, imageWidth: Double, imageHeight: Double) -> (width: Double, height: Double) {
        (titleWidth + imageWidth + contentInsets.left + contentInsets.right,
         max(titleHeight, imageHeight) + contentInsets.top + contentInsets.bottom)
    }
}
