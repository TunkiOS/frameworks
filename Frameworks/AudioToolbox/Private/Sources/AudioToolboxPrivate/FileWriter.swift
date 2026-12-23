#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Writes what is around the audio of a file. The audio starts a page into it, if there is room to be left out, so that what comes before can
/// still grow. What is only known at the end goes there too for the kinds of file that can have it there, and after the audio for the others.
enum FileWriter {
    static let page: Int64 = 4096

    static func isMPEG4(_ kind: UInt32) -> Bool { ["m4af", "m4bf", "mp4f"].contains(text(of: kind)) }
    static func hasChunks(_ kind: UInt32) -> Bool { ["WAVE", "AIFF", "AIFC", "caff"].contains(text(of: kind)) }

    /// Decides where the audio starts, and writes what comes before it.
    static func start(_ contents: inout FileContents, _ store: any ByteStore, isAligned: Bool) throws {
        let head = head(contents)
        contents.dataOffset = place(head.count, contents, isAligned)
        try store.write(0, fill(head, to: contents.dataOffset, contents))
    }
    private static func place(_ size: Int, _ contents: FileContents, _ isAligned: Bool) -> Int64 {
        guard isAligned, dataHead(contents).count > 0, contents.kind != code("NeXT") else { return Int64(size) }
        return max(page, (Int64(size + 12) + page - 1) / page * page)
    }
    /// The part in front of the audio, with a part to skip in it if the audio starts later.
    private static func fill(_ head: [UInt8], to offset: Int64, _ contents: FileContents) -> [UInt8] {
        let tail = dataHead(contents), room = Int(offset) - head.count
        guard room > 0 else { return head }
        let front = Array(head.dropLast(tail.count))
        switch text(of: contents.kind) {
        case "WAVE": return front + Array("FLLR".utf8) + little(room - 8, 4) + [UInt8](repeating: 0, count: room - 8) + tail
        case "AIFF", "AIFC": return front + Array("FLLR".utf8) + big(room - 8, 4) + [UInt8](repeating: 0, count: room - 8) + tail
        case "caff": return front + Array("free".utf8) + big(room - 12, 8) + [UInt8](repeating: 0, count: room - 12) + tail
        default: return front + big(room, 4) + Array("free".utf8) + [UInt8](repeating: 0, count: room - 8) + tail
        }
    }

    /// Whether a file has everything in front of its audio once it is complete, so that it can be played while it still comes in.
    private static func tailIsInFront(_ kind: UInt32) -> Bool { kind == code("caff") || isMPEG4(kind) }
    private static func front(_ contents: FileContents) -> [UInt8] {
        let last = dataHead(contents)
        return head(contents).dropLast(last.count) + tail(contents) + last
    }

    /// Writes the file as it's said to be now. The audio is moved only if what comes before it no longer fits.
    static func finish(_ current: inout FileContents, _ store: any ByteStore, isAligned: Bool) throws {
        var contents = current
        if contents.packets.isEmpty == false || !contents.isConstant { contents.hasPacketTable = contents.hasPacketTable || contents.kind == code("caff") }
        let isWhole = tailIsInFront(contents.kind), head = isWhole ? front(contents) : head(contents), smallest = contents.kind == code("caff") ? 12 : 8
        let room = contents.dataOffset - Int64(head.count)
        if !dataHead(contents).isEmpty || contents.kind == code("NeXT"), room != 0, room < smallest || contents.kind == code("NeXT") {
            let offset = place(head.count, contents, isAligned)
            try move(store, from: contents.dataOffset, to: offset, contents.dataSize)
            contents.dataOffset = offset
        }
        try store.write(0, fill(isWhole ? front(contents) : self.head(contents), to: contents.dataOffset, contents))
        var tail = [UInt8](repeating: 0, count: hasChunks(contents.kind) && contents.kind != code("caff") ? Int(contents.dataSize & 1) : 0)
        if !isWhole { tail += self.tail(contents) }
        try store.write(contents.dataOffset + contents.dataSize, tail)
        try store.resize(contents.dataOffset + contents.dataSize + Int64(tail.count))
        try updateSizes(contents, store)
        contents.isOptimized = true
        contents.chunkIDs = []
        current = contents
    }

