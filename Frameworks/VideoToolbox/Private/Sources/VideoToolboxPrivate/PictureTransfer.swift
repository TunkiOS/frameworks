/// What a transfer does besides changing the format.
public struct TransferOptions {
    public var mode = ScalingMode.normal
    public var sourceAperture: CleanAperture?
    public var sourceAspect: PixelAspectRatio?
    public var destinationAperture: CleanAperture?
    public var destinationAspect: PixelAspectRatio?
    /// The matrix to make YUV with, as an H.273 code; nil keeps the source's.
    public var matrix: UInt8?
    /// The primaries and transfer function to convert to; nil leaves them as they are.
    public var color: PictureColor?

    public init() {}
}

/// Copies pictures between formats, sizes, matrices and color spaces.
public final class PictureTransfer {
    private let converter = PictureConverter()
    private var conversion: (from: PictureColor, to: PictureColor, table: ColorConversion?)?

    public init() {}

    /// Writes `source` to `destination`, which must not share its memory.
    public func transfer(_ source: Picture, into destination: Picture, options: TransferOptions = .init()) throws(Status) {
        guard source.width > 0, source.height > 0, destination.width > 0, destination.height > 0 else { throw .parameter }
        let layout = TransferLayout(source: source, destination: destination, options: options)
        let conversion = try colorConversion(from: source.color, to: options.color)

        var input = source.region(layout.source), output = destination.region(layout.target)
        // YUV that doesn't name its matrix is BT.709's.
        let given: UInt8 = source.color.matrix == 2 ? 1 : source.color.matrix
        let wanted = options.matrix ?? (source.format.isYUV ? given : 1)
        input.color.matrix = source.format.isYUV ? given : wanted
        output.color.matrix = wanted

        if output.width != destination.width || output.height != destination.height { destination.fillWithBlack() }
        let changesMatrix = input.format.isYUV && output.format.isYUV && given != wanted
        guard conversion != nil || changesMatrix else {
            try convert(input, into: output)
            return
        }
        if output.format == .bgra8 {
            try convert(input, into: output)
            conversion?.apply(to: output)
        } else {
            let between = ScratchPicture(width: output.width, height: output.height, format: .bgra8,
                                        color: PictureColor(matrix: given, isFullRange: true))
            try between.withPicture { (made) throws(Status) in
                try convert(input, into: made)
                conversion?.apply(to: made)
                var made = made
                made.color.matrix = wanted
                try convert(made, into: output)
            }
        }
    }

    private func convert(_ source: Picture, into destination: Picture) throws(Status) {
        if source.format == destination.format, source.width == destination.width, source.height == destination.height,
           !source.format.isYUV || source.color.isFullRange == destination.color.isFullRange {
            source.copy(into: destination)
        } else {
            try converter.convert(source, into: destination)
        }
    }

    private func colorConversion(from source: PictureColor, to destination: PictureColor?) throws(Status) -> ColorConversion? {
        guard let destination else { return nil }
        if let conversion, conversion.from == source, conversion.to == destination { return conversion.table }
        let table = try ColorConversion(from: source, to: destination)
        conversion = (source, destination, table)
        return table
    }
}

/// A picture with memory of its own.
final class ScratchPicture {
    private let picture: Picture

    init(width: Int, height: Int, format: PictureFormat, color: PictureColor) {
        picture = Picture(width: width, height: height, format: format, color: color, planes: format.bytesPerElement.indices.map { plane in
            let size = format.planeSize(plane, width: width, height: height)
            let row = (size.width * format.bytesPerElement[plane] + 63) / 64 * 64
            return .init(base: .allocate(byteCount: row * size.height, alignment: 64), bytesPerRow: row)
        })
    }

    /// Runs a body with the picture, whose memory lasts as long as the body.
    func withPicture<Result, Failure: Error>(_ body: (Picture) throws(Failure) -> Result) throws(Failure) -> Result {
        defer { withExtendedLifetime(self) {} }
        return try body(picture)
    }

    deinit {
        for plane in picture.planes { plane.base.deallocate() }
    }
}

extension Picture {
    /// A part of the picture that begins on a chroma sample, in the same memory.
    func region(_ region: PictureRegion) -> Picture {
        var part = self
        part.width = region.width
        part.height = region.height
        for index in planes.indices {
            let step = index == 0 ? 1 : 2
            part.planes[index].base += region.y / step * planes[index].bytesPerRow + region.x / step * format.bytesPerElement[index]
        }
        return part
    }

    /// Copies the rows into a picture of the same format and size.
    func copy(into destination: Picture) {
        for index in planes.indices {
            let size = format.planeSize(index, width: width, height: height)
            for y in 0..<size.height {
                (destination.planes[index].base + y * destination.planes[index].bytesPerRow)
                    .copyMemory(from: planes[index].base + y * planes[index].bytesPerRow, byteCount: size.width * format.bytesPerElement[index])
            }
        }
    }

    /// Makes every pixel opaque black.
    func fillWithBlack() {
        for index in planes.indices {
            let size = format.planeSize(index, width: width, height: height)
            let count = size.width * format.bytesPerElement[index]
            for y in 0..<size.height {
                let row = planes[index].base + y * planes[index].bytesPerRow
                switch format {
                case .bgra8:
                    for x in 0..<size.width { row.storeBytes(of: UInt32(0xFF00_0000).littleEndian, toByteOffset: x * 4, as: UInt32.self) }
                case .gray8:
                    row.initializeMemory(as: UInt8.self, repeating: 0, count: count)
                case .planar420, .biplanar420:
                    row.initializeMemory(as: UInt8.self, repeating: index > 0 ? 128 : color.isFullRange ? 0 : 16, count: count)
                case .biplanar420TenBit:
                    let sample: UInt16 = index > 0 ? 512 << 6 : color.isFullRange ? 0 : 64 << 6
                    for x in 0..<(count / 2) { row.storeBytes(of: sample.littleEndian, toByteOffset: x * 2, as: UInt16.self) }
                }
            }
        }
    }
}
