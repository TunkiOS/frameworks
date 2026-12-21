import Foundation

/// The size of a button cell, from its title's and image's sizes.
public struct ButtonLayout: Equatable {
    /// NSCellImagePosition: no image 0, image only 1, left 2, right 3, below 4, above 5, overlaps 6, leading 7, trailing 8.
    public var imagePosition: UInt
    /// Whether the button has a bezel.
    public var bordered: Bool
    /// Whether the button is a check box or a radio button.
    public var checkLike: Bool
    /// NSBezelStyle, for the padding of the bezel.
    public var bezelStyle: UInt

    /// Makes the layout of a button.
    public init(imagePosition: UInt, bordered: Bool, checkLike: Bool, bezelStyle: UInt) {
        self.imagePosition = imagePosition
        self.bordered = bordered
        self.checkLike = checkLike
        self.bezelStyle = bezelStyle
    }

    /// A width rounded up to the next half point.
    static func half(_ value: Double) -> Double { (value * 2).rounded(.up) / 2 }

    /// What a bezel adds around the contents, across and the least height.
    /// QUIRK: a push button is 24 wider than its title and 24 high, a small square one 6 wider and 22 high, a circular one 8 wider and 24 high; observed on macOS 27.0.1 with NSButtonCell.cellSize, pinned by ControlTests.
    var bezel: (width: Double, height: Double) {
        switch bezelStyle {
        case 10: return (6, 22)
        case 7: return (8, 24)
        default: return (24, 24)
        }
    }

    /// The size the cell asks for, given its title's width and line height and its image's size (zero without one).
    /// QUIRK: a check box or radio button is its title rounded up to half a point plus 22, by one line; a borderless button is its title rounded up to a whole point plus 4; a button with only an image is the image's size, and 24 wider and 8 higher (at least 24) with a bezel; an image beside the title adds its width and 2; observed on macOS 27.0.1 with NSButtonCell.cellSize, pinned by ControlTests.
    public func cellSize(titleWidth: Double, lineHeight: Double, image: LayoutSize?, hasTitle: Bool) -> LayoutSize {
        if checkLike { return LayoutSize(width: Self.half(titleWidth) + 22, height: lineHeight) }
        if let image, imagePosition == 1 || !hasTitle {
            guard bordered else { return image }
            return LayoutSize(width: image.width + bezel.width, height: max(bezel.height, image.height + 8))
        }
        var width: Double
        var height = lineHeight
        if let image, imagePosition != 0 {
            switch imagePosition {
            case 2, 3, 7, 8: width = image.width + 2 + Self.half(titleWidth)
            default: width = max(image.width, Self.half(titleWidth))
            }
            height = max(height, image.height)
        } else {
            width = bordered ? Self.half(titleWidth) : titleWidth.rounded(.up)
        }
        guard bordered else { return LayoutSize(width: width + 4, height: height) }
        return LayoutSize(width: width + bezel.width, height: max(bezel.height, height))
    }

    /// The rectangle a check box's or radio button's box takes, at the leading edge of the frame.
    /// QUIRK: a check box's box is 16 points square, one point down from the top of an 18 point frame, and its title starts 22 points in; observed on macOS 27.0.1 with NSButtonCell.imageRect(forBounds:) and titleRect(forBounds:), pinned by ControlTests.
    public static func checkBox(in frame: LayoutRect) -> LayoutRect {
        LayoutRect(x: frame.minX, y: frame.minY + (frame.height - 16) / 2, width: 16, height: 16)
    }

    /// The rectangle a check box's title takes.
    public static func checkTitle(in frame: LayoutRect, titleWidth: Double, lineHeight: Double) -> LayoutRect {
        LayoutRect(x: frame.minX + 22, y: frame.minY + (frame.height - lineHeight) / 2, width: half(titleWidth), height: lineHeight)
    }
}

/// The answers of cellAttribute: that follow from a button's masks and image position.
public enum ButtonAttributes {
    /// The value of the NSCellAttribute for a button with these masks (NSCellStyleMask bits: contents 1, push in 2, change gray 4, change background 8), or nil for one the button does not decide.
    /// QUIRK: a button answers its highlight mask for the push-in (2), lights-by-contents (6), lights-by-gray (7) and lights-by-background (9) attributes, its state mask for change-gray (4), change-background (8) and changes-contents (14), and its image position for overlapping (11), horizontal (12) and left-or-bottom (13); observed on macOS 27.0.1 with NSButtonCell, pinned by ControlTests.
    public static func value(_ attribute: UInt, highlights: UInt, shows: UInt, imagePosition: UInt) -> Int? {
        func bit(_ mask: UInt, _ value: UInt) -> Int { mask & value != 0 ? 1 : 0 }
        switch attribute {
        case 2: return bit(highlights, 2)
        case 4: return bit(shows, 4)
        case 6: return bit(highlights, 1)
        case 7: return bit(highlights, 4)
        case 8: return bit(shows, 8)
        case 9: return bit(highlights, 8)
        case 14: return bit(shows, 1)
        case 11: return imagePosition == 6 ? 1 : 0
        case 12: return [2, 3, 7, 8].contains(imagePosition) ? 1 : 0
        case 13: return [2, 4, 7].contains(imagePosition) ? 1 : 0
        default: return nil
        }
    }
}
