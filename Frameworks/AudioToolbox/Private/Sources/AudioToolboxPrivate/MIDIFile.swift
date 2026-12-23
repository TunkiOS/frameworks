/// Compositions as files that other programs read, too.
public enum MIDIFile {
    public static let notAFile = AudioError(-10870)
    private struct Reader {
        let bytes: [UInt8]
        var at: Int, end: Int
        var isAtEnd: Bool { at >= end }
        mutating func byte() -> UInt8 {
            guard !isAtEnd else { return 0 }
            at += 1
            return bytes[at - 1]
        }
        mutating func some(_ count: Int) -> [UInt8] {
            let stop = min(end, at + max(0, count))
            defer { at = stop }
            return Array(bytes[at..<stop])
        }
        /// A number of seven bits from each byte, up to one without the eighth.
        mutating func number() -> Int {
            var out = 0
            for _ in 0..<4 {
                let next = byte()
                out = out << 7 | Int(next & 127)
                if next < 128 { break }
            }
            return out
        }
        mutating func big(_ count: Int) -> Int { some(count).reduce(0) { $0 << 8 | Int($1) } }
    }

    /// Adds the tracks of a file to a composition. They can be sorted by the channels of their events instead.
    public static func read(_ bytes: [UInt8], into piece: Composition, sortsChannels: Bool = false) throws {
        var file = Reader(bytes: bytes, at: 0, end: bytes.count)
        guard file.some(4) == Array("MThd".utf8) else { throw notAFile }
        let headLength = file.big(4), start = file.at
        guard headLength >= 6 else { throw notAFile }
        _ = file.big(4)
        let division = file.big(2)
        // Parts of a second instead of a beat: one beat is half a second then.
        let perBeat = division < 0x8000 ? division : (256 - division >> 8) * (division & 255) / 2
        guard perBeat > 0 else { throw notAFile }
        piece.resolution = perBeat
        if division >= 0x8000, piece.tempoTrack.entries.isEmpty { try piece.setKind(Composition.Kind.seconds.rawValue) }
        file.at = min(bytes.count, start + headLength)
        var found: [(events: [TrackEvent], length: Double)] = []
        while file.end - file.at >= 8 {
            let name = file.some(4), size = file.big(4)
            var part = Reader(bytes: bytes, at: file.at, end: min(bytes.count, file.at + size))
            file.at = part.end
            guard name == Array("MTrk".utf8) else { continue }
            let track = events(&part, Double(perBeat))
            for event in track.events where event.isForAll { try piece.tempoTrack.add(event) }
            found.append((track.events.filter { !$0.isForAll }, track.length))
        }
        // The first track of most files has only the tempo.
        if found.count > 1, found[0].events.allSatisfy({ $0.meta != nil }) {
            for event in found.removeFirst().events { try piece.tempoTrack.add(event) }
        }
        if sortsChannels {
            var channels: [Int: [TrackEvent]] = [:]
            for event in found.flatMap(\.events) {
                let channel = event.type == TrackEvent.Kind.note || event.type == TrackEvent.Kind.channel ? Int(event.bytes[0] & 15) : 16
                channels[channel, default: []].append(event)
            }
            let length = found.map(\.length).max() ?? 0
            found = channels.sorted { $0.key < $1.key }.map { ($0.value, length) }
        }
        for part in found {
            let track = piece.addTrack()
            for event in part.events { try track.add(event) }
            track.length = part.length
        }
    }
    private static func events(_ part: inout Reader, _ perBeat: Double) -> (events: [TrackEvent], length: Double) {
        var out: [TrackEvent] = [], open: [(index: Int, channel: UInt8, key: UInt8)] = [], tick = 0, status: UInt8 = 0
        while !part.isAtEnd {
            tick += part.number()
            let beat = Double(tick) / perBeat
            guard !part.isAtEnd else { break }
            // A status that is the same as before may be left out.
            if part.bytes[part.at] >= 128 { status = part.byte() }
            let channel = status & 15
            switch status >> 4 {
            case 8, 9:
                let key = part.byte(), velocity = part.byte()
                if status >> 4 == 9, velocity > 0 {
                    open.append((out.count, channel, key))
                    out.append(.note(beat, channel: channel, key: key, velocity: velocity, duration: 0))
                } else if let index = open.firstIndex(where: { $0.channel == channel && $0.key == key }) {
                    let place = open.remove(at: index).index, note = out[place]
                    out[place] = .note(note.beat, channel: channel, key: key, velocity: note.bytes[2], release: status >> 4 == 8 ? velocity : 0, duration: Float(beat - note.beat))
                }
            case 10, 11, 14:
                let first = part.byte()
                out.append(.channel(beat, status, first, part.byte()))
            case 12, 13: out.append(.channel(beat, status, part.byte()))
            case 15 where status == 0xff:
                let type = part.byte(), data = part.some(part.number())
                if type == 0x2f { return (out, beat) }
                if type == 0x51, data.count >= 3 {
                    out.append(.tempo(beat, 60_000_000 / Double(max(1, data.prefix(3).reduce(0) { $0 << 8 | Int($1) }))))
                } else { out.append(.meta(beat, type, data)) }
            case 15 where status == 0xf0 || status == 0xf7: out.append(.raw(beat, (status == 0xf0 ? [0xf0] : []) + part.some(part.number())))
            default: return (out, beat)
            }
        }
        return (out, Double(tick) / perBeat)
    }

