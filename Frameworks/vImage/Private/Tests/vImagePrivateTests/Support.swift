@testable import vImagePrivate

/// A picture in memory of its own, to hand to the functions as a plane.
final class Image<Sample> {
    let width: Int
    let height: Int
    let channels: Int
    let memory: UnsafeMutablePointer<Sample>

    /// A picture of the values given, row after row.
    init(width: Int, height: Int, channels: Int = 1, _ values: [Sample]) {
        precondition(values.count == width * height * channels)
        (self.width, self.height, self.channels) = (width, height, channels)
        memory = .allocate(capacity: max(values.count, 1))
        memory.initialize(from: values, count: values.count)
    }

    /// A picture of one value throughout.
    convenience init(width: Int, height: Int, channels: Int = 1, repeating value: Sample) {
        self.init(width: width, height: height, channels: channels, .init(repeating: value, count: width * height * channels))
    }

    deinit { memory.deallocate() }

    var plane: Plane {
        Plane(data: memory, height: height, width: width, rowBytes: width * channels * MemoryLayout<Sample>.stride)
    }

    var values: [Sample] { Array(UnsafeBufferPointer(start: memory, count: width * height * channels)) }
}

/// Whether two lists of floats are the same to within a tolerance.
func close(_ a: [Float], _ b: [Float], within tolerance: Float = 1e-4) -> Bool {
    a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) <= tolerance }
}
