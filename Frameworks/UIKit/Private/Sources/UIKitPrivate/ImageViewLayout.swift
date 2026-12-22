// Where an image view puts its image, and which frame of an animation it
// shows when.

/// A rectangle in a view's coordinates, y growing downwards.
public struct LayoutRect: Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

/// The rectangle a layer contents gravity gives contents of a size. Content
/// modes become gravities in `ContentMode.gravity(mode:)`.
public enum ContentGravity {
    /// Where contents of a size go in the bounds, in the view's coordinates.
    /// Gravities that resize fill, fit or cover the bounds; the others keep
    /// the size and align to the edges they name, read as Core Animation
    /// reads them (bottom is the view's top).
    public static func frame(size: (width: Double, height: Double), bounds: LayoutRect, gravity: String) -> LayoutRect {
        let width = size.width, height = size.height
        switch gravity {
        case "resize":
            return bounds
        case "resizeAspect", "resizeAspectFill":
            guard width > 0, height > 0 else { return bounds }
            let horizontal = bounds.width / width, vertical = bounds.height / height
            let factor = gravity == "resizeAspect" ? min(horizontal, vertical) : max(horizontal, vertical)
            return place(width * factor, height * factor, in: bounds, column: 0.5, row: 0.5)
        default:
            let lower = gravity.lowercased()
            let column = lower.hasSuffix("left") ? 0.0 : lower.hasSuffix("right") ? 1.0 : 0.5
            let row = lower.hasPrefix("bottom") ? 0.0 : lower.hasPrefix("top") ? 1.0 : 0.5
            return place(width, height, in: bounds, column: column, row: row)
        }
    }

    static func place(_ width: Double, _ height: Double, in bounds: LayoutRect, column: Double, row: Double) -> LayoutRect {
        LayoutRect(x: bounds.x + (bounds.width - width) * column, y: bounds.y + (bounds.height - height) * row,
                   width: width, height: height)
    }
}

/// The timing of an image view's animation: frames shown one after another
/// in equal parts of a cycle, for a number of cycles or for good.
public struct ImageAnimation: Equatable, Sendable {
    /// The number of images.
    public var frameCount: Int
    /// The length of one cycle, in seconds.
    public var cycle: Double
    /// The number of cycles; 0 repeats for good.
    public var repeatCount: Int

    /// A cycle of a duration, where a duration of 0 or less shows each image
    /// for a thirtieth of a second.
    public init(frameCount: Int, duration: Double, repeatCount: Int) {
        self.frameCount = frameCount
        cycle = duration > 0 ? duration : Double(frameCount) / 30
        self.repeatCount = repeatCount
    }

    /// The time one image stays.
    public var frameInterval: Double { frameCount > 0 ? cycle / Double(frameCount) : 0 }

    /// The image shown a time after the start; nil once the last cycle ends,
    /// or when there are no images.
    public func frame(at elapsed: Double) -> Int? {
        guard frameCount > 0, cycle > 0 else { return nil }
        let time = max(0, elapsed)
        if repeatCount > 0, time >= cycle * Double(repeatCount) { return nil }
        let step = Int((time / frameInterval).rounded(.down))
        return step % frameCount
    }
}