    /// A file with every track, the one with the tempo first. What only programs understand has no place in it.
    ///
    /// The resolution is steps of a beat. For a piece that counts seconds it's below zero: the frames of a second above the parts of a frame.
    public static func write(_ piece: Composition, resolution: Int = 0) throws -> [UInt8] {
        let countsBeats = piece.kind == Composition.Kind.beats.rawValue
        guard resolution < 0 ? piece.kind == Composition.Kind.seconds.rawValue : countsBeats else { throw AudioError(-10846) }
        let division = resolution == 0 ? piece.resolution : resolution
        // A beat is half a second where seconds are counted.
        let perBeat = resolution < 0 ? -(resolution >> 8) * (resolution & 255) / 2 : division
        guard perBeat > 0 else { throw AudioError.parameter }
        func big(_ value: Int, _ count: Int) -> [UInt8] { (0..<count).map { UInt8(truncatingIfNeeded: value >> (8 * (count - 1 - $0))) } }
        func number(_ value: Int) -> [UInt8] {
            let groups = stride(from: 21, through: 0, by: -7).map { UInt8(value >> $0 & 127) }, first = groups.firstIndex { $0 != 0 } ?? 3
            return groups[first...].enumerated().map { $0.offset + first < 3 ? $0.element | 128 : $0.element }
        }
        func tick(_ beat: Double) -> Int { max(0, Int((min(beat, 1e6) * Double(perBeat)).rounded())) }
        func chunk(_ track: EventTrack) -> [UInt8] {
            var pieces: [(tick: Int, order: Int, bytes: [UInt8])] = []
            for event in track.entries {
                let at = tick(event.beat), bytes = event.bytes
                switch event.type {
                case TrackEvent.Kind.note where !track.isTempoTrack:
                    pieces.append((at, 1, [0x90 | bytes[0] & 15, bytes[1] & 127, bytes[2] & 127]))
                    // A note ends before what comes at the same time.
                    pieces.append((max(at + 1, tick(event.beat + event.duration)), 0, [0x80 | bytes[0] & 15, bytes[1] & 127, bytes[3] & 127]))
                case TrackEvent.Kind.channel where bytes[0] >= 0x80 && bytes[0] < 0xf0:
                    pieces.append((at, 1, [bytes[0], bytes[1] & 127] + (bytes[0] >> 4 == 12 || bytes[0] >> 4 == 13 ? [] : [bytes[2] & 127])))
                case TrackEvent.Kind.raw:
                    let data = Array(bytes.dropFirst(4))
                    pieces.append((at, 1, data.first == 0xf0 ? [0xf0] + number(data.count - 1) + data.dropFirst() : [0xf7] + number(data.count) + data))
                case TrackEvent.Kind.meta: if let meta = event.meta { pieces.append((at, 1, [0xff, meta.type & 127] + number(meta.data.count) + meta.data)) }
                case TrackEvent.Kind.tempo: if let tempo = event.tempo { pieces.append((at, 1, [0xff, 0x51, 3] + big(min(Int(60_000_000 / max(tempo, 1)), 0xffffff), 3))) }
                default: break
                }
            }
            var out: [UInt8] = [], last = 0
            for (_, piece) in pieces.enumerated().sorted(by: { ($0.element.tick, $0.element.order, $0.offset) < ($1.element.tick, $1.element.order, $1.offset) }) {
                out += number(piece.tick - last) + piece.bytes
                last = piece.tick
            }
            out += number(max(0, tick(track.length) - last)) + [0xff, 0x2f, 0]
            return Array("MTrk".utf8) + big(out.count, 4) + out
        }
        let tracks = [piece.tempoTrack] + piece.tracks
        return Array("MThd".utf8) + big(6, 4) + big(1, 2) + big(tracks.count, 2) + big(division, 2) + tracks.flatMap(chunk)
    }
}
