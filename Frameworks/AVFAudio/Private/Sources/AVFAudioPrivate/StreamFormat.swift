/// The kinds of linear PCM that have names of their own.
public enum CommonFormat: UInt, Sendable, CaseIterable {
    case other, float32, float64, int16, int32

    var bytes: UInt32 {
        switch self {
        case .other: 0
        case .int16: 2
        case .float32, .int32: 4
        case .float64: 8
        }
    }
}

/// A four-character code as a number.
public func fourCharacters(_ text: String) -> UInt32 { text.utf8.reduce(0) { $0 << 8 | UInt32($1) } }

/// How the bytes of a stream of audio are laid out: the numbers of Core Audio's description of one.
public struct StreamFormat: Hashable, Sendable {
    public static let linearPCM = fourCharacters("lpcm")
    /// The bits of `flags` for linear PCM.
    public static let isFloat: UInt32 = 1, isBigEndian: UInt32 = 2, isSigned: UInt32 = 4, isPacked: UInt32 = 8, isPlanar: UInt32 = 32

    public var sampleRate: Double, formatID: UInt32, flags: UInt32
    public var bytesPerPacket: UInt32, framesPerPacket: UInt32, bytesPerFrame: UInt32, channels: UInt32, bits: UInt32

    public init(sampleRate: Double, formatID: UInt32, flags: UInt32, bytesPerPacket: UInt32, framesPerPacket: UInt32, bytesPerFrame: UInt32, channels: UInt32, bits: UInt32) {
        (self.sampleRate, self.formatID, self.flags) = (sampleRate, formatID, flags)
        (self.bytesPerPacket, self.framesPerPacket, self.bytesPerFrame) = (bytesPerPacket, framesPerPacket, bytesPerFrame)
        (self.channels, self.bits) = (channels, bits)
    }

    /// Linear PCM with whole bytes in each sample. Samples of eight bits have no sign unless they are said to.
    public init(pcm bits: UInt32, isFloat: Bool, isSigned: Bool? = nil, isBigEndian: Bool = false, isInterleaved: Bool, sampleRate: Double, channels: UInt32) {
        var flags = Self.isPacked
        if isFloat { flags |= Self.isFloat } else if isSigned ?? (bits > 8) { flags |= Self.isSigned }
        if isBigEndian { flags |= Self.isBigEndian }
        if !isInterleaved { flags |= Self.isPlanar }
        let frame = (bits + 7) / 8 * (isInterleaved ? channels : 1)
        self.init(sampleRate: sampleRate, formatID: Self.linearPCM, flags: flags, bytesPerPacket: frame, framesPerPacket: 1, bytesPerFrame: frame, channels: channels, bits: bits)
    }

    /// One of the named kinds; anything else is a description with nothing in it.
    public init(_ common: CommonFormat, sampleRate: Double, channels: UInt32, isInterleaved: Bool) {
        guard common != .other else {
            self.init(sampleRate: 0, formatID: 0, flags: 0, bytesPerPacket: 0, framesPerPacket: 0, bytesPerFrame: 0, channels: 0, bits: 0)
            return
        }
        self.init(pcm: common.bytes * 8, isFloat: common == .float32 || common == .float64, isInterleaved: isInterleaved, sampleRate: sampleRate, channels: channels)
    }

    public var isPCM: Bool { formatID == Self.linearPCM }
    public var isInterleaved: Bool { !isPCM || flags & Self.isPlanar == 0 }
    /// Which of the named kinds this is: only the machine's own byte order counts.
    public var common: CommonFormat {
        guard isPCM, flags & Self.isBigEndian == 0 else { return .other }
        switch (flags & Self.isFloat != 0, bits) {
        case (true, 32): return .float32
        case (true, 64): return .float64
        case (false, 16) where flags & Self.isSigned != 0: return .int16
        case (false, 32) where flags & Self.isSigned != 0: return .int32
        default: return .other
        }
    }
    /// The kind that audio is processed in: 32-bit numbers, each channel on its own.
    public var isStandard: Bool { common == .float32 && !isInterleaved }

    /// The bytes of one sample.
    public var sampleBytes: Int {
        guard channels > 0 else { return 0 }
        return Int(isInterleaved ? bytesPerFrame / channels : bytesPerFrame)
    }
    /// How far a channel's samples are from each other, in samples.
    public var stride: Int { isInterleaved ? Int(channels) : 1 }
    /// How many separate blocks of memory a buffer has.
    public var blocks: Int { isInterleaved ? 1 : Int(channels) }
}

/// What a program's dictionary of settings says of a format. What it leaves out has a default.
public struct FormatSettings: Sendable {
    public var formatID: UInt32?, sampleRate: Double?, channels: UInt32?
    public var bits: UInt32?, isBigEndian = false, isFloat = false, isPlanar = false

    public init() {}

    /// Without anything said it is 16-bit mono at 8000 samples in a second.
    public var format: StreamFormat {
        let rate = sampleRate ?? 8000, channels = channels ?? 1, id = formatID ?? StreamFormat.linearPCM
        guard id == StreamFormat.linearPCM else {
            return StreamFormat(sampleRate: rate, formatID: id, flags: 0, bytesPerPacket: 0, framesPerPacket: 0, bytesPerFrame: 0, channels: channels, bits: 0)
        }
        return StreamFormat(pcm: bits ?? 16, isFloat: isFloat, isBigEndian: isBigEndian, isInterleaved: !isPlanar, sampleRate: rate, channels: channels)
    }
}

/// How the channels of a stream are placed, as a tag says it.
public enum ChannelLayoutTag {
    public static let usesDescriptions: UInt32 = 0, usesBitmap: UInt32 = 1 << 16
    public static let mono: UInt32 = 100 << 16 | 1, stereo: UInt32 = 101 << 16 | 2

    /// The low half of a tag is how many channels it has. The two tags that point elsewhere have none.
    public static func channels(_ tag: UInt32) -> UInt32 { tag & 0xffff }
    public static func channels(tag: UInt32, bitmap: UInt32, descriptions: UInt32) -> UInt32 {
        switch tag {
        case usesDescriptions: descriptions
        case usesBitmap: UInt32(bitmap.nonzeroBitCount)
        default: channels(tag)
        }
    }
    /// Layouts are the same if they put the same channels in the same places: a bitmap of the two front ones is stereo.
    public static func canonical(tag: UInt32, bitmap: UInt32) -> UInt32 {
        guard tag == usesBitmap else { return tag }
        return switch bitmap {
        case 3: stereo
        case 4: mono
        default: tag
        }
    }
}