    private static func move(_ store: any ByteStore, from: Int64, to: Int64, _ size: Int64) throws {
        guard from != to else { return }
        let step: Int64 = 1 << 20
        var done: Int64 = 0
        while done < size {
            let count = min(step, size - done), at = to > from ? size - done - count : done
            try store.write(to + at, try store.read(from + at, Int(count)))
            done += count
        }
    }

    /// Writes only how long the file and the audio are.
    static func updateSizes(_ contents: FileContents, _ store: any ByteStore) throws {
        let whole = store.size
        switch text(of: contents.kind) {
        case "WAVE":
            try store.write(4, little(UInt32(clamping: whole - 8), 4))
            try store.write(contents.dataOffset - 4, little(UInt32(clamping: contents.dataSize), 4))
        case "AIFF", "AIFC":
            try store.write(4, big(UInt32(clamping: whole - 8), 4))
            try store.write(contents.dataOffset - 12, big(UInt32(clamping: contents.dataSize + 8), 4))
            // How many frames there are is in the first part, which for AIFC follows its version.
            try store.write(contents.kind == code("AIFC") ? 34 : 22, big(UInt32(clamping: contents.packetCount), 4))
        case "caff": try store.write(contents.dataOffset - 12, big(contents.dataSize + 4, 8))
        case "NeXT": try store.write(8, big(UInt32(clamping: contents.dataSize), 4))
        case _ where isMPEG4(contents.kind): try store.write(contents.dataOffset - 8, big(contents.dataSize + 16, 8))
        default: break
        }
    }

    // MARK: Before the audio

    /// What stands right before the audio.
    private static func dataHead(_ contents: FileContents) -> [UInt8] {
        switch text(of: contents.kind) {
        case "WAVE": Array("data".utf8) + little(UInt32(clamping: contents.dataSize), 4)
        case "AIFF", "AIFC": Array("SSND".utf8) + big(UInt32(clamping: contents.dataSize + 8), 4) + big(0, 8)
        case "caff": Array("data".utf8) + big(contents.dataSize + 4, 8) + big(0, 4)
        case _ where isMPEG4(contents.kind): big(1, 4) + Array("mdat".utf8) + big(contents.dataSize + 16, 8)
        default: []
        }
    }
    private static func head(_ contents: FileContents) -> [UInt8] {
        let format = contents.format
        var out: [UInt8]
        switch text(of: contents.kind) {
        case "WAVE":
            out = Array("RIFF".utf8) + big(0, 4) + Array("WAVE".utf8) + chunk("fmt ", waveFormat(contents), isLittle: true)
        case "AIFF", "AIFC":
            let isCoded = contents.kind == code("AIFC")
            out = Array("FORM".utf8) + big(0, 4) + big(contents.kind, 4)
            if isCoded { out += chunk("FVER", big(UInt32(0xA2805140), 4)) }
            // Coded audio is told in packets and as if it had sixteen bits.
            var common = big(format.channels, 2) + big(UInt32(clamping: contents.packetCount), 4) + big(format.bits > 0 && format.isPCM ? format.bits : 16, 2) + extended(format.sampleRate)
            if isCoded {
                let (id, name) = compression(format)
                common += Array(id.utf8) + [UInt8(name.utf8.count)] + Array(name.utf8)
                if common.count & 1 == 1 { common.append(0) }
            }
            out += chunk("COMM", common)
            if let layout = contents.layout { out += chunk("CHAN", caf(layout)) }
        case "caff":
            var flags = format.flags
            if format.isPCM { flags = (format.flags & StreamFormat.isFloat) | (format.flags & StreamFormat.isBigEndian == 0 ? 2 : 0) }
            out = Array("caff".utf8) + big(1, 2) + big(0, 2)
            out += part("desc", big(format.sampleRate.bitPattern, 8) + big(format.formatID, 4) + big(flags, 4) + big(format.bytesPerPacket, 4) + big(format.framesPerPacket, 4)
                + big(format.channels, 4) + big(format.bits, 4))
            if let layout = contents.layout ?? (format.isPCM ? nil : ChannelLayout.usual(channels: Int(format.channels))) { out += part("chan", caf(layout)) }
            if !contents.cookie.isEmpty { out += part("kuki", contents.cookie) }
            if !contents.info.isEmpty {
                let all = contents.info.sorted { $0.key < $1.key }
                out += part("info", big(all.count, 4) + all.flatMap { Array($0.key.utf8) + [0] + Array($0.value.utf8) + [0] })
            }
        case "NeXT":
            let kinds: [UInt32: UInt32] = [8: 2, 16: 3, 24: 4, 32: format.flags & StreamFormat.isFloat != 0 ? 6 : 5, 64: 7]
            let encoding = format.isPCM ? kinds[format.bits] ?? 3 : format.formatID == code("ulaw") ? 1 : 27
            return Array(".snd".utf8) + big(28, 4) + big(UInt32(clamping: contents.dataSize), 4) + big(encoding, 4) + big(format.wholeRate, 4) + big(format.channels, 4) + big(0, 4)
        case _ where isMPEG4(contents.kind):
            let brand = ["m4af": "M4A ", "m4bf": "M4B "][text(of: contents.kind)] ?? "mp42"
            out = box("ftyp", Array(brand.utf8) + big(0, 4) + Array((brand + "mp42isom").utf8))
        default: return []
        }
        return out + dataHead(contents)
    }
    private static func chunk(_ id: String, _ bytes: [UInt8], isLittle: Bool = false) -> [UInt8] {
        Array(id.utf8) + (isLittle ? little(bytes.count, 4) : big(bytes.count, 4)) + bytes + (bytes.count & 1 == 1 ? [0] : [])
    }
    private static func part(_ id: String, _ bytes: [UInt8]) -> [UInt8] { Array(id.utf8) + big(bytes.count, 8) + bytes }
    private static func caf(_ layout: ChannelLayout) -> [UInt8] {
        big(layout.tag, 4) + big(layout.bitmap, 4) + big(layout.labels.count, 4) + layout.labels.flatMap { big($0, 4) + big(0, 16) }
    }

