/// The codec, size and parameter sets of a track of coded video.
public struct CodedVideoFormat: Equatable, Sendable {
    /// The codec's four-character code.
    public var codec: UInt32
    public var width: Int
    public var height: Int
    /// What the codec's decoder starts from, such as an `avcC` record; empty for none.
    public var configuration: [UInt8]

    /// The sample description atoms that hold a codec's configuration, in the order to look for them.
    public static let configurationAtoms = ["avcC", "hvcC", "av1C", "vpcC", "esds"]

    public init(codec: UInt32, width: Int, height: Int, configuration: [UInt8] = []) {
        self.codec = codec
        self.width = width
        self.height = height
        self.configuration = configuration
    }

    /// Takes the configuration from an atom's payload.
    public init(codec: UInt32, width: Int, height: Int, atom: String, payload: [UInt8]) {
        let configuration = atom == "esds" ? Self.decoderSpecificInfo(inElementaryStreamDescriptor: payload) : payload
        self.init(codec: codec, width: width, height: height, configuration: configuration)
    }

    /// Whether a decoder of this video can go on to video of another format: the same codec and
    /// size, with parameter sets kept in the same place, though they may differ.
    public func canContinue(with other: CodedVideoFormat) -> Bool {
        codec == other.codec && width == other.width && height == other.height
            && configuration.isEmpty == other.configuration.isEmpty
    }

    /// The bytes ISO/IEC 14496-1 calls DecoderSpecificInfo; empty where there are none.
    static func decoderSpecificInfo(inElementaryStreamDescriptor payload: [UInt8]) -> [UInt8] {
        // The atom's version and flags come first.
        var rest = payload.dropFirst(4)
        while let tag = rest.popFirst() {
            var length = 0
            for _ in 0..<4 {
                guard let byte = rest.popFirst() else { return [] }
                length = length << 7 | Int(byte & 0x7F)
                if byte & 0x80 == 0 { break }
            }
            switch tag {
            case 0x03:
                // An identifier and flags, which say which optional fields follow.
                guard rest.count >= 3 else { return [] }
                let flags = rest[rest.startIndex + 2]
                rest = rest.dropFirst(3)
                if flags & 0x80 != 0 { rest = rest.dropFirst(2) }
                if flags & 0x40 != 0 { rest = rest.dropFirst(Int(rest.first ?? 0) + 1) }
                if flags & 0x20 != 0 { rest = rest.dropFirst(2) }
            case 0x04: rest = rest.dropFirst(13)
            case 0x05: return rest.count >= length ? Array(rest.prefix(length)) : []
            default: rest = rest.dropFirst(length)
            }
        }
        return []
    }
}

/// One coded picture, with what its receiver needs back with it.
public struct CodedPicture<Token> {
    public var data: [UInt8]
    /// Whether decoding can start at it.
    public var isSync: Bool
    /// When it's shown, in seconds: nil for a time that isn't a number.
    public var presentationTime: Double?
    public var token: Token

    public init(data: [UInt8], isSync: Bool, presentationTime: Double?, token: Token) {
        self.data = data
        self.isSync = isSync
        self.presentationTime = presentationTime
        self.token = token
    }
}

/// Which pictures a session decodes; the others it reports as dropped.
public enum FrameSelection: String, CaseIterable, Sendable {
    case all = "AllFrames"
    case nonDroppable = "NonDroppableFrames"
    case intra = "IFrames"
    case key = "KeyFrames"

    /// Whether it takes a picture that decoding can start at, or that others are predicted from.
    public func includes(isSync: Bool, isDroppable: Bool) -> Bool {
        switch self {
        case .all: true
        case .nonDroppable: !isDroppable
        // What a sample says of itself doesn't tell the two apart.
        case .intra, .key: isSync
        }
    }
}
