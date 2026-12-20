/// Tracks a renderer's update region between the beginning and end of a frame.
public final class RendererFrameState<Scalar: BinaryFloatingPoint> {
    /// A rectangle in the render target's coordinates.
    public struct Region: Equatable {
        /// Minimum x coordinate.
        public var x: Scalar
        /// Minimum y coordinate.
        public var y: Scalar
        /// Width.
        public var width: Scalar
        /// Height.
        public var height: Scalar

        /// Creates a region from its coordinates and size.
        public init(x: Scalar, y: Scalar, width: Scalar, height: Scalar) {
            self.x = x; self.y = y; self.width = width; self.height = height
        }
    }

    /// The render target extent.
    public var bounds = Region(x: 0, y: 0, width: 0, height: 0)
    /// The union of regions marked for the active frame.
    public private(set) var update: Region?
    private var firstFrame = true

    /// Makes a renderer with no update region.
    public init() {}

    /// Starts a frame; a new destination initially needs its entire extent.
    public func begin() {
        update = firstFrame ? bounds : nil
        firstFrame = false
    }

    /// Includes an additional rectangle in the update region.
    public func add(_ region: Region) {
        guard let update else { self.update = region; return }
        let x = min(update.x, region.x), y = min(update.y, region.y)
        self.update = Region(x: x, y: y,
                             width: max(update.x + update.width, region.x + region.width) - x,
                             height: max(update.y + update.height, region.y + region.height) - y)
    }

    /// Ends the frame and clears its updates.
    public func end() { update = nil }

    /// Marks the next frame as requiring a full redraw.
    public func changedDestination() { firstFrame = true }
}
