/// The part of a picture that is meant to be seen: its size, and how far its middle is from that of the picture.
public struct CleanAperture: Equatable, Sendable {
    public var width: Double, height: Double, right: Double, down: Double
    public init(width: Double, height: Double, right: Double, down: Double) {
        (self.width, self.height, self.right, self.down) = (width, height, right, down)
    }
}

/// The sizes of a picture, from its pixels and what is attached to it.
public struct ImageGeometry: Equatable, Sendable {
    public var width: Double, height: Double
    public var aperture: CleanAperture?
    /// The width of a pixel and its height, in any unit.
    public var pixelAspect: (Double, Double)?
    /// The size to show it with, if that is said outright.
    public var display: (Double, Double)?

    public init(width: Double, height: Double, aperture: CleanAperture? = nil, pixelAspect: (Double, Double)? = nil,
                display: (Double, Double)? = nil) {
        (self.width, self.height, self.aperture, self.pixelAspect, self.display) = (width, height, aperture, pixelAspect, display)
    }

    public static func == (a: ImageGeometry, b: ImageGeometry) -> Bool {
        func same(_ x: (Double, Double)?, _ y: (Double, Double)?) -> Bool { x?.0 == y?.0 && x?.1 == y?.1 }
        return a.width == b.width && a.height == b.height && a.aperture == b.aperture && same(a.pixelAspect, b.pixelAspect)
            && same(a.display, b.display)
    }

    /// The part to be seen, from the lower left corner. It isn't cut to the picture.
    public var cleanRect: (x: Double, y: Double, width: Double, height: Double) {
        guard let aperture else { return (0, 0, width, height) }
        return ((width - aperture.width) / 2 + aperture.right, (height - aperture.height) / 2 - aperture.down, aperture.width, aperture.height)
    }

    /// The size to show the picture with, for square pixels.
    public var displaySize: (width: Double, height: Double) {
        if let display { return (display.0, display.1) }
        let clean = cleanRect
        guard let pixelAspect, pixelAspect.0 != 0, pixelAspect.1 != 0 else { return (clean.width, clean.height) }
        return (clean.width * pixelAspect.0 / pixelAspect.1, clean.height)
    }
}
