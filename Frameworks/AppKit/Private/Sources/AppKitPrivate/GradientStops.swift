import Foundation

/// A color stop of a gradient: a position along the gradient and the
/// components, alpha last, of the color there.
public struct GradientStop: Equatable, Sendable {
    /// Where the stop lies along the gradient, normally 0 through 1.
    public var location: Double
    /// The color's components in the gradient's color space, alpha last.
    public var components: [Double]

    /// Makes a stop.
    public init(location: Double, components: [Double]) {
        self.location = location
        self.components = components
    }
}

/// The arithmetic of a gradient: an ordered list of stops and the color
/// between them.
public struct GradientRamp: Equatable, Sendable {
    /// The stops, in ascending order of location.
    public private(set) var stops: [GradientStop]

    /// Makes a ramp from stops given in any order; a single stop is
    /// repeated at the other end, since a gradient needs two.
    ///
    /// QUIRK: stops given out of order are sorted by location and the sort
    /// is stable; a lone color becomes two stops, at 0 and 1; observed on
    /// macOS 27.0.1, pinned by DrawingTests.
    public init(stops given: [GradientStop]) {
        var sorted = given.enumerated().sorted {
            $0.element.location == $1.element.location ? $0.offset < $1.offset : $0.element.location < $1.element.location
        }.map(\.element)
        if sorted.count == 1 {
            var second = sorted[0]
            sorted[0].location = 0
            second.location = 1
            sorted.append(second)
        }
        stops = sorted
    }

    /// Stops for colors spread evenly from 0 to 1.
    public static func evenly(_ colors: [[Double]]) -> GradientRamp {
        let last = Double(max(colors.count - 1, 1))
        return GradientRamp(stops: colors.enumerated().map { GradientStop(location: Double($0.offset) / last, components: $0.element) })
    }

    /// The components at a location: the first stop's before it, the last
    /// stop's after it, and between two stops a straight blend of each
    /// component.
    public func components(at location: Double) -> [Double] {
        guard let first = stops.first, let last = stops.last else { return [] }
        if location <= first.location { return first.components }
        if location >= last.location { return last.components }
        var index = 1
        while stops[index].location < location { index += 1 }
        let lower = stops[index - 1], upper = stops[index]
        let span = upper.location - lower.location
        guard span > 0 else { return upper.components }
        let t = (location - lower.location) / span
        return zip(lower.components, upper.components).map { $0 + ($1 - $0) * t }
    }

    /// The end points of the axis for a gradient drawn at an angle across a
    /// rectangle: the axis passes through the center and reaches the corners
    /// farthest along the direction. The angle is in degrees, anticlockwise
    /// from the positive x axis in the coordinates given (a flipped context
    /// shows it clockwise, as its coordinates are turned over).
    public static func axis(in rect: (x: Double, y: Double, width: Double, height: Double), angle: Double)
        -> (start: (x: Double, y: Double), end: (x: Double, y: Double))
    {
        let radians = angle * .pi / 180
        let dx = cos(radians), dy = sin(radians)
        let half = (abs(rect.width * dx) + abs(rect.height * dy)) / 2
        let cx = rect.x + rect.width / 2, cy = rect.y + rect.height / 2
        return ((cx - dx * half, cy - dy * half), (cx + dx * half, cy + dy * half))
    }
}
