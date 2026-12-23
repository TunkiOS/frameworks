#if canImport(VideoCodec) && (os(macOS) || os(Linux))
internal import MediaCore
internal import PixelBuffers
internal import VideoCodec
#endif

/// Memory for a picture in one of CoreVideo's pixel formats, valid as long as its owner keeps it.
public struct PictureMemory {
    /// CoreVideo's code for the format.
    public var pixelFormatType: UInt32
    public var width: Int
    public var height: Int
    public var isFullRange: Bool
    public var planes: [Picture.Plane]

    public init(pixelFormatType: UInt32, width: Int, height: Int, isFullRange: Bool, planes: [Picture.Plane]) {
        self.pixelFormatType = pixelFormatType
        self.width = width
        self.height = height
        self.isFullRange = isFullRange
        self.planes = planes
    }
}

extension PictureColor {
    /// The color of decoded video of a size: this one, or where nothing says, what such video usually has.
    // QUIRK: a stream without primaries and a transfer function, whatever its matrix, decodes to BT.709,
    // or up to 704 by 576 to BT.601 with SMPTE C primaries, or EBU's in 576 lines. Observed as the
    // attachments of H.264 and HEVC pictures of 27 sizes on macOS 27.0.1;
    // undescribedVideoHasItsSizesColor pins it.
    func describingVideo(width: Int, height: Int) -> PictureColor {
        guard (primaries, transferFunction) == (2, 2) else { return self }
        let isStandardDefinition = width <= 704 && height <= 576
        return PictureColor(
            primaries: isStandardDefinition ? (height == 576 ? 5 : 6) : 1, transferFunction: 1, matrix: isStandardDefinition ? 6 : 1,
            isFullRange: isFullRange
        )
    }
}

/// A picture a decoder made.
public final class DecodedPicture {
    public let width: Int
    public let height: Int
    public let color: PictureColor
    /// The bits of each component.
    public let bitDepth: Int
    /// The codec library's pixels, which stay out of the declaration.
    private let pixels: AnyObject

    fileprivate init(width: Int, height: Int, color: PictureColor, bitDepth: Int, pixels: AnyObject) {
        self.width = width
        self.height = height
        self.color = color
        self.bitDepth = bitDepth
        self.pixels = pixels
    }

    #if canImport(VideoCodec) && (os(macOS) || os(Linux))
    fileprivate convenience init(_ pixels: PixelBuffer) {
        self.init(
            width: pixels.width, height: pixels.height,
            color: PictureColor(pixels.color).describingVideo(width: pixels.width, height: pixels.height),
            bitDepth: pixels.format.bitsPerComponent, pixels: pixels
        )
    }

    fileprivate var pixelBuffer: PixelBuffer? { pixels as? PixelBuffer }
    #endif
}

/// Decodes coded pictures, and pairs what comes out with what went in.
///
/// A stream that reorders its pictures is given back in presentation order, so a picture may
/// come only after later ones have gone in. A decoder is for one thread at a time.
public final class PictureDecoder<Token> {
    /// What became of a coded picture.
    public struct Output {
        public var token: Token
        /// Nil for data that made no picture.
        public var picture: DecodedPicture?
    }

    private struct Waiting {
        var number: Int64
        var presentationTime: Double?
        var token: Token
    }

    public let format: CodedVideoFormat
    /// The threads to decode with, from the first picture on; 0 leaves the number open.
    public var threadCount = 0
    private var waiting: [Waiting] = []
    private var nextNumber: Int64 = 0

    #if canImport(VideoCodec) && (os(macOS) || os(Linux))
    private var decoder: AnyObject?
    private var converter: AnyObject?

    /// What went in since the last picture decoding can start at. A finished decoder has forgotten
    /// it, so it's put in again before a picture that depends on it.
    private var history: [CodedPicture<Void>] = []
    private var needsHistory = false
    /// More than this is a stream that rarely starts afresh, and isn't kept.
    private static var historyLimit: Int { 1000 }

