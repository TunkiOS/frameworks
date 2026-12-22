import Foundation

/// What can go wrong with a file, as the numbers that Core Audio has for it.
public enum SoundFileError: Int, Error, Sendable {
    case notFound = 2_003_334_207
    case unknownKind = 1_954_115_647
    case unsupportedFormat = 1_718_449_215
    case endOfFile = -39
    case badParameter = -50
    case exists = -54
    case notReadable = -66_565
}

/// The kinds of file, with the codes that settings name them by.
public enum SoundFileKind: Sendable, CaseIterable {
    case wave, aiff, aifc, caf, mpeg4, mp3, other

    public var code: UInt32 {
        switch self {
        case .wave: fourCharacters("WAVE")
        case .aiff: fourCharacters("AIFF")
        case .aifc: fourCharacters("AIFC")
        case .caf: fourCharacters("caff")
        case .mpeg4: fourCharacters("m4af")
        case .mp3: fourCharacters("MPG3")
        case .other: 0
        }
    }
    /// The kind that a new file of a name gets: a CAF unless its extension says otherwise.
    public init(writing url: URL) {
        switch url.pathExtension.lowercased() {
        case "wav", "wave": self = .wave
        case "aif", "aiff", "aifc": self = .aifc
        case "m4a", "mp4": self = .mpeg4
        case "mp3": self = .mp3
        default: self = .caf
        }
    }
}

/// Where the samples of linear PCM are in a file.
struct PCMFileIndex: Equatable {
    var kind: SoundFileKind, format: StreamFormat, offset: Int, length: Int, layoutTag: UInt32?

    /// The tables of a WAVE, AIFF, AIFC or CAF file. Nil for another file, or one with coded audio in it.
    init?(_ data: Data) {
        let reader = Bytes(data)
        guard data.count >= 12 else { return nil }
        switch (reader.code(0), reader.code(8)) {
        case ("RIFF", "WAVE"): self.init(wave: reader)
        case ("FORM", "AIFF"), ("FORM", "AIFC"): self.init(aiff: reader, isCompressed: reader.code(8) == "AIFC")
        default:
            guard reader.code(0) == "caff" else { return nil }
            self.init(caf: reader)
        }
    }

    private init?(wave file: Bytes) {
        var at = 12, found: StreamFormat?
        while at + 8 <= file.count {
            let name = file.code(at), size = Int(file.little32(at + 4)), body = at + 8
            if name == "fmt ", size >= 16 {
                var tag = file.little16(body)
                if tag == 0xfffe, size >= 40 { tag = file.little16(body + 24) }
                let bits = UInt32(file.little16(body + 14)), channels = UInt32(file.little16(body + 2))
                guard tag == 1 || tag == 3, channels > 0 else { return nil }
                found = StreamFormat(pcm: bits, isFloat: tag == 3, isInterleaved: true, sampleRate: Double(file.little32(body + 4)), channels: channels)
            } else if name == "data", let format = found {
                // A file that was not closed says nothing of its length.
                let length = size == 0 || body + size > file.count ? file.count - body : size
                self.init(kind: .wave, format: format, offset: body, length: length, layoutTag: nil)
                return
            }
            at = body + size + size & 1
        }
        return nil
    }

    private init?(aiff file: Bytes, isCompressed: Bool) {
        var at = 12, found: StreamFormat?, sound: (Int, Int)?
        while at + 8 <= file.count {
            let name = file.code(at), size = Int(file.big32(at + 4)), body = at + 8
            if name == "COMM", size >= 18 {
                let kind = isCompressed && size >= 22 ? file.code(body + 18) : "NONE", bits = UInt32(file.big16(body + 6))
                let format = StreamFormat(
                    pcm: kind == "fl64" || kind == "FL64" ? 64 : kind == "fl32" || kind == "FL32" ? 32 : (bits + 7) / 8 * 8,
                    isFloat: kind.lowercased().hasPrefix("fl"), isSigned: kind != "raw ", isBigEndian: kind != "sowt", isInterleaved: true,
                    sampleRate: file.extended(body + 8), channels: UInt32(file.big16(body)))
                guard ["NONE", "twos", "sowt", "raw ", "fl32", "FL32", "fl64", "FL64", "in24", "in32"].contains(kind), format.channels > 0 else { return nil }
                found = format
            } else if name == "SSND", size >= 8 {
                let start = body + 8 + Int(file.big32(body))
                sound = (start, max(0, min(file.count, body + size) - start))
            }
            at = body + size + size & 1
        }
        guard let found, let sound else { return nil }
        self.init(kind: isCompressed ? .aifc : .aiff, format: found, offset: sound.0, length: sound.1, layoutTag: nil)
    }

