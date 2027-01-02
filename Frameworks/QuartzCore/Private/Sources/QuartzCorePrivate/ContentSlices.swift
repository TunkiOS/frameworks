import Foundation

/// Where the parts of a layer's contents go along one axis: what stands before the middle and after it keeps its size, and the
/// middle fills what is left.
public struct ContentSlice: Equatable, Sendable {
    /// Where the part begins and how long it is, in the image's pixels.
    public var source: (start: Double, length: Double)
    /// Where it goes, and how long it is there.
    public var target: (start: Double, length: Double)

    public static func == (a: ContentSlice, b: ContentSlice) -> Bool { a.source == b.source && a.target == b.target }

    /// The parts of an image that show, in order.
    ///
    /// - Parameters:
    ///   - center: the middle, as a share of the image; what is past the image does not count.
    ///   - pixels: the image's length.
    ///   - scale: how many pixels a part that keeps its size has for each unit of the target.
    public static func slices(center: (start: Double, length: Double), pixels: Double, scale: Double,
                              over target: (start: Double, length: Double)) -> [ContentSlice] {
        guard pixels > 0, scale > 0, target.length > 0 else { return [] }
        let begin = min(max(center.start, 0), 1) * pixels
        let end = min(max((center.start + center.length) * pixels, begin), pixels)
        var (before, after) = (begin / scale, (pixels - end) / scale)
        // Without room for both they share what there is.
        let room = target.length / (before + after)
        if room < 1 { (before, after) = (before * room, after * room) }
        // A middle with no length shows the point it stands at.
        let thin = max(0.02 - (end - begin), 0) / 2
        let middle = (start: max(begin - thin, 0), end: min(end + thin, pixels))
        let all = [ContentSlice(source: (0, begin), target: (target.start, before)),
                   ContentSlice(source: (middle.start, middle.end - middle.start), target: (target.start + before, target.length - before - after)),
                   ContentSlice(source: (end, pixels - end), target: (target.start + target.length - after, after))]
        return all.filter { $0.source.length > 0 && $0.target.length > 1e-9 }
    }
}
