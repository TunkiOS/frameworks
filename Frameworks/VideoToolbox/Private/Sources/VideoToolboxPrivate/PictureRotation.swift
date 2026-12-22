/// A turn by quarters, and then mirroring as the turned picture is seen.
public struct PictureRotation: Equatable, Sendable {
    /// The turns, by the names the properties use.
    public enum Turn: String, CaseIterable, Sendable {
        case none = "Rotation0"
        case clockwise = "RotationCW90"
        case half = "Rotation180"
        case counterclockwise = "RotationCCW90"
    }

    public var turn = Turn.none
    public var flipsHorizontally = false
    public var flipsVertically = false

    public init() {}

    /// Whether the picture's width becomes its height.
    public var swapsSides: Bool { turn == .clockwise || turn == .counterclockwise }

    /// Moves every sample to its place in a picture of the same format, and of the turned size.
    func apply(_ source: Picture, into destination: Picture) {
        for index in source.planes.indices {
            let size = source.format.planeSize(index, width: source.width, height: source.height)
            let bytes = source.format.bytesPerElement[index], stride = source.planes[index].bytesPerRow
            let width = swapsSides ? size.height : size.width, height = swapsSides ? size.width : size.height
            // The byte offsets in the source of the destination's first sample, and from each
            // sample to the one at its right and to the one below.
            let lastColumn = (size.width - 1) * bytes, lastRow = (size.height - 1) * stride
            var (first, right, below) = switch turn {
            case .none: (0, bytes, stride)
            case .clockwise: (lastRow, -stride, bytes)
            case .half: (lastRow + lastColumn, -bytes, -stride)
            case .counterclockwise: (lastColumn, stride, -bytes)
            }
            if flipsHorizontally {
                first += right * (width - 1)
                right.negate()
            }
            if flipsVertically {
                first += below * (height - 1)
                below.negate()
            }
            for y in 0..<height {
                let from = UnsafeRawPointer(source.planes[index].base + first + y * below)
                let to = destination.planes[index].base + y * destination.planes[index].bytesPerRow
                switch bytes {
                case _ where right == bytes: to.copyMemory(from: from, byteCount: width * bytes)
                case 1: gather(UInt8.self, from, every: right, into: to, count: width)
                case 2: gather(UInt16.self, from, every: right, into: to, count: width)
                default: gather(UInt32.self, from, every: right, into: to, count: width)
                }
            }
        }
    }

    private func gather<Sample: BitwiseCopyable>(
        _: Sample.Type, _ from: UnsafeRawPointer, every step: Int, into to: UnsafeMutableRawPointer, count: Int
    ) {
        for x in 0..<count {
            to.storeBytes(of: from.loadUnaligned(fromByteOffset: x * step, as: Sample.self), toByteOffset: x * MemoryLayout<Sample>.size, as: Sample.self)
        }
    }
}

extension PictureTransfer {
    /// Turns `source` into `destination`, converting and scaling the turned picture where the two differ.
    public func rotate(_ source: Picture, by rotation: PictureRotation, into destination: Picture) throws(Status) {
        let width = rotation.swapsSides ? source.height : source.width, height = rotation.swapsSides ? source.width : source.height
        if source.format == destination.format, (width, height) == (destination.width, destination.height),
           !source.format.isYUV || source.color.isFullRange == destination.color.isFullRange {
            rotation.apply(source, into: destination)
        } else {
            let turned = ScratchPicture(width: width, height: height, format: source.format, color: source.color)
            try turned.withPicture { (picture) throws(Status) in
                rotation.apply(source, into: picture)
                try transfer(picture, into: destination)
            }
        }
    }
}