    private init?(caf file: Bytes) {
        var at = 8, found: StreamFormat?, tag: UInt32?
        while at + 12 <= file.count {
            let name = file.code(at), size = Int64(bitPattern: UInt64(file.big32(at + 4)) << 32 | UInt64(file.big32(at + 8))), body = at + 12
            if name == "desc", size >= 32 {
                let flags = file.big32(body + 12)
                guard file.code(body + 8) == "lpcm" else { return nil }
                found = StreamFormat(
                    pcm: file.big32(body + 28), isFloat: flags & 1 != 0, isSigned: true, isBigEndian: flags & 2 == 0, isInterleaved: true,
                    sampleRate: Double(bitPattern: UInt64(file.big32(body)) << 32 | UInt64(file.big32(body + 4))), channels: file.big32(body + 24))
            } else if name == "chan", size >= 4 {
                tag = file.big32(body)
            } else if name == "data", let format = found, format.channels > 0 {
                let end = size < 0 || Int64(body) + size > Int64(file.count) ? file.count : body + Int(size)
                self.init(kind: .caf, format: format, offset: body + 4, length: max(0, end - body - 4), layoutTag: tag)
                return
            }
            guard size >= 0, size < Int64(file.count) else { return nil }
            at = body + Int(size)
        }
        return nil
    }

    init(kind: SoundFileKind, format: StreamFormat, offset: Int, length: Int, layoutTag: UInt32?) {
        (self.kind, self.format, self.offset, self.length, self.layoutTag) = (kind, format, offset, length, layoutTag)
    }

    /// What comes before the samples in a file of them, once their length is known.
    func header() -> [UInt8] {
        var out: [UInt8] = []
        func big16(_ value: Int) { out += [UInt8(truncatingIfNeeded: value >> 8), UInt8(truncatingIfNeeded: value)] }
        func big32(_ value: Int) { big16(value >> 16); big16(value) }
        func big64(_ value: UInt64) { big32(Int(truncatingIfNeeded: value >> 32)); big32(Int(truncatingIfNeeded: value & 0xffff_ffff)) }
        func little16(_ value: Int) { out += [UInt8(truncatingIfNeeded: value), UInt8(truncatingIfNeeded: value >> 8)] }
        func little32(_ value: Int) { little16(value); little16(value >> 16) }
        func text(_ value: String) { out += Array(value.utf8) }
        let isFloat = format.flags & StreamFormat.isFloat != 0, frame = Int(format.bytesPerFrame), rate = format.sampleRate
        switch kind {
        case .wave:
            text("RIFF"); little32(36 + length + length & 1); text("WAVEfmt "); little32(16)
            little16(isFloat ? 3 : 1); little16(Int(format.channels)); little32(Int(rate)); little32(Int(rate) * frame); little16(frame); little16(Int(format.bits))
            text("data"); little32(length)
        case .aiff, .aifc:
            text("FORM"); big32(4 + 12 + 8 + 24 + 16 + length + length & 1); text("AIFCFVER"); big32(4); big32(0xa280_5140)
            text("COMM"); big32(24); big16(Int(format.channels)); big32(frame > 0 ? length / frame : 0); big16(Int(format.bits))
            out += Bytes.extended(rate)
            text(isFloat ? format.bits == 64 ? "fl64" : "fl32" : "NONE"); big16(0)
            text("SSND"); big32(8 + length); big32(0); big32(0)
        default:
            text("caff"); big16(1); big16(0)
            text("desc"); big64(32); big64(rate.bitPattern); text("lpcm")
            big32((isFloat ? 1 : 0) | (format.flags & StreamFormat.isBigEndian == 0 ? 2 : 0))
            big32(frame); big32(1); big32(Int(format.channels)); big32(Int(format.bits))
            if let layoutTag { text("chan"); big64(12); big32(Int(layoutTag)); big32(0); big32(0) }
            text("data"); big64(UInt64(length + 4)); big32(0)
        }
        return out
    }
}

