/// The kinds of video there can be an encoder for.
public enum EncoderCodec: Hashable, Sendable, CaseIterable {
    case h264
    case hevc
    case jpeg
    case proRes422Proxy
    case proRes422LT
    case proRes422
    case proRes422HQ

    /// The four characters media files name the codec by.
    public var fourCharacterCode: UInt32 {
        let name: StaticString = switch self {
        case .h264: "avc1"
        case .hevc: "hvc1"
        case .jpeg: "jpeg"
        case .proRes422Proxy: "apco"
        case .proRes422LT: "apcs"
        case .proRes422: "apcn"
        case .proRes422HQ: "apch"
        }
        return name.withUTF8Buffer { $0.reduce(0) { $0 << 8 | UInt32($1) } }
    }

    public init?(fourCharacterCode: UInt32) {
        guard let match = Self.allCases.first(where: { $0.fourCharacterCode == fourCharacterCode }) else { return nil }
        self = match
    }

    /// The name a sample's format description gives the codec.
    public var formatName: String {
        switch self {
        case .h264: "H.264"
        case .hevc: "HEVC"
        case .jpeg: "Photo - JPEG"
        case .proRes422Proxy: "Apple ProRes 422 Proxy"
        case .proRes422LT: "Apple ProRes 422 LT"
        case .proRes422: "Apple ProRes 422"
        case .proRes422HQ: "Apple ProRes 422 HQ"
        }
    }

    /// The name the list of encoders gives the codec.
    public var codecName: String { self == .jpeg ? "JPEG" : formatName }

    /// What encodes it here.
    public var encoderIdentifier: String {
        switch self {
        case .h264: "org.videolan.x264"
        case .hevc: "org.videolan.x265"
        case .jpeg: "org.ffmpeg.mjpeg"
        case .proRes422Proxy: "org.ffmpeg.prores.proxy"
        case .proRes422LT: "org.ffmpeg.prores.lt"
        case .proRes422: "org.ffmpeg.prores.standard"
        case .proRes422HQ: "org.ffmpeg.prores.hq"
        }
    }

    public var encoderName: String {
        switch self {
        case .h264: "x264 H.264"
        case .hevc: "x265 HEVC"
        default: "FFmpeg \(codecName)"
        }
    }

    /// Whether a picture may be predicted from others.
    public var isTemporal: Bool { self == .h264 || self == .hevc }

    /// Whether what one pass learns can guide another.
    public var supportsMultiplePasses: Bool { self == .h264 }

    /// The atom a format description keeps the parameter sets in.
    public var configurationAtom: String? {
        switch self {
        case .h264: "avcC"
        case .hevc: "hvcC"
        default: nil
        }
    }

    /// Whether the encoder takes pictures of a size.
    public func takes(width: Int, height: Int) -> Bool {
        switch self {
        case .h264, .hevc: width % 2 == 0 && height % 2 == 0 && (16...16384).contains(width) && (16...16384).contains(height)
        case .jpeg: width <= 65500 && height <= 65500
        default: width % 2 == 0 && width <= 65534 && height <= 65535
        }
    }
}
