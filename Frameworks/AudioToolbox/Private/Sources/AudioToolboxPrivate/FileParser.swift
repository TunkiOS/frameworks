/// Finds out what is in an audio file.
struct FileParser {
    private let store: any ByteStore, size: Int64
    /// Whether the bytes come one after the other: everything has to be known by the time the audio starts.
    private let isStream: Bool
    init(_ store: any ByteStore, isStream: Bool = false) { (self.store, size, self.isStream) = (store, store.size, isStream) }

    /// The kind of file that the first bytes tell of, if they do.
    static func kind(_ head: [UInt8]) -> UInt32? {
        var reader = ByteReader(head)
        let first = reader.code(), second = reader.code(), third = reader.code()
        switch (first, second, third) {
        case ("RIFF", _, "WAVE"), ("RF64", _, "WAVE"), ("BW64", _, "WAVE"): return code("WAVE")
        case ("FORM", _, "AIFF"), ("FORM", _, "AIFC"): return code(third)
        case ("caff", _, _): return code("caff")
        case (".snd", _, _): return code("NeXT")
        case (_, "ftyp", _): return code(movieKind(third))
        default: return nil
        }
    }
    private static func movieKind(_ brand: String) -> String { ["M4B ": "m4bf", "M4A ": "m4af"][brand] ?? "mp4f" }

    func parse(hint: UInt32) throws -> FileContents {
        let head = try store.read(0, 16)
        guard !head.isEmpty else { throw AudioError("wht?") }
        var reader = ByteReader(head)
        let first = reader.code(), second = reader.code(), third = reader.code()
        switch (first, third) {
        case ("RIFF", "WAVE"), ("RF64", "WAVE"), ("BW64", "WAVE"): return try wave()
        case ("FORM", "AIFF"), ("FORM", "AIFC"): return try aiff(third)
        default: break
        }
        if first == "caff" { return try caf() }
        if first == ".snd" { return try next() }
        if ["ftyp", "moov", "mdat", "free", "wide", "skip"].contains(second) { return try mpeg4(brand: third) }
        // Streams of packets have nothing at their start that tells for sure, but the next packet has to be where the first one says.
        if let found = try stream(isTransport: true) ?? stream(isTransport: false) { return found }
        throw AudioError("typ?")
    }

