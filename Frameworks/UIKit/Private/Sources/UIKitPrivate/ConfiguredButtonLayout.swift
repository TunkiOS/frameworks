import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a button with a configuration puts its image, title and subtitle: the title over the subtitle, and the image on one
/// side of the two.
///
/// QUIRK: the parts are taken together, and the whole is aligned in the button less the content insets, from a pixel of the
/// screen at or before its place; it keeps its size where it is larger than its room, and then reaches out on both sides.
/// Filling puts a part at each end along the line the image and the titles stand on, and is centering across it, or with one
/// part only. Without a title alignment the titles are set toward the image beside them, and in the middle under or over it.
/// Observed with every placement, padding and alignment in buttons of 240 by 80, 200 by 100, 120 by 30, 70 by 40 and 40 by 30
/// points on Mac Catalyst 27.0 (two pixels to a point), pinned by `ConfiguredButtonLayoutTests` and runButtonPlacementTests.
public struct ConfiguredButtonLayout: Equatable, Sendable {
    /// The edge of the titles the image is on, as `NSDirectionalRectEdge` numbers them.
    public enum Placement: UInt, Sendable {
        case top = 1, leading = 2, bottom = 4, trailing = 8
    }

    /// How the title and subtitle are set to each other.
    public enum TitleAlignment: Int, Sendable {
        case automatic, leading, center, trailing
    }

    public var placement: Placement = .leading
    public var titleAlignment: TitleAlignment = .automatic
    /// The space between the image and the titles, and between the title and the subtitle.
    public var imagePadding = 0.0, titlePadding = 0.0
    /// The sizes of the parts; nil for those that are not there.
    public var image: CGSize?, title: CGSize?, subtitle: CGSize?
    /// Center 0, left 1, right 2, fill 3.
    public var horizontalAlignment = 0
    /// Center 0, top 1, bottom 2, fill 3.
    public var verticalAlignment = 0
    public var rightToLeft = false
    /// The pixels to a point of the screen.
    public var scale = 1.0

    public init() {}

    /// The places of the parts.
    public struct Frames: Equatable, Sendable {
        public var image: CGRect?, title: CGRect?, subtitle: CGRect?
        /// The room of the title and subtitle together.
        public var titles = CGRect.zero
    }

    private var isBeside: Bool { placement == .leading || placement == .trailing }

    /// The size of the title and subtitle together.
    public var titlesSize: CGSize {
        switch (title, subtitle) {
        case (let title?, let subtitle?):
            return CGSize(width: max(title.width, subtitle.width), height: title.height + subtitle.height + titlePadding)
        case (let only?, nil), (nil, let only?): return only
        case (nil, nil): return .zero
        }
    }

    private var hasTitles: Bool { title != nil || subtitle != nil }
    private var gap: Double { image != nil && hasTitles ? imagePadding : 0 }

    /// The size of all the parts.
    public var size: CGSize {
        let (image, titles) = (image ?? .zero, titlesSize)
        return isBeside ? CGSize(width: image.width + titles.width + gap, height: max(image.height, titles.height))
                        : CGSize(width: max(image.width, titles.width), height: image.height + titles.height + gap)
    }

    /// How wide the titles may be in a room of a width; nothing or less where there is none left.
    public func titlesWidth(in width: Double) -> Double { isBeside ? width - (image?.width ?? 0) - gap : width }

    /// The places of the parts in the button less its content insets.
    public func frames(in content: CGRect) -> Frames {
        guard rightToLeft else { return leftToRight(in: content, alignment: horizontalAlignment) }
        var made = leftToRight(in: content, alignment: horizontalAlignment == 1 ? 2 : horizontalAlignment == 2 ? 1 : horizontalAlignment)
        func turned(_ rect: CGRect) -> CGRect { CGRect(x: content.minX + content.maxX - rect.maxX, y: rect.minY, width: rect.width, height: rect.height) }
        made.image = made.image.map(turned)
        made.title = made.title.map(turned)
        made.subtitle = made.subtitle.map(turned)
        made.titles = turned(made.titles)
        return made
    }

    private func down(_ value: Double) -> Double { (value * scale).rounded(.down) / scale }
    private func up(_ value: Double) -> Double { (value * scale).rounded(.up) / scale }

    /// Where something of a length starts in a room: 1 at its start, 2 at its end, and in the middle otherwise.
    private func start(_ length: Double, from low: Double, room: Double, alignment: Int) -> Double {
        switch alignment {
        case 1: return down(low)
        case 2: return down(low + room - length)
        default: return down(low + (room - length) / 2)
        }
    }

    private func leftToRight(in content: CGRect, alignment: Int) -> Frames {
        let whole = size, titles = titlesSize, picture = image ?? .zero
        let fills = image != nil && hasTitles && (isBeside ? alignment : verticalAlignment) == 3
        let x = start(whole.width, from: content.minX, room: content.width, alignment: alignment)
        let y = start(whole.height, from: content.minY, room: content.height, alignment: verticalAlignment)
        let imageFirst = placement == .leading || placement == .top
        var imageOrigin = CGPoint(x: x, y: y), titlesOrigin = CGPoint(x: x, y: y)
        if isBeside {
            let (first, last) = fills ? (down(content.minX), { down(content.maxX - $0) }) : (x, { x + whole.width - $0 })
            imageOrigin.x = imageFirst ? first : last(picture.width)
            titlesOrigin.x = imageFirst ? last(titles.width) : first
            imageOrigin.y = y + up((whole.height - picture.height) / 2)
            titlesOrigin.y = y + up((whole.height - titles.height) / 2)
        } else {
            let (first, last) = fills ? (down(content.minY), { down(content.maxY - $0) }) : (y, { y + whole.height - $0 })
            imageOrigin.y = imageFirst ? first : last(picture.height)
            titlesOrigin.y = imageFirst ? last(titles.height) : first
            imageOrigin.x = x + down((whole.width - picture.width) / 2)
            titlesOrigin.x = x + down((whole.width - titles.width) / 2)
        }
        var made = Frames()
        made.titles = CGRect(origin: titlesOrigin, size: titles)
        if image != nil { made.image = CGRect(origin: imageOrigin, size: picture) }
        func across(_ width: Double) -> Double {
            let shown: TitleAlignment = titleAlignment != .automatic ? titleAlignment
                : image == nil || placement == .leading ? .leading : placement == .trailing ? .trailing : .center
            switch shown {
            case .trailing: return titlesOrigin.x + titles.width - width
            case .center: return titlesOrigin.x + down((titles.width - width) / 2)
            default: return titlesOrigin.x
            }
        }
        if let title { made.title = CGRect(origin: CGPoint(x: across(title.width), y: titlesOrigin.y), size: title) }
        if let subtitle {
            let top = title.map { $0.height + titlePadding } ?? 0
            made.subtitle = CGRect(origin: CGPoint(x: across(subtitle.width), y: titlesOrigin.y + top), size: subtitle)
        }
        return made
    }
}
