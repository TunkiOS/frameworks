/// A part of the controls that are drawn over a movie: how big it is, and what is where in it.
///
/// Sizes don't depend on whether the coordinates are flipped, nor on the size of control.
public enum ControlWidget: Equatable, Sendable {
    /// A panel behind controls, with corners of a radius.
    case background(radius: Double = 8)
    case popUpBackground(radius: Double = 11)
    case button
    /// A capsule, or one with straight ends.
    case container(roundsLeft: Bool = false, roundsRight: Bool = false)
    /// A symbol of a natural size.
    case image(natural: MovieSize)
    /// A line with a knob at a fraction of it, if there is one.
    case slider(fraction: Double?, isVertical: Bool = false)
    case sliderThumb

    /// How far along a circle's radius its corner is from that of the square around it.
    private static let cornerInset = 1 - 0.5.squareRoot()
    private static let buttonRadius = 4.0, containerHeight = 13.0

    /// The corners' radius of the shapes that have one.
    public var radius: Double? {
        switch self {
        case .background(let radius), .popUpBackground(let radius): radius
        case .button: Self.buttonRadius
        case .container, .image, .slider, .sliderThumb: nil
        }
    }

    /// The part of a rectangle it takes.
    public func bounds(in rect: MovieRect) -> MovieRect {
        switch self {
        case .background, .popUpBackground, .button, .image: rect
        case .container: MovieRect(x: rect.x, y: rect.y, width: rect.width, height: Self.containerHeight)
        case .slider(_, let isVertical):
            isVertical ? MovieRect(x: rect.x, y: rect.y, width: 10, height: rect.height)
                : MovieRect(x: rect.x, y: rect.y, width: rect.width, height: 10)
        case .sliderThumb: MovieRect(x: rect.x + rect.width / 2 - 5, y: rect.y + rect.height / 2 - 5, width: 10, height: 10)
        }
    }

    /// Where something can be put in it, clear of its edge. Nil if it has no inside, and
    /// `.some(nil)` if it is too small for one.
    public func contentBounds(in rect: MovieRect) -> MovieRect?? {
        let bounds = bounds(in: rect), left: Double, right: Double, rise: Double
        if let radius {
            left = 1 + radius * Self.cornerInset
            (right, rise) = (left, left)
        } else if case .container(let roundsLeft, let roundsRight) = self {
            (left, right, rise) = (roundsLeft ? 7 : 1, roundsRight ? 7 : 1, 1)
        } else {
            return .none
        }
        let content = MovieRect(x: bounds.x + left, y: bounds.y + rise, width: bounds.width - left - right, height: bounds.height - 2 * rise)
        return .some(content.width < 0 || content.height < 0 ? nil : content)
    }

    /// What drawing it touches, which is more than its bounds where there is a shadow.
    public func extent(in rect: MovieRect) -> MovieRect {
        let bounds = bounds(in: rect)
        switch self {
        case .button: return MovieRect(x: bounds.x, y: bounds.y - 1, width: bounds.width, height: bounds.height + 1)
        case .slider(_, false): return MovieRect(x: bounds.x, y: bounds.y + 4, width: bounds.width, height: 6)
        case .sliderThumb: return MovieRect(x: bounds.x - 1, y: bounds.y, width: 12, height: 12)
        default: return bounds
        }
    }

    public func thumbBounds(in rect: MovieRect) -> MovieRect? {
        guard case .slider(let fraction?, let isVertical) = self else { return nil }
        let bounds = bounds(in: rect), along = max(min(fraction, 1), 0)
        return isVertical ? MovieRect(x: bounds.x + 1, y: bounds.y + along * (bounds.height - 8), width: 8, height: 8)
            : MovieRect(x: bounds.x + along * (bounds.width - 10), y: bounds.y + 2, width: 10, height: 10)
    }

    public func trackBounds(in rect: MovieRect) -> MovieRect? {
        guard case .slider(_, let isVertical) = self else { return nil }
        let bounds = bounds(in: rect)
        return isVertical ? MovieRect(x: bounds.x, y: bounds.y + 4, width: 10, height: bounds.height - 8)
            : MovieRect(x: bounds.x + 5, y: bounds.y + 4, width: bounds.width - 10, height: 6)
    }

    public func minimumSize(in rect: MovieRect) -> MovieSize? {
        if let radius { return MovieSize(width: 2 * radius + 1, height: 2 * radius + 1) }
        if case .container = self { return MovieSize(width: 14, height: Self.containerHeight) }
        return fixedSize(in: rect)
    }

    public func maximumSize(in rect: MovieRect) -> MovieSize? {
        if case .container = self { return MovieSize(width: .infinity, height: Self.containerHeight) }
        return fixedSize(in: rect)
    }

    public func naturalSize(in rect: MovieRect) -> MovieSize? {
        switch self {
        case .container: MovieSize(width: 0, height: Self.containerHeight)
        case .image(let natural): natural
        default: fixedSize(in: rect)
        }
    }

    /// The size of what has only one.
    private func fixedSize(in rect: MovieRect) -> MovieSize? {
        switch self {
        case .sliderThumb: return MovieSize(width: 10, height: 10)
        case .slider:
            let extent = extent(in: rect)
            return MovieSize(width: extent.width, height: extent.height)
        default: return nil
        }
    }

    /// What is at a point. The raw values are those the framework returns.
    public enum Part: Int, Sendable {
        case nothing = -1
        /// Its edge, or all of something without an inside.
        case body = 0
        case content, thumb
        /// The track on the side of lower values, and on that of higher ones.
        case beforeThumb, afterThumb
    }

    public func part(atX x: Double, y: Double, in rect: MovieRect) -> Part {
        let bounds = bounds(in: rect)
        switch self {
        case .sliderThumb: return Self.isInOval(x, y, bounds) ? .body : .nothing
        case .image: return bounds.contains(x: x, y: y) ? .body : .nothing
        case .slider(_, let isVertical):
            if let thumb = thumbBounds(in: rect), extent(in: rect).contains(x: x, y: y) {
                if Self.isInOval(x, y, thumb) { return .thumb }
                return (isVertical ? y < thumb.y + thumb.height / 2 : x < thumb.x + thumb.width / 2) ? .beforeThumb : .afterThumb
            }
            return extent(in: rect).contains(x: x, y: y) ? .body : .nothing
        case .background, .popUpBackground, .button, .container:
            var corners = (left: radius ?? 0, right: radius ?? 0)
            if case .container(let roundsLeft, let roundsRight) = self { corners = (roundsLeft ? 6.5 : 0, roundsRight ? 6.5 : 0) }
            guard Self.isInside(x, y, bounds, corners: corners) else { return .nothing }
            return contentBounds(in: rect).flatMap { $0 }?.contains(x: x, y: y) == true ? .content : .body
        }
    }

    private static func isInOval(_ x: Double, _ y: Double, _ oval: MovieRect) -> Bool {
        let across = (x - oval.x) / oval.width * 2 - 1, up = (y - oval.y) / oval.height * 2 - 1
        return across * across + up * up <= 1
    }

    private static func isInside(_ x: Double, _ y: Double, _ rect: MovieRect, corners: (left: Double, right: Double)) -> Bool {
        guard rect.contains(x: x, y: y) else { return false }
        let isLeft = x < rect.x + rect.width / 2
        let radius = min(isLeft ? corners.left : corners.right, rect.width / 2, rect.height / 2)
        let across = radius - (isLeft ? x - rect.x : rect.x + rect.width - x)
        let up = radius - min(y - rect.y, rect.y + rect.height - y)
        return across <= 0 || up <= 0 || across * across + up * up <= radius * radius
    }
}