    private func walk(from start: Int64, isLittle: Bool, _ body: (String, Int64, Int64) throws -> Void) throws {
        var at = start
        while at + 8 <= size {
            var reader = ByteReader(try store.read(at, 8))
            let id = reader.code(), length = Int64(isLittle ? reader.little32() : reader.big32())
            try body(id, at + 8, min(length, size - at - 8))
            if isStream, id == "data" || id == "SSND" { return }
            at += 8 + length + (length & 1)
        }
    }
    private func read(_ start: Int64, _ count: Int64) throws -> [UInt8] {
        // Nothing around the audio is this large but in a file that is damaged.
        guard count <= 1 << 28 else { throw AudioError("dta?") }
        return try store.read(start, Int(count))
    }
    private func string(_ bytes: [UInt8]) -> String { String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self) }

    // MARK: Files in parts

    private func wave() throws -> FileContents {
        var format: StreamFormat?, contents = FileContents(code("WAVE"), StreamFormat(0, 0, channels: 0)), hasData = false, longSize: Int64?
        try walk(from: 12, isLittle: true) { id, start, length in
            contents.chunkIDs.append(code(id))
            switch id {
            case "ds64":
                var reader = ByteReader(try read(start, min(length, 24)), at: 8)
                longSize = Int64(clamping: reader.number(8, isLittle: true))
            case "fmt ": (format, contents.layout) = try waveFormat(ByteReader(try read(start, length)))
            case "data" where !hasData:
                hasData = true
                (contents.dataOffset, contents.dataSize) = (start, min(longSize.map { length == 0xffffffff || $0 > length ? $0 : length } ?? length, size - start))
            case "FLLR", "JUNK", "fact": break
            case "LIST":
                let bytes = try read(start, length)
                guard bytes.starts(with: Array("INFO".utf8)) else { return contents.chunks.append(.init(id: code(id), bytes: bytes)) }
                var reader = ByteReader(bytes, at: 4)
                while reader.left > 8 {
                    let name = reader.code(), count = Int(reader.little32()), value = string(reader.take(count))
                    if count & 1 == 1 { reader.at += 1 }
                    if let key = FileWriter.names.wave.first(where: { $0.0 == name })?.1 { contents.info[key] = value }
                }
            default: contents.chunks.append(.init(id: code(id), bytes: try read(start, length)))
            }
        }
        guard let format, hasData else { throw AudioError("dta?") }
        contents.format = format
        return contents
    }
    private func waveFormat(_ reader: ByteReader) throws -> (StreamFormat, ChannelLayout?) {
        var reader = reader, layout: ChannelLayout?
        var tag = reader.little16()
        let channels = UInt32(reader.little16()), rate = Double(reader.little32())
        _ = reader.little32()
        let frame = UInt32(reader.little16())
        var bits = UInt32(reader.little16())
        if tag == 0xfffe {
            _ = reader.little16()
            let valid = UInt32(reader.little16()), mask = reader.little32()
            tag = reader.little16()
            if mask != 0, mask.nonzeroBitCount == Int(channels) {
                let found = ChannelLayout(tag: ChannelLayout.usesBitmap, bitmap: mask)
                layout = found.asTag.map { ChannelLayout(tag: $0) } ?? found
            }
            if valid > 0, valid < bits, tag == 1 { bits = valid }
        }
        guard channels > 0, frame > 0 else { throw AudioError("dta?") }
        switch tag {
        case 1, 3:
            guard frame % channels == 0 else { throw AudioError.format }
            var format = StreamFormat(pcm: bits, isFloat: tag == 3, sampleRate: rate, channels: channels)
            if format.bytesPerFrame != frame {
                // Fewer bits than there is room for are at the upper end.
                format.flags = format.flags & ~StreamFormat.isPacked | StreamFormat.isAlignedHigh
                (format.bytesPerFrame, format.bytesPerPacket) = (frame, frame)
            }
            return (format, layout)
        case 6, 7: return (try FormatCatalog.completed(StreamFormat(rate, code(tag == 7 ? "ulaw" : "alaw"), channels: channels)), layout)
        case 0x55: return (StreamFormat(rate, code(".mp3"), framesPerPacket: 1152, channels: channels), layout)
        default: throw AudioError.format
        }
    }

    private func aiff(_ kind: String) throws -> FileContents {
        var format: StreamFormat?, contents = FileContents(code(kind), StreamFormat(0, 0, channels: 0)), hasData = false, count: Int64 = 0
        try walk(from: 12, isLittle: false) { id, start, length in
            contents.chunkIDs.append(code(id))
            switch id {
            case "COMM":
                var reader = ByteReader(try read(start, length))
                let channels = UInt32(reader.big16())
                count = Int64(reader.big32())
                let bits = UInt32(reader.big16()), exponent = reader.big16(), significand = reader.number(8)
                let rate = significand == 0 ? 0 : Double(sign: .plus, exponent: (exponent & 0x7fff) - 16383 - 63, significand: Double(significand))
                let kindOfData = kind == "AIFC" ? reader.code() : "NONE", rounded = (bits + 7) / 8 * 8
                func whole(_ isBig: Bool, _ bits: UInt32) -> StreamFormat { StreamFormat(pcm: bits, isSigned: true, isBigEndian: isBig, sampleRate: rate, channels: channels) }
                guard channels > 0 else { throw AudioError("dta?") }
                switch kindOfData {
                case "NONE", "twos", "in24", "in32": format = whole(true, kindOfData == "in24" ? 24 : kindOfData == "in32" ? 32 : rounded)
                case "sowt": format = whole(false, rounded)
                case "raw ": format = StreamFormat(pcm: 8, isBigEndian: true, sampleRate: rate, channels: channels)
                case "fl32", "FL32": format = StreamFormat(pcm: 32, isFloat: true, isBigEndian: true, sampleRate: rate, channels: channels)
                case "fl64", "FL64": format = StreamFormat(pcm: 64, isFloat: true, isBigEndian: true, sampleRate: rate, channels: channels)
                case "ulaw", "ULAW", "alaw", "ALAW", "ima4": format = try FormatCatalog.completed(StreamFormat(rate, code(kindOfData.lowercased()), channels: channels))
                default: throw AudioError.format
                }
            case "SSND":
                var reader = ByteReader(try store.read(start, 8))
                let skipped = Int64(reader.big32())
                hasData = true
                (contents.dataOffset, contents.dataSize) = (start + 8 + skipped, max(0, length - 8 - skipped))
            case "FVER", "FLLR": break
            case "CHAN": contents.layout = layout(try read(start, length))
            default:
                let bytes = try read(start, length)
                if let key = FileWriter.names.aiff.first(where: { $0.0 == id })?.1 { contents.info[key] = string(bytes) } else { contents.chunks.append(.init(id: code(id), bytes: bytes)) }
            }
        }
        guard let format, hasData || count == 0 else { throw AudioError("dta?") }
        contents.format = format
        contents.dataSize = min(contents.dataSize, count * Int64(format.bytesPerPacket))
        return contents
    }
    private func layout(_ bytes: [UInt8]) -> ChannelLayout? {
        var reader = ByteReader(bytes)
        let tag = reader.big32(), bitmap = reader.big32(), count = Int(reader.big32())
        guard bytes.count >= 12, count <= 256 else { return nil }
        return ChannelLayout(tag: tag, bitmap: bitmap, labels: (0..<count).map { _ in
            defer { reader.at += 16 }
            return reader.big32()
        })
    }

    private func caf() throws -> FileContents {
        var format: StreamFormat?, contents = FileContents(code("caff"), StreamFormat(0, 0, channels: 0)), table: [UInt8]?, at: Int64 = 8
        while at + 12 <= size {
            var reader = ByteReader(try store.read(at, 12))
            let id = reader.code(), told = Int64(bitPattern: reader.number(8)), start = at + 12
            // The size of audio that is still being written isn't known.
            let length = told < 0 && id == "data" ? size - start : told
            guard length >= 0, length < 1 << 60 else { throw AudioError("dta?") }
            contents.chunkIDs.append(code(id))
            switch id {
            case "desc":
                var reader = ByteReader(try read(start, min(length, 32)))
                let rate = Double(bitPattern: reader.number(8)), formatID = reader.big32(), flags = reader.big32()
                var found = StreamFormat(rate, formatID, flags: flags, bytesPerPacket: reader.big32(), framesPerPacket: reader.big32(), channels: reader.big32(), bits: reader.big32())
                guard found.channels > 0, found.channels <= 1024, found.framesPerPacket <= 1 << 24, found.bits <= 64 else { throw AudioError("dta?") }
                if found.isPCM {
                    let packed = found.bits > 0 && found.bytesPerPacket == found.bits / 8 * found.channels
                    found.flags = (flags & 1 != 0 ? StreamFormat.isFloat : StreamFormat.isSigned) | (flags & 2 == 0 ? StreamFormat.isBigEndian : 0) | (packed ? StreamFormat.isPacked : 0)
                    found.bytesPerFrame = found.bytesPerPacket
                } else if found.hasPlainSamples {
                    found.bytesPerFrame = found.bytesPerPacket
                }
                format = found
            case "data":
                (contents.dataOffset, contents.dataSize) = (start + 4, max(0, min(length, size - start) - 4))
                if isStream, format?.bytesPerPacket == 0, table == nil { throw AudioError("optm") }
            case "chan": contents.layout = layout(try read(start, length))
            case "kuki": contents.cookie = try read(start, length)
            case "pakt": table = try read(start, length)
            case "info", "strg":
                guard id == "info" else { break }
                var reader = ByteReader(try read(start, length))
                for _ in 0..<min(1000, reader.big32()) where reader.left > 0 {
                    let key = string(Array(reader.bytes[reader.at...]))
                    reader.at += key.utf8.count + 1
                    guard reader.left > 0 else { break }
                    let value = string(Array(reader.bytes[reader.at...]))
                    reader.at += value.utf8.count + 1
                    contents.info[key] = value
                }
            case "free": break
            default: contents.chunks.append(.init(id: code(id), bytes: try read(start, length)))
            }
            if isStream, id == "data" { break }
            at = start + length
        }
        guard let format, contents.dataOffset > 0 else { throw AudioError("dta?") }
        contents.format = format
        guard let table else {
            if !contents.isConstant { throw AudioError("dta?") }
            return contents
        }
        var reader = ByteReader(table)
        let count = reader.number(8), valid = min(1 << 60, Int64(bitPattern: reader.number(8)))
        contents.hasPacketTable = true
        (contents.primingFrames, contents.remainderFrames) = (Int(max(0, Int32(bitPattern: reader.big32()))), Int(max(0, Int32(bitPattern: reader.big32()))))
        if !contents.isConstant {
            var end: Int64 = 0
            for _ in 0..<min(count, UInt64(reader.left)) {
                guard let length = reader.variable(), let frames = format.framesPerPacket > 0 ? 0 : reader.variable(), end + Int64(length) <= contents.dataSize else { break }
                contents.packets.append(.init(offset: end, size: UInt32(clamping: length), frames: UInt32(clamping: frames)))
                end += Int64(length)
            }
        }
        // The table says how much there is to hear, which goes before what it says of the end.
        if valid > 0 { contents.remainderFrames = Int(max(0, contents.frameCount - Int64(contents.primingFrames) - valid)) }
        return contents
    }

    private func next() throws -> FileContents {
        var reader = ByteReader(try store.read(4, 20))
        let offset = Int64(reader.big32()), length = reader.big32(), encoding = reader.big32(), rate = Double(reader.big32()), channels = reader.big32()
        guard channels > 0, channels <= 1024, offset >= 24 else { throw AudioError("dta?") }
        func whole(_ bits: UInt32) -> StreamFormat { StreamFormat(pcm: bits, isSigned: true, isBigEndian: true, sampleRate: rate, channels: channels) }
        let format: StreamFormat
        switch encoding {
        case 1: format = try FormatCatalog.completed(StreamFormat(rate, code("ulaw"), channels: channels))
        case 27: format = try FormatCatalog.completed(StreamFormat(rate, code("alaw"), channels: channels))
        case 2...5: format = whole(8 * (encoding - 1))
        case 6, 7: format = StreamFormat(pcm: encoding == 6 ? 32 : 64, isFloat: true, isBigEndian: true, sampleRate: rate, channels: channels)
        default: throw AudioError.format
        }
        var contents = FileContents(code("NeXT"), format)
        (contents.dataOffset, contents.dataSize) = (offset, length == 0xffffffff ? max(0, size - offset) : min(Int64(length), max(0, size - offset)))
        return contents
    }

    // MARK: MPEG-4 (ISO/IEC 14496-12 and 14496-14)

    /// The boxes in some bytes, by their names.
    private func boxes(_ bytes: [UInt8], from start: Int = 0) -> [(id: String, body: [UInt8])] {
        var reader = ByteReader(bytes, at: start), out: [(String, [UInt8])] = []
        while reader.left >= 8 {
            var length = Int(reader.big32()), head = 8
            // Some names start with a letter that isn't ASCII.
            let id = String(String.UnicodeScalarView(reader.take(4).map { UnicodeScalar($0) }))
            if length == 1 { (length, head) = (Int(clamping: reader.number(8)), 16) }
            if length == 0 { length = reader.left + head }
            guard length >= head else { break }
            out.append((id, reader.take(length - head)))
        }
        return out
    }
    private func box(_ path: String..., in bytes: [UInt8]) -> [UInt8]? {
        path.reduce(bytes as [UInt8]?) { bytes, id in bytes.flatMap { boxes($0).first { $0.id == id }?.body } }
    }
    private func mpeg4(brand: String) throws -> FileContents {
        var at: Int64 = 0, movie: [UInt8]?, audio: (Int64, Int64)?, order: [String] = []
        while at + 8 <= size, movie == nil || (audio == nil && !isStream) {
            var reader = ByteReader(try store.read(at, 16))
            var length = Int64(reader.big32()), head: Int64 = 8
            let id = reader.code()
            if length == 1 { (length, head) = (Int64(clamping: reader.number(8)), 16) }
            if length == 0 { length = size - at }
            guard length >= head, length < 1 << 60 else { break }
            if id == "moov" { movie = try read(at + head, length - head) }
            if id == "mdat", isStream { throw AudioError("optm") }
            if id == "mdat" { audio = (at + head, min(length, size - at) - head) }
            order.append(id)
            at += length
        }
        guard let movie else { throw AudioError("typ?") }
        for (id, track) in boxes(movie) where id == "trak" {
            guard let media = box("mdia", in: track), let handler = box("hdlr", in: media), handler.count >= 12, Array(handler[8..<12]) == Array("soun".utf8),
                  let table = box("minf", "stbl", in: media) else { continue }
            var contents = FileContents(code(Self.movieKind(brand)), try trackFormat(table))
            contents.cookie = try trackCookie(table, contents.format)
            if contents.format.formatID == code("alac"), contents.cookie.count > 5 { contents.bitDepth = UInt32(contents.cookie[5]) }
            contents.isOptimized = order.firstIndex(of: "moov").map { $0 < order.firstIndex(of: "mdat") ?? .max } ?? true || order.last == "moov"
            try locate(table, &contents)
            edit(track, movie, &contents)
            for (id, body) in boxes(movie) where id == "udta" { describe(body, &contents) }
            contents.hasPacketTable = true
            return contents
        }
        throw AudioError.format
    }
    /// The first description in a track's table.
    private func description(_ table: [UInt8]) -> (id: String, body: [UInt8])? { box("stsd", in: table).flatMap { boxes($0, from: 8).first } }
    private func trackFormat(_ table: [UInt8]) throws -> StreamFormat {
        guard let (id, body) = description(table) else { throw AudioError("dta?") }
        var reader = ByteReader(body, at: 16)
        let channels = UInt32(reader.big16())
        reader.at += 6
        let rate = Double(reader.big32()) / 65536
        switch id {
        case "mp4a":
            guard let descriptor = box("esds", in: Array(body.dropFirst(28))) else { throw AudioError.format }
            guard let found = CodecSettings.settings(inDescriptor: Array(descriptor.dropFirst(4))).flatMap(CodecSettings.aac) else { throw AudioError.format }
            return StreamFormat(found.sampleRate, code("aac "), framesPerPacket: 1024, channels: found.channels > 0 ? UInt32(found.channels) : channels)
        case "alac":
            let cookie = try trackCookie(table, StreamFormat(rate, code("alac"), channels: channels))
            var settings = ByteReader(cookie)
            let frames = settings.big32()
            settings.at = 5
            let bits = settings.byte()
            settings.at = 9
            let count = UInt32(settings.byte())
            settings.at = 20
            guard count > 0, frames <= 1 << 24 else { throw AudioError("dta?") }
            return StreamFormat(Double(settings.big32()), code("alac"), flags: [16: 1, 20: 2, 24: 3, 32: 4][bits] ?? 0, framesPerPacket: frames, channels: count)
        default: throw AudioError.format
        }
    }
    private func trackCookie(_ table: [UInt8], _ format: StreamFormat) throws -> [UInt8] {
        let isLossless = format.formatID == code("alac")
        guard let (_, body) = description(table), let cookie = box(isLossless ? "alac" : "esds", in: Array(body.dropFirst(28))), cookie.count > 4 else { throw AudioError("dta?") }
        return Array(cookie.dropFirst(4))
    }
    /// Where each packet is: the sizes are in one table, and how the packets are put together in two others.
    private func locate(_ table: [UInt8], _ contents: inout FileContents) throws {
        guard let sizes = box("stsz", in: table), let groups = box("stsc", in: table) else { throw AudioError("dta?") }
        var reader = ByteReader(sizes, at: 4)
        let same = reader.big32(), count = Int(min(reader.big32(), same > 0 ? 1 << 26 : UInt32(sizes.count / 4)))
        let isLong = box("stco", in: table) == nil
        guard let places = box(isLong ? "co64" : "stco", in: table) else { throw AudioError("dta?") }
        var starts = ByteReader(places, at: 4), group = ByteReader(groups, at: 4)
        let pieces = Int(starts.big32()), groupCount = Int(group.big32())
        var plan = (0..<min(groupCount, groups.count / 12)).map { _ in (first: Int(group.big32()), count: Int(group.big32()), skipped: group.big32()) }[...]
        var each = 0, all: [FileContents.Packet] = [], total: Int64 = 0
        for piece in 1...max(1, min(pieces, places.count / 4)) where all.count < count {
            if let next = plan.first, next.first <= piece {
                each = next.count
                plan.removeFirst()
            }
            var at = isLong ? Int64(starts.number(8) & 0xfff_ffff_ffff_ffff) : Int64(starts.big32())
            for _ in 0..<min(each, count - all.count) {
                let length = same > 0 ? same : reader.big32()
                // There can't be more audio than there is file, or packets after its end.
                total += Int64(length)
                guard total <= size, at < size else { throw AudioError("dta?") }
                all.append(.init(offset: at, size: length))
                at += Int64(length)
            }
        }
        // From the first packet on, as the places in a file are told from where its audio starts.
        contents.dataOffset = all.map(\.offset).min() ?? 0
        contents.packets = all.map { .init(offset: $0.offset - contents.dataOffset, size: $0.size) }
        contents.dataSize = all.reduce(0) { $0 + Int64($1.size) }
    }
    /// What is silent at the start and the end: an edit list says so, or a comment that iTunes writes.
    private func edit(_ track: [UInt8], _ movie: [UInt8], _ contents: inout FileContents) {
        if let list = box("edts", "elst", in: track), let head = box("mvhd", in: movie) {
            var reader = ByteReader(list), clock = ByteReader(head, at: head.first == 1 ? 20 : 12)
            let isLong = reader.byte() == 1
            reader.at = 8
            let length = Double(isLong ? reader.number(8) : UInt64(reader.big32())), start = isLong ? Int64(bitPattern: reader.number(8)) : Int64(Int32(bitPattern: reader.big32()))
            let scale = Double(clock.big32()), valid = scale > 0 ? Int64(min(1e15, (length * contents.format.sampleRate / scale).rounded())) : 0
            if start >= 0, start < 1 << 50, valid > 0, start + valid <= contents.frameCount {
                (contents.primingFrames, contents.remainderFrames) = (Int(start), Int(contents.frameCount - start - valid))
            }
        }
        let list = box("udta", "meta", in: movie).flatMap { box("ilst", in: Array($0.dropFirst(4))) }
        for (id, body) in list.map({ boxes($0) }) ?? [] where id == "----" {
            guard let name = box("name", in: body), String(decoding: name.dropFirst(4), as: UTF8.self) == "iTunSMPB", let data = box("data", in: body) else { continue }
            let numbers = String(decoding: data.dropFirst(8), as: UTF8.self).split(separator: " ").map { Int($0, radix: 16) ?? 0 }
            if numbers.count >= 4, (0..<1 << 31).contains(numbers[1]), (0..<1 << 31).contains(numbers[2]) { (contents.primingFrames, contents.remainderFrames) = (numbers[1], numbers[2]) }
        }
    }
    private func describe(_ user: [UInt8], _ contents: inout FileContents) {
        guard let meta = box("meta", in: user), let list = box("ilst", in: Array(meta.dropFirst(4))) else { return }
        for (id, body) in boxes(list) {
            if let key = FileWriter.names.mpeg4.first(where: { $0.0 == id })?.1, let data = box("data", in: body), data.count >= 8 { contents.info[key] = string(Array(data.dropFirst(8))) }
        }
    }

    // MARK: Streams

    /// A file that is packets of AAC with a head each, or of MPEG audio. Nil if it isn't.
    private func stream(isTransport: Bool) throws -> FileContents? {
        var start: Int64 = 0, info: [String: String] = [:]
        var tag = ByteReader(try store.read(0, 10))
        if tag.take(3) == Array("ID3".utf8) {
            let version = tag.byte()
            tag.at = 5
            let flags = tag.byte(), length = tag.take(4).reduce(0) { $0 << 7 | Int64($1 & 0x7f) }
            info = names(try read(10, length), version)
            start = 10 + length + (flags & 0x10 != 0 ? 10 : 0)
        }
        // The first packets are where nothing else could look like them.
        guard let first = try PacketHead(store.read(start, 7), isTransport: isTransport), first.size > 0 else { return nil }
        let end = start + Int64(first.size)
        guard try end >= size || PacketHead(store.read(end, 7), isTransport: isTransport)?.isLike(first.format) == true else { return nil }
        let kinds = [1: "MPG1", 2: "MPG2", 3: "MPG3"]
        var contents = FileContents(code(isTransport ? "adts" : kinds[first.layer]!), first.format)
        contents.info = info
        contents.dataOffset = start
        if isTransport { contents.cookie = CodecSettings.descriptor(CodecSettings.aac(sampleRate: first.format.sampleRate, channels: Int(first.format.channels)), bitRate: 0) }
        if isStream { return contents }
        // A window over the file, so that the heads aren't read one at a time.
        var at = start, window: [UInt8] = [], windowStart: Int64 = 0
        while at + 4 <= size {
            if at < windowStart || at + 7 > windowStart + Int64(window.count) { (window, windowStart) = (try store.read(at, 1 << 18), at) }
            let place = Int(at - windowStart)
            guard let head = PacketHead(Array(window[place..<min(window.count, place + 7)]), isTransport: isTransport), head.isLike(first.format), at + Int64(head.size) <= size else { break }
            contents.packets.append(.init(offset: at - start + Int64(head.skipped), size: UInt32(head.size - head.skipped)))
            at += Int64(head.size)
        }
        contents.dataSize = at - start
        return contents
    }
    /// The texts in a tag of ID3 (https://id3.org/id3v2.3.0 and later).
    private func names(_ bytes: [UInt8], _ version: Int) -> [String: String] {
        var reader = ByteReader(bytes), out: [String: String] = [:]
        guard version >= 3 else { return out }
        while reader.left > 10 {
            let id = reader.code(), raw = reader.take(4)
            let length = raw.reduce(0) { version >= 4 ? $0 << 7 | Int($1 & 0x7f) : $0 << 8 | Int($1) }
            reader.at += 2
            guard length > 0, length <= reader.left else { break }
            var body = ByteReader(reader.take(length))
            guard let key = FileWriter.names.id3.first(where: { $0.0 == id })?.1 else { continue }
            let encoding = body.byte()
            if id == "COMM" { body.at += 3 }
            var parts = pieces(body.take(body.left), encoding)
            if id == "COMM", parts.count > 1 { parts.removeFirst() }
            if let text = parts.first, !text.isEmpty { out[key] = text }
        }
        return out
    }
    /// Texts that end with a zero, in one of the four ways a tag can have them.
    private func pieces(_ bytes: [UInt8], _ encoding: Int) -> [String] {
        guard encoding == 1 || encoding == 2 else {
            return bytes.split(separator: 0, omittingEmptySubsequences: false).map { encoding == 3 ? String(decoding: $0, as: UTF8.self) : String(String.UnicodeScalarView($0.map { UnicodeScalar($0) })) }
        }
        var isBig = encoding == 2, units: [UInt16] = [], out: [String] = []
        for index in stride(from: 0, to: bytes.count - 1, by: 2) {
            let unit = isBig ? UInt16(bytes[index]) << 8 | UInt16(bytes[index + 1]) : UInt16(bytes[index + 1]) << 8 | UInt16(bytes[index])
            if unit == 0xfffe { isBig.toggle() } else if unit == 0 {
                out.append(String(decoding: units, as: UTF16.self))
                units = []
            } else if unit != 0xfeff { units.append(unit) }
        }
        return out + [String(decoding: units, as: UTF16.self)]
    }
}