/// Reads numbers out of a file.
struct Bytes {
    let data: Data, base: Int
    var count: Int { data.count }
    init(_ data: Data) { (self.data, base) = (data, data.startIndex) }

    func byte(_ at: Int) -> UInt32 { at >= 0 && at < data.count ? UInt32(data[base + at]) : 0 }
    func code(_ at: Int) -> String { String((0..<4).map { Character(UnicodeScalar(UInt8(byte(at + $0)))) }) }
    func big16(_ at: Int) -> UInt32 { byte(at) << 8 | byte(at + 1) }
    func big32(_ at: Int) -> UInt32 { big16(at) << 16 | big16(at + 2) }
    func little16(_ at: Int) -> UInt32 { byte(at + 1) << 8 | byte(at) }
    func little32(_ at: Int) -> UInt32 { little16(at + 2) << 16 | little16(at) }
    /// The ten bytes that AIFF has a rate in.
    func extended(_ at: Int) -> Double {
        let exponent = Int(big16(at) & 0x7fff) - 16383 - 63
        return Double(UInt64(big32(at + 2)) << 32 | UInt64(big32(at + 6))) * pow(2, Double(exponent))
    }
    static func extended(_ value: Double) -> [UInt8] {
        guard value > 0 else { return [UInt8](repeating: 0, count: 10) }
        let exponent = Int(value.exponent), mantissa = UInt64(value.significand * 9_223_372_036_854_775_808), sign = UInt32(exponent + 16383)
        return [UInt8(sign >> 8), UInt8(sign & 0xff)] + (0..<8).map { UInt8(truncatingIfNeeded: mantissa >> (56 - 8 * $0)) }
    }
}

/// Coded audio in a file, sample by sample from a place on.
protocol CodedReader: AnyObject {
    var format: StreamFormat { get }
    var cookie: [UInt8] { get }
    var frames: Int { get }
    /// Goes to a frame, for the next samples to start at.
    func seek(_ frame: Int) throws
    /// Some of the samples that come next: none at the end.
    func next() throws -> [[Double]]
}
protocol CodedWriter: AnyObject {
    var cookie: [UInt8] { get }
    func write(_ samples: Planes) throws
    func finish() throws
}

/// A file of audio that is read from.
public final class SoundFileReader {
    public let kind: SoundFileKind, format: StreamFormat, cookie: [UInt8], layoutTag: UInt32?
    /// How many frames there are.
    public let length: Int

    private let data: Data, pcm: (index: PCMFileIndex, layout: SampleLayout)?
    private let coded: (any CodedReader)?
    private var waiting: [[Double]] = [], codedPosition = 0
    private var temporary: URL?

    public convenience init(_ url: URL) throws {
        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { throw SoundFileError.notFound }
        try self.init(data, url: url)
    }
    /// Audio in memory. What is coded goes through a file of its own.
    public convenience init(_ data: Data) throws { try self.init(data, url: nil) }

    private init(_ data: Data, url: URL?) throws {
        guard !data.isEmpty else { throw SoundFileError.endOfFile }
        self.data = data
        if let index = PCMFileIndex(data), let layout = SampleLayout(index.format) {
            (kind, format, cookie, layoutTag, coded) = (index.kind, index.format, [], index.layoutTag, nil)
            length = index.length / Int(index.format.bytesPerFrame)
            pcm = (index, layout)
            return
        }
        pcm = nil
        var file = url
        if file == nil {
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("audio-\(UUID().uuidString)")
            guard (try? data.write(to: made)) != nil else { throw SoundFileError.unknownKind }
            (file, temporary) = (made, made)
        }
        guard let file, let coded = openCoded(file.path) else {
            if let temporary { try? FileManager.default.removeItem(at: temporary) }
            throw SoundFileError.unknownKind
        }
        let bytes = Bytes(data)
        kind = bytes.code(4) == "ftyp" ? .mpeg4 : bytes.code(0) == "caff" ? .caf : bytes.code(0).hasPrefix("ID3") || coded.format.formatID == fourCharacters(".mp3") ? .mp3 : .other
        (self.coded, format, cookie, length) = (coded, coded.format, coded.cookie, coded.frames)
        layoutTag = coded.format.channels == 1 ? ChannelLayoutTag.mono : coded.format.channels == 2 ? ChannelLayoutTag.stereo : nil
        waiting = [[Double]](repeating: [], count: Int(format.channels))
    }
    deinit { if let temporary { try? FileManager.default.removeItem(at: temporary) } }

