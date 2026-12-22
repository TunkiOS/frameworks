import Foundation
import MediaCore
import MediaFiles
import PixelBuffers
import VideoCodec

/// A still picture to add to a movie: rows of blue, green, red and unused bytes, from the top.
public struct MovieImage: Sendable {
    public var width: Int
    public var height: Int
    public var bytesPerRow: Int
    public var bytes: Data

    public init(width: Int, height: Int, bytesPerRow: Int, bytes: Data) {
        self.width = width
        self.height = height
        self.bytesPerRow = bytesPerRow
        self.bytes = bytes
    }
}

extension Movie {
    /// Shows a still picture at the movie's end for `duration`.
    ///
    /// It is encoded with the codec of these four characters, or as JPEG when the engine has
    /// no encoder for it, at a quality from 0 to 1024 as QuickTime counts them. It goes after
    /// what is in a track alike, or in a new one that counts `scale` units a second.
    public func add(_ image: MovieImage, for duration: MovieTime, codec: String? = nil, quality: Int? = nil, scale: Int64? = nil) throws {
        let size = MovieSize(width: Double(image.width), height: Double(image.height))
        let scale = scale ?? tracks.last { $0.isVideo && $0.size == size }?.mediaScale
        if let still = try Self.still(image, for: duration, codec: codec, quality: quality, scale: scale) { append(still.whole, of: still) }
    }

    /// A movie of a still picture; nil when it would last no time.
    fileprivate static func still(_ image: MovieImage, for duration: MovieTime, codec: String?, quality: Int?, scale: Int64?) throws -> Movie? {
        guard image.width > 0, image.height > 0, image.width <= 16384, image.height <= 16384, image.bytesPerRow >= image.width * 4,
              image.bytes.count >= image.bytesPerRow * (image.height - 1) + image.width * 4 else { throw MovieError.noPicture }
        let size = MovieSize(width: Double(image.width), height: Double(image.height))
        let scale = scale.flatMap { (1...Int64(Int32.max)).contains($0) ? $0 : nil } ?? 600
        let length = duration.scaled(to: scale)
        guard length > .zero else { return nil }
        let picture = PixelBuffer(width: image.width, height: image.height, format: .bgra8, color: .sRGB)
        picture.withMutablePlane(0) { target in
            image.bytes.withUnsafeBytes { source in
                for row in 0..<image.height {
                    target.baseAddress!.advanced(by: row * picture.planes[0].bytesPerRow)
                        .copyMemory(from: source.baseAddress!.advanced(by: row * image.bytesPerRow), byteCount: image.width * 4)
                }
            }
        }
        let codecs = [codec.flatMap(encodings) ?? .jpeg, .jpeg]
        var encoded: SampleBuffer?
        for codec in codecs where encoded == nil { encoded = try? encode(picture, codec: codec, quality: quality ?? 0x200) }
        guard var sample = encoded, let format = sample.format else { throw MovieError.unwritable }
        sample.timing = SampleTiming(presentationTime: .zero, decodeTime: .zero, duration: length.mediaTime)
        let writer = try MediaWriter(inMemory: "mov")
        let track = try writer.addTrack(format, timescale: Int32(scale))
        try writer.write(sample, to: track)
        try writer.finish()
        guard let data = writer.data else { throw MovieError.unwritable }
        let still = try Movie(opening: .data(data.withUnsafeBytes { Data($0) }, name: ""))
        for track in still.tracks { (track.size, track.matrix, track.apertures, track.usage, track.mediaScale) = (size, .identity, [:], .all, scale) }
        // The file counts in thousandths of a second, which may make it a little shorter.
        still.timeScale = scale
        if let key = still.tracks.first?.key, let entry = still.timeline[track: key], case .media(let source, let id)? = entry.segments.first?.content {
            var exact = MediaTimeline.Track(mediaType: .video)
            exact.append(source, track: id, range: MediaTimeRange(start: .zero, duration: length.mediaTime))
            still.timeline[track: key] = exact
        }
        return still
    }