/// What the first bytes of a packet say: a head of AAC (ISO/IEC 13818-7) or of MPEG audio (ISO/IEC 11172-3 and 13818-3).
struct PacketHead {
    let format: StreamFormat, size: Int, skipped: Int, layer: Int

    init?(_ bytes: [UInt8], isTransport: Bool) {
        guard bytes.count >= 4, bytes[0] == 0xff else { return nil }
        let bits = bytes.prefix(4).reduce(UInt32(0)) { $0 << 8 | UInt32($1) }
        if isTransport {
            guard bytes.count >= 7, bytes[1] & 0xf6 == 0xf0 else { return nil }
            let index = Int(bits >> 10 & 15), channels = Int(bits >> 6 & 7)
            guard index < CodecSettings.rates.count else { return nil }
            size = Int(bytes[3] & 3) << 11 | Int(bytes[4]) << 3 | Int(bytes[5] >> 5)
            (skipped, layer) = (bytes[1] & 1 == 1 ? 7 : 9, 0)
            guard size > skipped else { return nil }
            format = StreamFormat(CodecSettings.rates[index], code("aac "), framesPerPacket: 1024, channels: channels == 7 ? 8 : UInt32(max(1, channels)))
            return
        }
        let version = Int(bits >> 19 & 3), layer = 4 - Int(bits >> 17 & 3), rateIndex = Int(bits >> 12 & 15), sampleIndex = Int(bits >> 10 & 3)
        guard bits >> 21 == 0x7ff, version != 1, layer < 4, rateIndex > 0, rateIndex < 15, sampleIndex < 3 else { return nil }
        let isFirst = version == 3
        let tables: [[Int]] = [
            [32, 64, 96, 128, 160, 192, 224, 256, 288, 320, 352, 384, 416, 448], [32, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 384],
            [32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320], [32, 48, 56, 64, 80, 96, 112, 128, 144, 160, 176, 192, 224, 256],
            [8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
        ]
        let kilobits = tables[isFirst ? layer - 1 : layer == 1 ? 3 : 4][rateIndex - 1]
        let rate = [44100, 48000, 32000][sampleIndex] / (isFirst ? 1 : version == 2 ? 2 : 4), padding = Int(bits >> 9 & 1)
        let frames = layer == 1 ? 384 : layer == 3 && !isFirst ? 576 : 1152
        size = layer == 1 ? (12000 * kilobits / rate + padding) * 4 : frames / 8 * 1000 * kilobits / rate + padding
        (skipped, self.layer) = (0, layer)
        format = StreamFormat(Double(rate), code(".mp\(layer)"), framesPerPacket: UInt32(frames), channels: bits >> 6 & 3 == 3 ? 1 : 2)
    }
    /// Whether a packet can be of the same stream.
    func isLike(_ other: StreamFormat) -> Bool { format.sampleRate == other.sampleRate && format.formatID == other.formatID }
}