    /// The samples of some frames: fewer at the end of the file.
    public func read(from start: Int, frames: Int) throws -> [[Double]] {
        let count = max(0, min(frames, length - start))
        guard start >= 0, count > 0 else { return [[Double]](repeating: [], count: Int(format.channels)) }
        if let (index, layout) = pcm {
            let frame = Int(index.format.bytesPerFrame), from = data.startIndex + index.offset + start * frame
            return layout.read([UInt8](data[from..<from + count * frame]))
        }
        guard let coded else { return [] }
        if start != codedPosition {
            try coded.seek(start)
            waiting = waiting.map { _ in [] }
            codedPosition = start
        }
        while (waiting.first?.count ?? 0) < count {
            let more = try coded.next()
            guard let got = more.first?.count, got > 0 else { break }
            for channel in waiting.indices { waiting[channel] += more[min(channel, more.count - 1)] }
        }
        let missing = count - (waiting.first?.count ?? 0)
        if missing > 0 { for channel in waiting.indices { waiting[channel] += [Double](repeating: 0, count: missing) } }
        let out = waiting.map { Array($0.prefix(count)) }
        for channel in waiting.indices { waiting[channel].removeFirst(count) }
        codedPosition += count
        return out
    }
}

/// A file of audio that is written to.
public final class SoundFileWriter {
    public let kind: SoundFileKind, format: StreamFormat
    public private(set) var length = 0
    public var cookie: [UInt8] { coded?.cookie ?? [] }

    private var index: PCMFileIndex, layout: SampleLayout?, file: FileHandle?, coded: (any CodedWriter)?

    /// Starts a file in place of any that was there. The format is what the kind of file can hold of the one asked for.
    public init(_ url: URL, format wanted: StreamFormat, bitRate: Int? = nil, layoutTag: UInt32? = nil) throws {
        kind = SoundFileKind(writing: url)
        var format = wanted
        if wanted.isPCM {
            let isFloat = wanted.flags & StreamFormat.isFloat != 0, isBig = wanted.flags & StreamFormat.isBigEndian != 0
            guard kind != .mp3, wanted.channels > 0 else { throw SoundFileError.unsupportedFormat }
            format = StreamFormat(
                pcm: wanted.bits, isFloat: isFloat, isSigned: kind != .wave && wanted.bits == 8 ? true : nil,
                isBigEndian: kind == .aifc || (kind == .caf && isBig), isInterleaved: true, sampleRate: wanted.sampleRate, channels: wanted.channels)
        }
        self.format = format
        index = PCMFileIndex(kind: kind, format: format, offset: 0, length: 0, layoutTag: layoutTag)
        guard FileManager.default.createFile(atPath: url.path, contents: nil) else { throw SoundFileError.notFound }
        do {
            if format.isPCM, kind != .mpeg4 {
                guard let layout = SampleLayout(format) else { throw SoundFileError.unsupportedFormat }
                self.layout = layout
                file = try? FileHandle(forWritingTo: url)
                guard let file else { throw SoundFileError.notFound }
                try file.write(contentsOf: Data(index.header()))
            } else {
                guard let coded = createCoded(url.path, kind: kind, format: format, bitRate: bitRate) else { throw SoundFileError.unsupportedFormat }
                self.coded = coded
            }
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error
        }
    }
    deinit { close() }

    public func write(_ samples: [[Double]]) throws {
        guard samples.count == Int(format.channels) else { throw SoundFileError.badParameter }
        let frames = samples.first?.count ?? 0
        guard frames > 0 else { return }
        if let layout, let file {
            let bytes = layout.bytes(samples)
            try file.write(contentsOf: Data(bytes))
            index.length += bytes.count
        } else if let coded {
            try coded.write(samples.planes)
        } else {
            throw SoundFileError.notReadable
        }
        length += frames
    }
    /// Writes down how long the file became.
    public func close() {
        if let file {
            if index.length & 1 == 1, kind != .caf { try? file.write(contentsOf: Data([0])) }
            try? file.seek(toOffset: 0)
            try? file.write(contentsOf: Data(index.header()))
            try? file.close()
        }
        try? coded?.finish()
        (file, coded) = (nil, nil)
    }
}
