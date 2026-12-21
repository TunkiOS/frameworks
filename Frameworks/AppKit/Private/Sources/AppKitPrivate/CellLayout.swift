import Foundation

/// The frame a cell draws around its contents.
public enum CellBorder: Equatable {
    /// No frame.
    case none
    /// A plain line.
    case bordered
    /// A sunken bezel.
    case bezeled

    /// The border of a cell with these flags; the bezel wins over the line.
    public init(bordered: Bool, bezeled: Bool) {
        self = bezeled ? .bezeled : bordered ? .bordered : .none
    }

    /// How far the text sits inside the cell's bounds on each side.
    /// QUIRK: titleRectForBounds: insets a plain cell by nothing, a bordered one by 2 and a bezeled one by 3 on every side; observed on macOS 27.0.1 with NSCell, pinned by ControlTests.
    public var titleInset: Double {
        switch self {
        case .none: return 0
        case .bordered: return 2
        case .bezeled: return 3
        }
    }

    /// What the frame adds to the size of the text.
    /// QUIRK: cellSize is the text's size plus 4 across for a plain cell, plus 8 across and 4 down for a bordered one and plus 10 across and 6 down for a bezeled one; observed on macOS 27.0.1 with NSCell, pinned by ControlTests.
    public var sizePadding: LayoutSize {
        switch self {
        case .none: return LayoutSize(width: 4, height: 0)
        case .bordered: return LayoutSize(width: 8, height: 4)
        case .bezeled: return LayoutSize(width: 10, height: 6)
        }
    }
}

/// Where a cell puts its text and pictures inside the rectangle it is given.
public enum CellLayout {
    /// The rectangle the text goes in.
    public static func titleRect(forBounds rect: LayoutRect, border: CellBorder) -> LayoutRect {
        let inset = border.titleInset
        return LayoutRect(x: rect.minX + inset, y: rect.minY + inset,
                      width: max(0, rect.width - 2 * inset), height: max(0, rect.height - 2 * inset))
    }

    /// The size a text cell asks for, given the size of its text.
    public static func textCellSize(text: LayoutSize, lineHeight: Double, border: CellBorder) -> LayoutSize {
        let padding = border.sizePadding
        return LayoutSize(width: text.width + padding.width, height: max(text.height, lineHeight) + padding.height)
    }

    /// An image of the size, scaled down proportionally to fit the frame
    /// (or up as well, when asked), centered.
    public static func fittedRect(for size: LayoutSize, in frame: LayoutRect, scaleUp: Bool = false) -> LayoutRect {
        guard size.width > 0, size.height > 0 else { return .zero }
        var scale = min(frame.width / size.width, frame.height / size.height)
        if !scaleUp { scale = min(scale, 1) }
        let drawn = LayoutSize(width: size.width * scale, height: size.height * scale)
        return LayoutRect(x: frame.midX - drawn.width / 2, y: frame.midY - drawn.height / 2, width: drawn.width, height: drawn.height)
    }

    /// The rectangle a plain cell gives its image: the image's own size, centered, on each axis where it fits, and the whole frame on an axis where it does not.
    /// QUIRK: imageRectForBounds: of an NSCell with a 16 by 8 image is (42, 6, 16, 8) in a 100 by 20 frame, (2, 0, 16, 4) in a 20 by 4 one and (0, 6, 10, 8) in a 10 by 20 one; observed on macOS 27.0.1, pinned by ControlTests.
    public static func imageRect(for size: LayoutSize, in frame: LayoutRect) -> LayoutRect {
        var rect = frame
        if size.width <= frame.width {
            rect.x = frame.midX - size.width / 2
            rect.width = size.width
        }
        if size.height <= frame.height {
            rect.y = frame.midY - size.height / 2
            rect.height = size.height
        }
        return rect
    }

    /// A rectangle drawn at the size and scaled as an image cell or image view scales its picture.
    /// `scaling` is NSImageScaling: proportionally down 0, axes independently 1, none 2, proportionally up or down 3.
    public static func scaledRect(for size: LayoutSize, in frame: LayoutRect, scaling: UInt) -> LayoutRect {
        switch scaling {
        case 1: return frame
        case 2: return LayoutRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2, width: size.width, height: size.height)
        case 3: return fittedRect(for: size, in: frame, scaleUp: true)
        default: return fittedRect(for: size, in: frame)
        }
    }
}