    private static func waveFormat(_ contents: FileContents) -> [UInt8] {
        let format = contents.format, isFloat = format.isPCM && format.flags & StreamFormat.isFloat != 0
        let tag = format.isPCM ? (isFloat ? 3 : 1) : format.formatID == code("ulaw") ? 7 : 6
        // More than two channels, or an order of its own, need the longer form.
        let mask = (contents.layout ?? (format.channels > 2 ? ChannelLayout.usual(channels: Int(format.channels)) : nil))?.asBitmap
        let isLong = format.channels > 2 || contents.layout?.asTag.map { ![ChannelLayout.mono, ChannelLayout.stereo].contains($0) } ?? false
        let start = little(isLong ? 0xfffe : tag, 2) + little(format.channels, 2) + little(format.wholeRate, 4) + little(format.wholeRate &* format.bytesPerFrame, 4)
            + little(format.bytesPerFrame, 2) + little(format.bits, 2)
        guard isLong else { return start }
        return start + little(22, 2) + little(format.bits, 2) + little(mask ?? 0, 4) + little(tag, 2) + [0, 0, 0, 0, 0x10, 0, 0x80, 0, 0, 0xaa, 0, 0x38, 0x9b, 0x71]
    }
    /// The code and the name of what an AIFC file has in it.
    private static func compression(_ format: StreamFormat) -> (String, String) {
        switch text(of: format.formatID) {
        case "ulaw": return ("ulaw", "µLaw 2:1")
        case "alaw": return ("alaw", "ALaw 2:1")
        case "ima4": return ("ima4", "IMA 4:1")
        default:
            if format.flags & StreamFormat.isFloat != 0 { return format.bits == 64 ? ("fl64", "64-bit floating point") : ("fl32", "32-bit floating point") }
            return format.bits == 8 && format.flags & StreamFormat.isSigned == 0 ? ("raw ", "") : ("NONE", "not compressed")
        }
    }
    /// The number of 80 bits that AIFF has a rate in.
    static func extended(_ value: Double) -> [UInt8] {
        guard value > 0, value.isFinite else { return [UInt8](repeating: 0, count: 10) }
        return big(Int(value.exponent) + 16383, 2) + big(UInt64(value.significandBitPattern) << 11 | 1 << 63, 8)
    }