    private static func encodings(_ codec: String) -> CodecType? {
        [
            "jpeg": .jpeg, "mjpa": .jpeg, "avc1": .h264, "h264": .h264, "mp4v": .mpeg4Video, "hvc1": .hevc, "png ": .png, "tiff": .tiff, "rle ": .animation,
            "apco": .proRes422Proxy, "apcs": .proRes422LT, "apcn": .proRes422, "apch": .proRes422HQ, "ap4h": .proRes4444,
        ][codec]
    }

    private static func encode(_ picture: PixelBuffer, codec: CodecType, quality: Int) throws -> SampleBuffer {
        // The codecs that keep every pixel as it is. A picture has no transparent parts.
        if [.png, .tiff, .animation].contains(codec) { return try encode(picture, codec: codec, as: "rgb24", color: .sRGB) }
        if codec.rawValue.description.hasPrefix("ap") {
            return try encode(picture, codec: codec, as: codec == .proRes4444 ? "yuv444p10le" : "yuv422p10le", color: .encodedRGB)
        }
        // The colors of one pixel in four are kept, for which these need even sizes. The
        // track keeps the picture's own size.
        let isJPEG = codec == .jpeg
        let width = isJPEG ? picture.width : max((picture.width + 1) / 2 * 2, 16), height = isJPEG ? picture.height : max((picture.height + 1) / 2 * 2, 16)
        let color = isJPEG
            ? ColorInfo(primaries: .bt709, transferFunction: .sRGB, matrix: .smpte170M, range: .full, chromaLocation: .center) : .encodedRGB
        let converted = PixelBuffer(width: width, height: height, format: .i420, color: color)
        try PixelConverter(to: .i420, width: width, height: height).convert(picture, into: converted)
        // One picture a second, so bits a second are bits for the picture.
        let bitsPerPixel = [0.5, 1, 2, 4, 8][min(max((quality + 1) / 256, 0), 4)]
        let encoder = try VideoEncoder(settings: .init(
            codec: codec, width: width, height: height, timescale: 1, color: color, bitRate: max(Int(Double(width * height) * bitsPerPixel), 20_000)
        ))
        let samples = try encoder.encode(converted, presentationTime: .zero, keyframe: true) + encoder.finish()
        guard let sample = samples.first else { throw MovieError.unwritable }
        return sample
    }
}

extension Movie {
    /// A picture in the pixels a codec takes, for one whose quality isn't chosen.
    private static func encode(_ picture: PixelBuffer, codec: CodecType, as pixels: String, color: ColorInfo) throws -> SampleBuffer {
        guard let format = PixelFormat(ffmpegName: pixels) else { throw MovieError.unwritable }
        // ProRes keeps colors for each two pixels of a row.
        let width = color == .sRGB ? picture.width : (picture.width + 1) / 2 * 2
        let converted = PixelBuffer(width: width, height: picture.height, format: format, color: color)
        try PixelConverter(to: format, width: width, height: picture.height).convert(picture, into: converted)
        let encoder = try VideoEncoder(settings: .init(codec: codec, width: width, height: picture.height, pixelFormat: format, timescale: 1, color: color))
        guard let sample = try (encoder.encode(converted, presentationTime: .zero, keyframe: true) + encoder.finish()).first else { throw MovieError.unwritable }
        return sample
    }
}

extension ColorInfo {
    /// What RGB pictures have once the engine has made YUV of them, with BT.601's matrix.
    static let encodedRGB = ColorInfo(primaries: .bt709, transferFunction: .bt709, matrix: .smpte170M, range: .video, chromaLocation: .left)
}

extension MovieTrack {
    /// Shows a still picture at the track's end for `duration`, as the movie's `add` does.
    public func add(_ image: MovieImage, for duration: MovieTime, codec: String? = nil, quality: Int? = nil) throws {
        guard isVideo, movie != nil else { return }
        guard let still = try Movie.still(image, for: duration, codec: codec, quality: quality, scale: mediaScale), let picture = still.tracks.first else { return }
        insert(still.whole, of: picture, at: range.end)
    }
}
