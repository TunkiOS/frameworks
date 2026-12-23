/// How the bytes of a stream of audio are laid out: the numbers of Core Audio's description of one.
public struct StreamFormat: Hashable, Sendable {
    public static let linearPCM = code("lpcm")
    /// The bits of `flags` for linear PCM. Bits 7 to 12 are how many bits of a sample come after the point.
    public static let isFloat: UInt32 = 1, isBigEndian: UInt32 = 2, isSigned: UInt32 = 4, isPacked: UInt32 = 8
    public static let isAlignedHigh: UInt32 = 16, isPlanar: UInt32 = 32

    public var sampleRate: Double, formatID: UInt32, flags: UInt32
    public var bytesPerPacket: UInt32, framesPerPacket: UInt32, bytesPerFrame: UInt32, channels: UInt32, bits: UInt32

    public init(_ sampleRate: Double, _ formatID: UInt32, flags: UInt32 = 0, bytesPerPacket: UInt32 = 0, framesPerPacket: UInt32 = 0, bytesPerFrame: UInt32 = 0, channels: UInt32, bits: UInt32 = 0) {
        (self.sampleRate, self.formatID, self.flags) = (sampleRate, formatID, flags)
        (self.bytesPerPacket, self.framesPerPacket, self.bytesPerFrame) = (bytesPerPacket, framesPerPacket, bytesPerFrame)
        (self.channels, self.bits) = (channels, bits)
    }

    /// Linear PCM with nothing between its samples. Those of eight bits have no sign unless they are said to.
    public init(pcm bits: UInt32, isFloat: Bool = false, isSigned: Bool? = nil, isBigEndian: Bool = false, isInterleaved: Bool = true, sampleRate: Double, channels: UInt32) {
        var flags = Self.isPacked
        if isFloat { flags |= Self.isFloat } else if isSigned ?? (bits > 8) { flags |= Self.isSigned }
        if isBigEndian { flags |= Self.isBigEndian }
        if !isInterleaved { flags |= Self.isPlanar }
        let frame = (bits + 7) / 8 * (isInterleaved ? channels : 1)
        self.init(sampleRate, Self.linearPCM, flags: flags, bytesPerPacket: frame, framesPerPacket: 1, bytesPerFrame: frame, channels: channels, bits: bits)
    }
    /// The kind that audio is processed in: 32-bit numbers, each channel on its own.
    public static func standard(_ sampleRate: Double, channels: UInt32) -> StreamFormat {
        StreamFormat(pcm: 32, isFloat: true, isInterleaved: false, sampleRate: sampleRate, channels: channels)
    }

    /// The rate as a whole number, which most files have it as.
    var wholeRate: UInt32 { sampleRate.isNaN ? 0 : UInt32(max(0, min(4_294_967_295, sampleRate.rounded()))) }
    public var isPCM: Bool { formatID == Self.linearPCM }
    /// Whether every sample has bytes of its own, so that nothing has to be decoded: linear PCM and the two companded kinds.
    public var hasPlainSamples: Bool { isPCM || formatID == code("ulaw") || formatID == code("alaw") }
    public var isInterleaved: Bool { !isPCM || flags & Self.isPlanar == 0 }
    /// How many separate blocks of memory a buffer has.
    public var blocks: Int { isInterleaved ? 1 : Int(channels) }
    /// The bytes from one sample to the next in the same frame.
    public var sampleBytes: Int { channels == 0 ? 0 : Int(isInterleaved ? bytesPerFrame / channels : bytesPerFrame) }
}
