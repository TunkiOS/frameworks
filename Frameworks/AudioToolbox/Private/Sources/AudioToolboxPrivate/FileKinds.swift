/// The kinds of file that there are, and what is known of each without a file.
public struct FileKind: Sendable {
    public let id: UInt32, name: String, extensions: [String], identifiers: [String], types: [String], formats: [UInt32]
    /// The kinds of linear PCM: how many bits, and the flags.
    public let samples: [(bits: UInt32, flags: UInt32)]

    private init(_ id: String, _ name: String, _ extensions: String, _ identifiers: String, _ types: String, _ formats: [String], _ samples: [(UInt32, UInt32)] = []) {
        func list(_ text: String) -> [String] { text.split(separator: ",").map(String.init) }
        self.id = code(id)
        self.name = name
        (self.extensions, self.identifiers, self.types) = (list(extensions), list(identifiers), list(types))
        self.formats = formats.map(code)
        self.samples = samples.map { (bits: $0.0, flags: $0.1) }
    }

    private static let bigWhole: [(UInt32, UInt32)] = [(8, 14), (16, 14), (24, 14), (32, 14)], bigFloat: [(UInt32, UInt32)] = [(32, 11), (64, 11)]
    private static let littleWhole: [(UInt32, UInt32)] = [(16, 12), (24, 12), (32, 12)], littleFloat: [(UInt32, UInt32)] = [(32, 9), (64, 9)]
    private static let mpeg = "audio/mpeg,audio/x-mpeg,audio/mpg,audio/x-mpg,audio/mpa"
    /// Every kind that can be read and written here.
    public static let all: [FileKind] = [
        FileKind("AIFC", "AIFC", "aifc,aiff,aif", "public.aifc-audio", "audio/aiff,audio/x-aiff", ["lpcm", "alaw", "ima4", "ulaw"], bigWhole + bigFloat + [(8, 10)]),
        FileKind("AIFF", "AIFF", "aiff,aif", "public.aiff-audio", "audio/aiff,audio/x-aiff", ["lpcm"], bigWhole),
        FileKind("MPG1", "MPEG Layer 1", "mp1,mpeg,mpa,m1a,m2a", "public.mp1", mpeg, [".mp1"]),
        FileKind("MPG2", "MPEG Layer 2", "mp2,mpeg,mpa,m1a,m2a", "public.mp2", mpeg, [".mp2"]),
        FileKind("MPG3", "MPEG Layer 3", "mp3,mpeg,mpa,m1a,m2a", "public.mp3", "audio/mp3,audio/x-mp3,audio/x-mpeg3,audio/x-mpeg,audio/mpeg,audio/mpeg3,audio/mpg,audio/x-mpg,audio/mpa", [".mp3"]),
        FileKind("NeXT", "NeXT/Sun", "snd,au", "public.au-audio,public.ulaw-audio", "audio/basic,audio/au,audio/snd", ["lpcm", "ulaw", "alaw"], bigWhole + bigFloat),
        FileKind("WAVE", "WAVE", "wav", "com.microsoft.waveform-audio", "audio/wav,audio/wave,audio/x-wav,audio/vnd.wave", ["lpcm", "ulaw", "alaw"], [(8, 8)] + littleWhole + littleFloat),
        FileKind("adts", "AAC ADTS", "aac,adts", "public.aac-audio", "audio/aac,audio/x-aac", ["aac "]),
        FileKind("caff", "CAF", "caf,caff", "com.apple.coreaudio-format", "audio/x-caf", [".mp1", ".mp2", ".mp3", "aac ", "aach", "ac-3", "alac", "alaw", "ec-3", "flac", "ima4", "lpcm", "opus", "ulaw"],
                 bigWhole + bigFloat + littleWhole + littleFloat),
        FileKind("m4af", "Apple MPEG-4 Audio", "m4a,m4r", "public.mpeg-4-audio,com.apple.m4a-audio,com.apple.mpeg-4-ringtone", "audio/x-m4a,audio/x-m4r", ["aac ", "alac"]),
        FileKind("m4bf", "Apple MPEG-4 AudioBooks", "m4b", "public.mpeg-4-audiobooks", "audio/x-m4b", ["aac "]),
        FileKind("mp4f", "MPEG-4 Audio", "mp4,mpg4", "public.mpeg-4", "audio/mp4", ["aac ", "alac"]),
    ]
    public static func named(_ id: UInt32) -> FileKind? { all.first { $0.id == id } }

    /// Whether files of the kind can have audio of a format in them.
    public func takes(_ format: StreamFormat) -> Bool {
        guard formats.contains(format.formatID), format.channels > 0 else { return false }
        guard format.isPCM else { return true }
        // Where the samples are in memory doesn't matter for the files, nor the order of a single byte.
        let flags = format.flags & 0xf
        return format.isInterleaved && samples.contains { $0.bits == format.bits && ($0.flags == flags || (format.bits == 8 && $0.flags & ~2 == flags & ~2)) }
            && format.bytesPerFrame == format.bits / 8 * format.channels
    }
}
