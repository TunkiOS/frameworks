import Foundation
import Synchronization
#if canImport(VideoCodec) && (os(macOS) || os(Linux))
internal import MediaCore
internal import PixelBuffers
internal import VideoCodec
#endif

/// A picture as an encoder gave it.
public struct EncodedPicture: Sendable {
    /// The number it was encoded with.
    public var number: Int64
    /// Its bytes, as media files keep them.
    public var bytes: [UInt8]
    /// Whether decoding can start with it.
    public var isSync: Bool
    /// Whether no other picture is predicted from it.
    public var isDisposable: Bool
    /// The type of an HEVC picture's NAL units.
    public var nalUnitType: UInt8?
}

/// Encodes pictures of one size, given in the order they're shown.
public final class PictureEncoder {
    /// Which of several passes over the same pictures it is.
    public struct Pass: Equatable, Sendable {
        public var isFirst: Bool
        public var isFinal: Bool
        /// The file with what the pass before learnt, that this one writes in turn.
        public var statisticsPath: String

        public init(isFirst: Bool, isFinal: Bool, statisticsPath: String) {
            self.isFirst = isFirst
            self.isFinal = isFinal
            self.statisticsPath = statisticsPath
        }
    }

    public struct Settings: Equatable, Sendable {
        public var codec: EncoderCodec
        public var width: Int
        public var height: Int
        public var isTenBit = false
        /// The color to write in the stream, and the range to encode in.
        public var color = PictureColor()
        public var framesPerSecond = 30
        /// Bits a second to aim for; nil for an even quality.
        public var bitRate: Int?
        /// The most pictures from one keyframe to the next; nil for the encoder's choice.
        public var keyframeInterval: Int?
        public var allowsReordering = true
        /// The encoder's name for the profile.
        public var profile: String?
        public var pass: Pass?

        public init(codec: EncoderCodec, width: Int, height: Int) {
            self.codec = codec
            self.width = width
            self.height = height
        }
    }

    public let settings: Settings

    /// The record that describes the samples, for a codec that has one.
    public let configuration: [UInt8]?

    private let engine: EncoderEngine

    public init(settings: Settings) throws(Status) {
        guard settings.codec.takes(width: settings.width, height: settings.height) else { throw .couldNotCreateInstance }
        var settings = settings
        // JPEG has no video range.
        if settings.codec == .jpeg { settings.color.isFullRange = true }
        self.settings = settings
        engine = try EncoderEngine(settings: settings)
        configuration = engine.configuration
    }

    /// Encodes a picture of any size and format. The numbers go up by one or more; `keyframe` lets
    /// decoding start with it. Gives those that became ready, in the order to decode them.
    public func encode(_ picture: Picture, number: Int64, keyframe: Bool = false) throws(Status) -> [EncodedPicture] {
        try engine.encode(picture, number: number, keyframe: keyframe)
    }

    /// Gives the pictures it still holds. It takes no more.
    public func finish() throws(Status) -> [EncodedPicture] {
        try engine.finish()
    }

    private static let known = Mutex<[EncoderCodec: Bool]>([:])
    private static let probingKey = "VideoToolbox.isLookingForAnEncoder"

    /// Whether there is an encoder for a codec: codec libraries are built with different ones.
    public static func isAvailable(_ codec: EncoderCodec) -> Bool {
        if let isKnown = known.withLock({ $0[codec] }) { return isKnown }
        // A codec library without its own encoder may ask this framework for one, which has only
        // that library's.
        let thread = Thread.current.threadDictionary
        guard thread[probingKey] == nil else { return false }
        thread[probingKey] = true
        defer { thread[probingKey] = nil }
        let isAvailable = (try? PictureEncoder(settings: Settings(codec: codec, width: 64, height: 64))) != nil
        known.withLock { $0[codec] = isAvailable }
        return isAvailable
    }
}

#if canImport(VideoCodec) && (os(macOS) || os(Linux))
/// The codec library's encoder, and what converts pictures for it.
private final class EncoderEngine {
    private let settings: PictureEncoder.Settings
    private let encoder: VideoEncoder
    private let converter: PixelConverter
    /// The picture being encoded, as the encoder takes it.
    private let input: PixelBuffer
    private let syntax: NALSyntax?
    /// Whether samples come as media files keep them already.
    private let isLengthPrefixed: Bool
    let configuration: [UInt8]?

