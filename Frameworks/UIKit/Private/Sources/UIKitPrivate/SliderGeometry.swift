/// Where a slider's track and thumb lie in its bounds, and which value a
/// point along the track stands for.
public enum SliderGeometry {
    /// The thumb's width.
    /// QUIRK: the thumb is 37 by 24 points and the track 6 points high; observed on Mac Catalyst 27.0 through UISlider's thumbRectForBounds:trackRect:value: and trackRectForBounds:, pinned by runValueControlTests.
    public static let thumbWidth: Double = 37
    /// The thumb's height.
    public static let thumbHeight: Double = 24
    /// The track's height.
    public static let trackHeight: Double = 6
    /// The height a slider takes.
    public static let height: Double = 34
    /// The gap between a value image and the track.
    /// QUIRK: it is 11 points, and an image larger than the slider keeps its size; observed on Mac Catalyst 27.0 with images
    /// from 5 to 100 points, pinned by runMirroredControlTests.
    public static let imageGap: Double = 11

    /// The track: the bounds' width, less the room of any value images, centered up and down.
    public static func trackRect(bounds: Box, minimumImageWidth: Double = 0, maximumImageWidth: Double = 0, rightToLeft: Bool = false) -> Box {
        let (first, last) = rightToLeft ? (maximumImageWidth, minimumImageWidth) : (minimumImageWidth, maximumImageWidth)
        let leading = first > 0 ? first + imageGap : 0
        let trailing = last > 0 ? last + imageGap : 0
        return Box(x: bounds.x + leading, y: bounds.midY - trackHeight / 2,
                   width: max(bounds.width - leading - trailing, 0), height: trackHeight)
    }

    /// The thumb for a fraction of the range, counted from the right from right to left: it moves over the track's width less its own, on whole points, centered on the bounds up and down.
    public static func thumbRect(bounds: Box, track: Box, fraction: Double, rightToLeft: Bool = false) -> Box {
        let travel = max(track.width - thumbWidth, 0)
        let share = min(max(fraction, 0), 1)
        let x = track.x + (travel * (rightToLeft ? 1 - share : share)).rounded()
        return Box(x: x, y: (bounds.midY - thumbHeight / 2).rounded(), width: thumbWidth, height: thumbHeight)
    }

    /// The image at one end at its own size, centered up and down.
    public static func valueImageRect(bounds: Box, imageWidth: Double, imageHeight: Double, atMaximumEnd: Bool) -> Box {
        guard imageWidth > 0, imageHeight > 0 else { return .zero }
        return Box(x: atMaximumEnd ? bounds.maxX - imageWidth : bounds.x, y: bounds.midY - imageHeight / 2, width: imageWidth, height: imageHeight)
    }

    /// The size a slider takes with value images: the thumb's width and the images beside it, and at least the slider's height.
    public static func fittingSize(minimumImage: (width: Double, height: Double), maximumImage: (width: Double, height: Double)) -> (width: Double, height: Double) {
        let sides = [minimumImage.width, maximumImage.width].map { $0 > 0 ? $0 + imageGap : 0 }
        return (thumbWidth + sides[0] + sides[1], max(height, minimumImage.height, maximumImage.height))
    }

    /// The fraction a thumb dragged so that its middle is at `x` stands for.
    public static func fraction(atThumbCenter x: Double, track: Box, rightToLeft: Bool = false) -> Double {
        let travel = track.width - thumbWidth
        guard travel > 0 else { return 0 }
        let share = min(max((x - track.x - thumbWidth / 2) / travel, 0), 1)
        return rightToLeft ? 1 - share : share
    }
}