    // MARK: After the audio

    private static func tail(_ contents: FileContents) -> [UInt8] {
        switch text(of: contents.kind) {
        case "WAVE":
            var out = contents.chunks.flatMap { chunk(text(of: $0.id), $0.bytes, isLittle: true) }
            let entries = names.wave.compactMap { id, key in contents.info[key].map { chunk(id, Array($0.utf8) + [0], isLittle: true) } }
            if !entries.isEmpty { out += chunk("LIST", Array("INFO".utf8) + entries.joined(), isLittle: true) }
            return out
        case "AIFF", "AIFC":
            return contents.chunks.flatMap { chunk(text(of: $0.id), $0.bytes) } + names.aiff.compactMap { id, key in contents.info[key].map { chunk(id, Array($0.utf8)) } }.joined()
        case "caff":
            var out: [UInt8] = []
            if contents.hasPacketTable {
                let sizes = contents.isConstant ? [] : contents.packets.flatMap { variable(Int($0.size)) + (contents.format.framesPerPacket == 0 ? variable(Int($0.frames)) : []) }
                out += part("pakt", big(contents.isConstant ? 0 : contents.packetCount, 8) + big(contents.validFrames, 8) + big(contents.primingFrames, 4) + big(contents.remainderFrames, 4) + sizes)
            }
            return out + contents.chunks.flatMap { part(text(of: $0.id), $0.bytes) }
        case _ where isMPEG4(contents.kind): return movie(contents)
        default: return []
        }
    }
    static func chunkIDs(_ contents: FileContents) -> [UInt32] {
        var ids: [String]
        switch text(of: contents.kind) {
        case "WAVE": ids = ["fmt ", "FLLR", "data"]
        case "AIFF": ids = ["COMM", "FLLR", "SSND"]
        case "AIFC": ids = ["FVER", "COMM", "FLLR", "SSND"]
        default: ids = ["desc"] + (contents.format.isPCM && contents.layout == nil ? [] : ["chan"]) + (contents.cookie.isEmpty ? [] : ["kuki"]) + (contents.info.isEmpty ? [] : ["info"])
            + (contents.hasPacketTable ? ["pakt"] : []) + ["free", "data"]
        }
        return ids.map(code) + contents.chunks.map(\.id)
    }

    /// What the kinds of file call what Core Audio has names for.
    static let names = (
        wave: [("INAM", "title"), ("IART", "artist"), ("IPRD", "album"), ("ICMT", "comments"), ("ICOP", "copyright"), ("ICRD", "year"), ("IGNR", "genre"), ("ISFT", "encoding application")],
        aiff: [("NAME", "title"), ("AUTH", "artist"), ("(c) ", "copyright"), ("ANNO", "comments")],
        mpeg4: [("\u{a9}nam", "title"), ("\u{a9}ART", "artist"), ("\u{a9}alb", "album"), ("\u{a9}cmt", "comments"), ("\u{a9}day", "year"), ("\u{a9}gen", "genre"), ("\u{a9}wrt", "composer"),
                ("cprt", "copyright"), ("\u{a9}too", "encoding application")],
        id3: [("TIT2", "title"), ("TPE1", "artist"), ("TALB", "album"), ("COMM", "comments"), ("TYER", "year"), ("TDRC", "year"), ("TCON", "genre"), ("TCOM", "composer"), ("TCOP", "copyright"),
              ("TRCK", "track number"), ("TSSE", "encoding application"), ("TSRC", "ISRC"), ("TBPM", "tempo"), ("TKEY", "key signature"), ("TEXT", "lyricist"), ("TIT3", "subtitle")]
    )

    // MARK: MPEG-4 (ISO/IEC 14496-12 and 14496-14)