    /// Whether a picture may come out later than its data goes in. The AV1 decoder works on several
    /// at once, which its reordering doesn't count.
    private func holdsPicturesBack(_ decoder: VideoDecoder) -> Bool {
        decoder.reorderDepth > 0 || videoFormat.codec == .av1
    }

    private var videoFormat: VideoFormat {
        VideoFormat(
            codec: CodecType(rawValue: FourCharacterCode(rawValue: format.codec)), width: format.width, height: format.height,
            configuration: format.configuration
        )
    }
    #endif

    #if canImport(VideoCodec) && (os(macOS) || os(Linux))
    /// Whether a code is that of a codec, and not one that says how the pixels of pictures as they are lie in memory. The engine reads
    /// those too, but only names the few that files have.
    private static func isCompressed(_ codec: CodecType) -> Bool {
        codec.name != nil && ![.rawVideo, .uyvy422, .yuyv422, .componentVideo, .v210, .r210].contains(codec)
    }
    #endif

    /// Throws `couldNotFindVideoDecoder` for a codec there's no decoder of.
    // QUIRK: pictures that aren't compressed have no decoder. Observed on macOS 27.0 with twenty pixel formats' codes;
    // uncompressedPicturesHaveNoDecoder and runDecompressionArgumentTests pin it.
    public init(_ format: CodedVideoFormat) throws(Status) {
        self.format = format
        #if canImport(VideoCodec) && (os(macOS) || os(Linux))
        guard Self.isCompressed(videoFormat.codec) else { throw .couldNotFindVideoDecoder }
        do { _ = try VideoDecoder(format: videoFormat) } catch { throw .couldNotFindVideoDecoder }
        #else
        throw .couldNotFindVideoDecoder
        #endif
    }

    /// Decodes a picture, and gives those that are ready.
    public func decode(_ coded: CodedPicture<Token>) -> [Output] {
        #if canImport(VideoCodec) && (os(macOS) || os(Linux))
        let number = nextNumber
        nextNumber += 1
        waiting.append(Waiting(number: number, presentationTime: coded.presentationTime, token: coded.token))
        do {
            let decoder = try openDecoder()
            if needsHistory, !coded.isSync {
                for earlier in history { _ = try? decoder.decode(sample(earlier, number: -1)) }
            }
            needsHistory = false
            let input = CodedPicture<Void>(data: coded.data, isSync: coded.isSync, presentationTime: nil, token: ())
            var outputs = pair(try decoder.decode(sample(input, number: number)))
            let holdsBack = holdsPicturesBack(decoder)
            remember(input, isNeeded: holdsBack)
            if !holdsBack { outputs += giveUp { _ in true } }
            return outputs
        } catch {
            return giveUp { $0.number == number }
        }
        #else
        return []
        #endif
    }

    /// Gives the pictures held back, and then what made none. Decoding can go on after it.
    public func finish() -> [Output] {
        #if canImport(VideoCodec) && (os(macOS) || os(Linux))
        guard !waiting.isEmpty, let decoder = decoder as? VideoDecoder else { return [] }
        let outputs = pair((try? decoder.finish()) ?? [])
        needsHistory = true
        return outputs + giveUp { _ in true }
        #else
        return []
        #endif
    }

    /// Writes a decoded picture over the whole of `destination`, at its format and size.
    public func write(_ picture: DecodedPicture, into destination: PictureMemory) throws(Status) {
        #if canImport(VideoCodec) && (os(macOS) || os(Linux))
        guard let pixels = picture.pixelBuffer, let format = pixelFormat(ofType: destination.pixelFormatType),
              format.planes.count == destination.planes.count else { throw .pixelTransferNotSupported }
        // The same planes, with the color the picture is said to have.
        let source = PixelBuffer(
            width: pixels.width, height: pixels.height, format: pixels.format, color: picture.color.colorInfo,
            planesNoCopy: pixels.planes.indices.map { index in
                (base: pixels.withMutablePlane(index) { $0.baseAddress! }, bytesPerRow: pixels.planes[index].bytesPerRow)
            }, release: { withExtendedLifetime(pixels) {} }
        )
        var color = source.color
        color.range = destination.isFullRange ? .full : .video
        let output = PixelBuffer(
            width: destination.width, height: destination.height, format: format, color: color,
            planesNoCopy: destination.planes.map { (base: $0.base, bytesPerRow: $0.bytesPerRow) }, release: {}
        )
        do {
            var converter = converter as? PixelConverter
            if converter?.format != format { converter = try PixelConverter(to: format) }
            self.converter = converter
            try converter?.convert(source, into: output)
        } catch {
            throw .pixelTransferNotSupported
        }
        #else
        throw .pixelTransferNotSupported
        #endif
    }