/// NSCellHitResult, as a cell answers hitTestForEvent:inRect:ofView:.
public struct CellHit: OptionSet, Equatable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    /// The point is on what the cell shows.
    public static let contentArea = CellHit(rawValue: 1)
    /// The point is on text the user can edit.
    public static let editableTextArea = CellHit(rawValue: 2)
    /// The point is on a part that follows the mouse.
    public static let trackableArea = CellHit(rawValue: 4)

    /// What a click at a point inside or outside a cell's frame reaches.
    /// QUIRK: a text cell answers content inside its frame, with editable text added when it is editable and trackable when it follows the mouse (a button cell: 5); an image cell answers content only on its image; outside the frame every cell answers nothing; observed on macOS 27.0.1, pinned by ControlTests.
    public static func of(inside: Bool, isImage: Bool, onImage: Bool, editable: Bool, tracks: Bool) -> CellHit {
        guard inside else { return [] }
        if isImage { return onImage ? .contentArea : [] }
        var hit: CellHit = .contentArea
        if editable { hit.insert(.editableTextArea) }
        if tracks { hit.insert(.trackableArea) }
        return hit
    }
}

/// The frame an image cell draws around its picture (NSImageFrameStyle:
/// none 0, photo 1, gray bezel 2, groove 3, button 4).
public enum ImageFrame {
    /// How far the picture sits inside the bounds: left, bottom, right and top, for bounds that are not flipped.
    /// QUIRK: drawingRectForBounds: of an NSImageCell in 100 by 40 is the bounds with no frame, (1, 2, 97, 37) with the photo frame, 8 in on every side with the gray bezel and 2 in with the groove and the button frames; observed on macOS 27.0.1, pinned by ControlTests.
    public static func insets(style: UInt) -> (left: Double, bottom: Double, right: Double, top: Double) {
        switch style {
        case 1: return (1, 2, 2, 1)
        case 2: return (8, 8, 8, 8)
        case 3, 4: return (2, 2, 2, 2)
        default: return (0, 0, 0, 0)
        }
    }

    /// The picture's rectangle inside the bounds.
    public static func drawingRect(forBounds rect: LayoutRect, style: UInt, flipped: Bool) -> LayoutRect {
        let inset = insets(style: style)
        let top = flipped ? inset.top : inset.bottom
        let bottom = flipped ? inset.bottom : inset.top
        return LayoutRect(x: rect.minX + inset.left, y: rect.minY + top,
                      width: max(0, rect.width - inset.left - inset.right), height: max(0, rect.height - top - bottom))
    }

    /// The size an image cell asks for: the frame's own, whatever the picture.
    /// QUIRK: NSImageCell.cellSize is 0 by 0 with no frame, 6 by 6 with the photo frame, 18 by 21 with the gray bezel and 4 by 4 with the groove and button frames, with or without an image; observed on macOS 27.0.1, pinned by ControlTests.
    public static func cellSize(style: UInt) -> LayoutSize {
        switch style {
        case 1: return LayoutSize(width: 6, height: 6)
        case 2: return LayoutSize(width: 18, height: 21)
        case 3, 4: return LayoutSize(width: 4, height: 4)
        default: return .zero
        }
    }

    /// Where the picture goes in the frame by NSImageAlignment (center 0, top 1, top left 2, top right 3, left 4, bottom 5, bottom left 6, bottom right 7, right 8), for coordinates whose y grows upward.
    public static func aligned(_ size: LayoutSize, in frame: LayoutRect, alignment: UInt) -> LayoutRect {
        var x = frame.midX - size.width / 2
        var y = frame.midY - size.height / 2
        switch alignment {
        case 2, 4, 6: x = frame.minX
        case 3, 7, 8: x = frame.maxX - size.width
        default: break
        }
        switch alignment {
        case 1, 2, 3: y = frame.maxY - size.height
        case 5, 6, 7: y = frame.minY
        default: break
        }
        return LayoutRect(x: x, y: y, width: size.width, height: size.height)
    }
}
