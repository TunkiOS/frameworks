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
    public static let imageGap: Double = 8

    /// The track: the bounds' width, less the room of any value images, centered up and down.
    public static func trackRect(bounds: Box, minimumImageWidth: Double = 0, maximumImageWidth: Double = 0) -> Box {
        let leading = minimumImageWidth > 0 ? minimumImageWidth + imageGap : 0
        let trailing = maximumImageWidth > 0 ? maximumImageWidth + imageGap : 0
        return Box(x: bounds.x + leading, y: bounds.midY - trackHeight / 2,
                   width: max(bounds.width - leading - trailing, 0), height: trackHeight)
    }

    /// The thumb for a fraction of the range: it moves over the track's width less its own, on whole points, centered on the bounds up and down.
    public static func thumbRect(bounds: Box, track: Box, fraction: Double) -> Box {
        let travel = max(track.width - thumbWidth, 0)
        let x = track.x + (travel * min(max(fraction, 0), 1)).rounded()
        return Box(x: x, y: (bounds.midY - thumbHeight / 2).rounded(), width: thumbWidth, height: thumbHeight)
    }

    /// The image at one end: as tall as it is, up to the bounds' height, its width in proportion, centered up and down.
    public static func valueImageRect(bounds: Box, imageWidth: Double, imageHeight: Double, atMaximumEnd: Bool) -> Box {
        guard imageWidth > 0, imageHeight > 0 else { return .zero }
        let height = min(imageHeight, bounds.height)
        let width = imageWidth * height / imageHeight
        return Box(x: atMaximumEnd ? bounds.maxX - width : bounds.x, y: bounds.midY - height / 2, width: width, height: height)
    }

    /// The fraction a thumb dragged so that its middle is at `x` stands for.
    public static func fraction(atThumbCenter x: Double, track: Box) -> Double {
        let travel = track.width - thumbWidth
        guard travel > 0 else { return 0 }
        return min(max((x - track.x - thumbWidth / 2) / travel, 0), 1)
    }
}