    /// Whether pictures can be written in a pixel format, by CoreVideo's code for it.
    public static func canWrite(pixelFormatType: UInt32) -> Bool {
        #if canImport(VideoCodec) && (os(macOS) || os(Linux))
        pixelFormat(ofType: pixelFormatType) != nil
        #else
        false
        #endif
    }

    /// Takes the pictures that wait and match out of the queue, as having made none.
    private func giveUp(where matches: (Waiting) -> Bool) -> [Output] {
        let lost = waiting.filter(matches)
        waiting.removeAll(where: matches)
        return lost.map { Output(token: $0.token, picture: nil) }
    }

    #if canImport(VideoCodec) && (os(macOS) || os(Linux))
    private func openDecoder() throws -> VideoDecoder {
        if let decoder = decoder as? VideoDecoder { return decoder }
        // Threads that share a picture give it with its own data; one picture each would hold them back.
        let made = try VideoDecoder(format: videoFormat, options: .init(threadCount: max(threadCount, 0), decodesPicturesInParallel: false))
        decoder = made
        return made
    }

    /// The library's sample, whose time is the picture's number, so any times pair up exactly.
    private func sample(_ coded: CodedPicture<Void>, number: Int64) -> SampleBuffer {
        SampleBuffer(
            data: BlockBuffer(bytes: coded.data), format: .video(videoFormat),
            timing: SampleTiming(presentationTime: MediaTime(value: number, timescale: 1)), flags: coded.isSync ? .sync : []
        )
    }

    private func remember(_ coded: CodedPicture<Void>, isNeeded: Bool) {
        if coded.isSync {
            history = [coded]
        } else if !isNeeded || history.count >= Self.historyLimit {
            history = []
        } else if !history.isEmpty {
            history.append(coded)
        }
    }

    private func pair(_ samples: [SampleBuffer]) -> [Output] {
        var outputs: [Output] = []
        for sample in samples {
            guard let index = waiting.firstIndex(where: { $0.number == sample.presentationTime.value }),
                  let pixels = sample.image as? PixelBuffer else { continue }
            let found = waiting.remove(at: index)
            // Pictures come in presentation order: what's shown before this one made none.
            if let time = found.presentationTime {
                outputs += giveUp { $0.number < found.number && $0.presentationTime.map { $0 < time } == true }
            }
            outputs.append(Output(token: found.token, picture: DecodedPicture(pixels)))
        }
        return outputs
    }
    #endif
}

#if canImport(VideoCodec) && (os(macOS) || os(Linux))
/// The library's pixel format for one of CoreVideo's; nil for one it doesn't write.
private func pixelFormat(ofType type: UInt32) -> PixelFormat? {
    let name: String
    switch FourCharacterCode(rawValue: type) {
    case "BGRA": return .bgra8
    case "RGBA": return .rgba8
    case "L008": return .gray8
    case "y420", "f420": return .i420
    case "420v", "420f": return .nv12
    case "x420", "xf20": return .p010
    case "422v", "422f": name = "nv16"
    case "444v", "444f": name = "nv24"
    case "x422", "xf22": name = "p210le"
    case "x444", "xf44": name = "p410le"
    case "2vuy": name = "uyvy422"
    case "yuvs": name = "yuyv422"
    // The oldest formats' codes are their bits a pixel.
    default:
        switch type {
        case 24: name = "rgb24"
        case 32: name = "argb"
        default: return nil
        }
    }
    return PixelFormat(ffmpegName: name)
}
#endif