    init(settings: PictureEncoder.Settings) throws(Status) {
        self.settings = settings
        let codec: CodecType
        var profile = settings.profile
        var format = PixelFormat.i420
        switch settings.codec {
        case .h264: (codec, syntax) = (.h264, .h264)
        case .hevc:
            (codec, syntax) = (.hevc, .hevc)
            if settings.isTenBit {
                guard let tenBit = PixelFormat(ffmpegName: "yuv420p10le") else { throw .couldNotCreateInstance }
                format = tenBit
            }
        case .jpeg: (codec, syntax) = (.jpeg, nil)
        case .proRes422Proxy, .proRes422LT, .proRes422, .proRes422HQ:
            (codec, syntax) = (.proRes422, nil)
            guard let tenBit = PixelFormat(ffmpegName: "yuv422p10le") else { throw .couldNotCreateInstance }
            format = tenBit
            profile = switch settings.codec {
            case .proRes422Proxy: "0"
            case .proRes422LT: "1"
            case .proRes422HQ: "3"
            default: "2"
            }
        }
        do {
            encoder = try VideoEncoder(settings: VideoEncoder.Settings(
                codec: codec, width: settings.width, height: settings.height, pixelFormat: format,
                timescale: Int32(clamping: max(settings.framesPerSecond, 1)), color: settings.color.colorInfo,
                bitRate: settings.bitRate, keyframeInterval: settings.keyframeInterval, allowsReordering: settings.allowsReordering,
                profile: profile, pass: settings.pass.map {
                    VideoEncoder.Pass(isFirst: $0.isFirst, isFinal: $0.isFinal, statisticsPath: $0.statisticsPath)
                }
            ))
            converter = try PixelConverter(to: format)
        } catch {
            throw .couldNotCreateInstance
        }
        input = PixelBuffer(width: settings.width, height: settings.height, format: format, color: settings.color.colorInfo)
        let record = encoder.format.configuration
        isLengthPrefixed = syntax != nil && record.first == 1
        if let syntax {
            guard let made = isLengthPrefixed ? record : syntax.configurationRecord(byteStream: record) else { throw .couldNotCreateInstance }
            configuration = made
        } else {
            configuration = nil
        }
    }

    func encode(_ picture: Picture, number: Int64, keyframe: Bool) throws(Status) -> [EncodedPicture] {
        var source = picture
        // RGB becomes the luma and chroma the stream says it has.
        if !source.format.isYUV, settings.color.matrix != 2 { source.color.matrix = settings.color.matrix }
        do { try converter.convert(source.pixelBuffer, into: input) } catch { throw .pixelTransferNotSupported }
        do {
            return try encoder.encode(
                input, presentationTime: MediaTime(value: number, timescale: encoder.settings.timescale), keyframe: keyframe
            ).map(encoded)
        } catch {
            throw .videoEncoderMalfunction
        }
    }

    func finish() throws(Status) -> [EncodedPicture] {
        do { return try encoder.finish().map(encoded) } catch { throw .videoEncoderMalfunction }
    }

    private func encoded(_ sample: SampleBuffer) -> EncodedPicture {
        let bytes = sample.data?.withUnsafeBytes { Array($0) } ?? []
        let number = sample.timing.presentationTime.converted(to: encoder.settings.timescale).value
        guard let syntax, !isLengthPrefixed else {
            return EncodedPicture(number: number, bytes: bytes, isSync: sample.isSync || syntax == nil, isDisposable: false)
        }
        let slice = syntax.slice(ofByteStream: bytes)
        return EncodedPicture(
            number: number, bytes: syntax.lengthPrefixed(byteStream: bytes), isSync: sample.isSync,
            isDisposable: slice?.isDisposable ?? false, nalUnitType: syntax == .hevc ? slice?.type : nil
        )
    }
}
#else
/// There are no encoders here.
private final class EncoderEngine {
    let configuration: [UInt8]? = nil

    init(settings: PictureEncoder.Settings) throws(Status) { throw .couldNotFindVideoEncoder }

    func encode(_ picture: Picture, number: Int64, keyframe: Bool) throws(Status) -> [EncodedPicture] { throw .invalidSession }

    func finish() throws(Status) -> [EncodedPicture] { throw .invalidSession }
}
#endif
