/// The size in pixels of what a view draws into, as the view is resized.
public final class DrawableSize {
    public var resizesWithView = true
    /// The pixels a point has, for each direction, when the program chose a size of its own.
    private var chosenScale: (width: Double, height: Double)?

    public init() {}

    /// Keeps the proportion between a size the program chose and the view's size at that time.
    public func choose(width: Double, height: Double, viewWidth: Double, viewHeight: Double) {
        guard viewWidth > 0, viewHeight > 0 else { chosenScale = nil; return }
        chosenScale = (width / viewWidth, height / viewHeight)
    }

    /// The size for a view, in whole pixels, or nil when it stays as it is.
    public func size(viewWidth: Double, viewHeight: Double, backingScale: Double) -> (width: Double, height: Double)? {
        guard resizesWithView else { return nil }
        let scale = chosenScale ?? (backingScale, backingScale)
        let width = (viewWidth * scale.width).rounded(), height = (viewHeight * scale.height).rounded()
        return width >= 1 && height >= 1 ? (width, height) : nil
    }
}