    private static func box(_ id: String, _ bytes: [UInt8]) -> [UInt8] { big(bytes.count + 8, 4) + id.unicodeScalars.map { UInt8(truncatingIfNeeded: $0.value) } + bytes }
    private static func movie(_ contents: FileContents) -> [UInt8] {
        let format = contents.format, rate = format.wholeRate, count = contents.packets.count
        let frames = UInt32(clamping: contents.frameCount), valid = UInt32(clamping: contents.validFrames)
        let matrix = [0x10000, 0, 0, 0, 0x10000, 0, 0, 0, 0x40000000].flatMap { big($0, 4) }
        let entry: [UInt8]
        if format.formatID == code("alac") {
            entry = box("alac", big(0, 4) + contents.cookie)
        } else {
            let descriptor = contents.cookie.first == 3 ? contents.cookie
                : CodecSettings.descriptor(contents.cookie.isEmpty ? CodecSettings.aac(sampleRate: format.sampleRate, channels: Int(format.channels)) : contents.cookie, bitRate: 0)
            entry = box("esds", big(0, 4) + descriptor)
        }
        let isLossless = format.formatID == code("alac"), bits = isLossless && contents.cookie.count > 5 ? Int(contents.cookie[5]) : 16
        let description = box(isLossless ? "alac" : "mp4a", big(0, 6) + big(1, 2) + big(0, 8) + big(format.channels, 2) + big(bits, 2) + big(0, 4) + big(min(rate, 65535), 2) + big(0, 2) + entry)
        // All packets are one piece, whose place may need more than 32 bits.
        let times = format.framesPerPacket > 0 ? big(count > 0 ? 1 : 0, 4) + (count > 0 ? big(count, 4) + big(format.framesPerPacket, 4) : [])
            : big(count, 4) + contents.packets.flatMap { big(1, 4) + big($0.frames, 4) }
        let table = box("stbl", box("stsd", big(0, 4) + big(1, 4) + description) + box("stts", big(0, 4) + times)
            + box("stsc", big(0, 4) + big(count > 0 ? 1 : 0, 4) + (count > 0 ? big(1, 4) + big(count, 4) + big(1, 4) : []))
            + box("stsz", big(0, 8) + big(count, 4) + contents.packets.flatMap { big($0.size, 4) })
            + box("co64", big(0, 4) + big(count > 0 ? 1 : 0, 4) + (count > 0 ? big(contents.dataOffset, 8) : [])))
        let media = box("mdia", box("mdhd", big(0, 12) + big(rate, 4) + big(frames, 4) + big(0x55c4, 2) + big(0, 2)) + box("hdlr", big(0, 8) + Array("soun".utf8) + big(0, 13))
            + box("minf", box("smhd", big(0, 8)) + box("dinf", box("dref", big(0, 4) + big(1, 4) + box("url ", big(1, 4)))) + table))
        let track = box("trak", box("tkhd", big(7, 4) + big(0, 8) + big(1, 4) + big(0, 4) + big(valid, 4) + big(0, 8) + big(0, 4) + big(0x100, 2) + big(0, 2) + matrix + big(0, 8))
            + box("edts", box("elst", big(0, 4) + big(1, 4) + big(valid, 4) + big(contents.primingFrames, 4) + big(0x10000, 4))) + media)
        let entries = names.mpeg4.compactMap { id, key in contents.info[key].map { box(id, box("data", big(1, 4) + big(0, 4) + Array($0.utf8))) } }
        let user = entries.isEmpty ? [] : box("udta", box("meta", big(0, 4) + box("hdlr", big(0, 8) + Array("mdirappl".utf8) + big(0, 9)) + box("ilst", Array(entries.joined()))))
        return box("moov", box("mvhd", big(0, 12) + big(rate, 4) + big(valid, 4) + big(0x10000, 4) + big(0x100, 2) + big(0, 10) + matrix + big(0, 24) + big(2, 4)) + track + user)
    }

    /// The seven bytes before each packet of a stream of AAC (ISO/IEC 13818-7).
    static func transportHead(_ format: StreamFormat, size: Int) -> [UInt8] {
        let index = CodecSettings.rates.firstIndex(of: format.sampleRate) ?? 4, channels = format.channels == 8 ? 7 : Int(format.channels & 7), length = size + 7
        let bits: UInt64 = 0xfff << 44 | 1 << 40 | 1 << 38 | UInt64(index) << 34 | UInt64(channels) << 30 | UInt64(length) << 13 | 0x7ff << 2
        return big(bits, 7)
    }
}
