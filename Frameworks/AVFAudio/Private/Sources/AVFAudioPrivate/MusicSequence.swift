import Foundation

/// Something that happens at a beat of a track.
public enum MusicEvent: Equatable, Sendable {
    case note(channel: UInt32, key: UInt32, velocity: UInt32, release: UInt32, duration: Double)
    case controller(channel: UInt32, type: Int, value: UInt32)
    case keyPressure(channel: UInt32, key: UInt32, pressure: UInt32)
    case program(channel: UInt32, number: UInt32)
    case pressure(channel: UInt32, pressure: UInt32)
    case pitchBend(channel: UInt32, value: UInt32)
    case systemExclusive([UInt8])
    case meta(type: Int, data: [UInt8])
    case user([UInt8])
    case extendedNote(note: Float, velocity: Float, instrument: UInt32, group: UInt32, duration: Double)
    case parameter(id: UInt32, scope: UInt32, element: UInt32, value: Float)
    case preset(scope: UInt32, element: UInt32, dictionary: Data)
    case tempo(Double)

    public var duration: Double {
        switch self {
        case .note(_, _, _, _, let duration), .extendedNote(_, _, _, _, let duration): duration
        default: 0
        }
    }
    /// Whether it belongs on the track with the tempo.
    public var isTempo: Bool {
        switch self {
        case .tempo: true
        case .meta(let type, _): type == 0x51
        default: false
        }
    }
}

/// A part of a track, in beats.
public struct BeatRange: Equatable, Sendable {
    public var start: Double, length: Double
    public init(start: Double, length: Double) { (self.start, self.length) = (start, length) }
    var end: Double { start + length }
    func contains(_ beat: Double) -> Bool { beat >= start && beat < end }
}

/// Events in the order of their beats.
public final class MusicTrack {
    public struct Entry: Equatable, Sendable {
        public var beat: Double, event: MusicEvent
        public init(beat: Double, event: MusicEvent) { (self.beat, self.event) = (beat, event) }
    }
    public fileprivate(set) var entries: [Entry] = []
    public let isTempoTrack: Bool
    public var offset = 0.0, isLooping = false, loops = -1, isMuted = false, isSoloed = false
    private var chosenLength = 0.0, chosenLoop: BeatRange?

    public init(isTempoTrack: Bool = false) { self.isTempoTrack = isTempoTrack }

    /// Where the last event ends. The tempo has no length.
    private var end: Double { isTempoTrack ? 0 : entries.map { $0.beat + $0.event.duration }.max() ?? 0 }
    /// A track is never shorter than what is on it.
    public var length: Double {
        get { max(chosenLength, end) }
        set { chosenLength = max(0, newValue) }
    }
    public var loopRange: BeatRange {
        get { chosenLoop ?? BeatRange(start: 0, length: 0) }
        set { chosenLoop = newValue }
    }

    /// False if the event belongs on another kind of track.
    @discardableResult public func add(_ event: MusicEvent, at beat: Double) -> Bool {
        guard isTempoTrack || !event.isTempo else { return false }
        entries.insert(Entry(beat: beat, event: event), at: entries.firstIndex { $0.beat > beat } ?? entries.count)
        return true
    }
    private func sort() {
        entries = entries.enumerated().sorted { ($0.element.beat, $0.offset) < ($1.element.beat, $1.offset) }.map(\.element)
    }
    public func move(_ range: BeatRange, by beats: Double) {
        for index in entries.indices where range.contains(entries[index].beat) { entries[index].beat = max(0, entries[index].beat + beats) }
        sort()
    }
    public func clear(_ range: BeatRange) { entries.removeAll { range.contains($0.beat) } }
    /// Takes events out and closes the gap.
    public func cut(_ range: BeatRange) {
        clear(range)
        for index in entries.indices where entries[index].beat >= range.end { entries[index].beat -= range.length }
    }
    /// Copies events from a track, over the ones here or after making room for them.
    public func copy(_ range: BeatRange, from other: MusicTrack, to beat: Double, isInserted: Bool) {
        let copied = other.entries.filter { range.contains($0.beat) && (isTempoTrack || !$0.event.isTempo) }
        if isInserted {
            for index in entries.indices where entries[index].beat >= beat { entries[index].beat += range.length }
        }
        entries += copied.map { Entry(beat: $0.beat - range.start + beat, event: $0.event) }
        sort()
    }
    /// Goes through some events. Each may be changed, moved or, by returning nil, taken out.
    public func visit(_ range: BeatRange, _ body: (Entry) -> Entry?) {
        let chosen = entries.filter { range.contains($0.beat) }
        guard !chosen.isEmpty else { return }
        let kept = entries.filter { !range.contains($0.beat) }
        entries = kept + chosen.compactMap(body)
        sort()
    }
}

/// How fast the beats go by.
public struct TempoMap: Equatable, Sendable {
    /// Where the tempo changes, when that is in seconds, and the beats in a minute from there on.
    private var changes: [(beat: Double, seconds: Double, tempo: Double)] = [(0, 0, 120)]
    public static func == (a: TempoMap, b: TempoMap) -> Bool { a.changes.elementsEqual(b.changes) { $0 == $1 } }

    public init(_ track: MusicTrack) {
        for entry in track.entries {
            let tempo: Double
            switch entry.event {
            case .tempo(let value): tempo = value
            case .meta(0x51, let data) where data.count >= 3: tempo = 60_000_000 / Double(Int(data[0]) << 16 | Int(data[1]) << 8 | Int(data[2]))
            default: continue
            }
            guard tempo > 0, tempo.isFinite else { continue }
            let at = seconds(entry.beat)
            if changes.last!.beat == entry.beat { changes.removeLast() }
            changes.append((entry.beat, at, tempo))
        }
    }
    public var firstTempo: Double { changes[0].tempo }
    public func seconds(_ beats: Double) -> Double {
        let change = changes.last { $0.beat <= beats } ?? changes[0]
        return change.seconds + (beats - change.beat) * 60 / change.tempo
    }
    public func beats(_ seconds: Double) -> Double {
        let change = changes.last { $0.seconds <= seconds } ?? changes[0]
        return change.beat + (seconds - change.seconds) * change.tempo / 60
    }
}

/// Tracks that are played together, and one with their tempo.
public final class MusicSequence {
    public private(set) var tracks: [MusicTrack] = [], tempoTrack = MusicTrack(isTempoTrack: true)
    /// How many steps a beat has in a file.
    public private(set) var resolution = 480

    public init() {}
    public var tempo: TempoMap { TempoMap(tempoTrack) }
    public var length: Double { tracks.map { $0.offset + $0.length }.max() ?? 0 }

    public func addTrack() -> MusicTrack {
        tracks.append(MusicTrack())
        return tracks.last!
    }
    public func remove(_ track: MusicTrack) -> Bool {
        guard let index = tracks.firstIndex(where: { $0 === track }) else { return false }
        tracks.remove(at: index)
        return true
    }
    /// Turns the events round: what ended the sequence starts it.
    public func reverse() {
        let end = length
        for track in tracks {
            track.entries = track.entries.reversed().map { MusicTrack.Entry(beat: max(0, end - $0.beat - $0.event.duration), event: $0.event) }
            track.visit(BeatRange(start: 0, length: 0)) { $0 }
        }
    }
    /// What a file says of itself: the tempo, the time signature and the names.
    public var information: [(key: String, value: Any)] {
        var out: [(String, Any)] = [("tempo", tempo.firstTempo)]
        var seen = Set<String>()
        for entry in tempoTrack.entries + tracks.flatMap(\.entries) {
            guard case .meta(let type, let data) = entry.event else { continue }
            let text = String(decoding: data, as: UTF8.self)
            let found: (String, String)? = switch type {
            case 0x58 where data.count >= 2: ("time signature", "\(data[0])/\(1 << min(Int(data[1]), 16))")
            case 2: ("copyright", text)
            case 3: ("title", text)
            default: nil
            }
            if let found, seen.insert(found.0).inserted { out.append(found) }
        }
        return out
    }

    // MARK: Standard MIDI files

    /// Puts what a file has in place of what is here. False if it isn't a MIDI file.
    public func load(_ data: Data, channelsToTracks: Bool = false) -> Bool {
        let file = Bytes(data)
        guard file.code(0) == "MThd", file.big32(4) >= 6 else { return false }
        let division = file.big16(12)
        // Steps of a second instead of a beat: one beat is half a second then.
        let perBeat = division & 0x8000 == 0 ? Int(division) : (256 - Int(division >> 8)) * Int(division & 0xff) / 2
        guard perBeat > 0 else { return false }
        var at = 8 + Int(file.big32(4)), read: [MusicTrack] = []
        let tempo = MusicTrack(isTempoTrack: true)
        while at + 8 <= file.count {
            let size = Int(file.big32(at + 4)), end = min(at + 8 + size, file.count)
            if file.code(at) == "MTrk" { read.append(Self.track(file, from: at + 8, to: end, perBeat: Double(perBeat), tempo: tempo)) }
            at += 8 + size
        }
        // The first track of most files has only the tempo.
        read.removeAll { $0.entries.isEmpty }
        if channelsToTracks {
            var byChannel: [Int: MusicTrack] = [:]
            for entry in read.flatMap(\.entries) {
                let channel: UInt32 = switch entry.event {
                case .note(let channel, _, _, _, _), .controller(let channel, _, _), .keyPressure(let channel, _, _), .program(let channel, _), .pressure(let channel, _), .pitchBend(let channel, _): channel
                default: 16
                }
                if byChannel[Int(channel)] == nil { byChannel[Int(channel)] = MusicTrack() }
                byChannel[Int(channel)]!.add(entry.event, at: entry.beat)
            }
            read = byChannel.sorted { $0.key < $1.key }.map(\.value)
        }
        // What a file holds is ready to be repeated as a whole.
        for track in read { track.loopRange = BeatRange(start: 0, length: track.length) }
        (tracks, tempoTrack, resolution) = (read, tempo, perBeat)
        return true
    }

    private static func track(_ file: Bytes, from start: Int, to end: Int, perBeat: Double, tempo: MusicTrack) -> MusicTrack {
        let track = MusicTrack()
        var at = start, tick = 0, status: UInt32 = 0
        var open: [(index: Int, channel: UInt32, key: UInt32)] = []
        func number() -> Int {
            var value = 0
            for _ in 0..<4 where at < end {
                let byte = file.byte(at)
                at += 1
                value = value << 7 | Int(byte & 127)
                if byte & 128 == 0 { break }
            }
            return value
        }
        func bytes(_ count: Int) -> [UInt8] {
            let stop = min(end, at + count)
            defer { at = stop }
            return (at..<max(at, stop)).map { UInt8(file.byte($0)) }
        }
        while at < end {
            tick += number()
            let beat = Double(tick) / perBeat
            if file.byte(at) & 128 != 0 {
                status = file.byte(at)
                at += 1
            }
            let channel = status & 15
            func add(_ event: MusicEvent) { track.entries.append(.init(beat: beat, event: event)) }
            switch status >> 4 {
            case 8, 9:
                let data = bytes(2).map(UInt32.init)
                guard data.count == 2 else { return track }
                if status >> 4 == 9, data[1] > 0 {
                    open.append((track.entries.count, channel, data[0]))
                    add(.note(channel: channel, key: data[0], velocity: data[1], release: 64, duration: 0))
                } else if let index = open.firstIndex(where: { $0.channel == channel && $0.key == data[0] }) {
                    let place = open.remove(at: index).index, from = track.entries[place].beat
                    if case .note(let channel, let key, let velocity, _, _) = track.entries[place].event {
                        track.entries[place].event = .note(channel: channel, key: key, velocity: velocity, release: status >> 4 == 9 ? 64 : data[1], duration: beat - from)
                    }
                }
            case 10:
                let data = bytes(2).map(UInt32.init)
                if data.count == 2 { add(.keyPressure(channel: channel, key: data[0], pressure: data[1])) }
            case 11:
                let data = bytes(2).map(UInt32.init)
                if data.count == 2 { add(.controller(channel: channel, type: Int(data[0]), value: data[1])) }
            case 12: if let number = bytes(1).first { add(.program(channel: channel, number: UInt32(number))) }
            case 13: if let value = bytes(1).first { add(.pressure(channel: channel, pressure: UInt32(value))) }
            case 14:
                let data = bytes(2).map(UInt32.init)
                if data.count == 2 { add(.pitchBend(channel: channel, value: data[1] << 7 | data[0])) }
            case 15 where status == 0xff:
                let type = Int(file.byte(at))
                at += 1
                let data = bytes(number())
                if type == 0x2f { return track }
                if type == 0x51, data.count >= 3 {
                    tempo.add(.tempo(60_000_000 / Double(Int(data[0]) << 16 | Int(data[1]) << 8 | Int(data[2]))), at: beat)
                } else if type == 0x58 || type == 0x54 {
                    tempo.add(.meta(type: type, data: data), at: beat)
                } else {
                    add(.meta(type: type, data: data))
                }
            case 15 where status == 0xf0 || status == 0xf7:
                add(.systemExclusive((status == 0xf0 ? [0xf0] : []) + bytes(number())))
            default: return track
            }
        }
        return track
    }

    /// A MIDI file of the sequence. What only programs can read, such as notes between the keys, has no place in one.
    public func file(resolution chosen: Int = 0) -> Data {
        let perBeat = chosen > 0 ? min(chosen, 0x7fff) : resolution
        func big(_ value: Int, _ count: Int) -> [UInt8] { (0..<count).map { UInt8(truncatingIfNeeded: value >> (8 * (count - 1 - $0))) } }
        func variable(_ value: Int) -> [UInt8] {
            var out = [UInt8(value & 127)], rest = value >> 7
            while rest > 0 {
                out.insert(UInt8(rest & 127) | 128, at: 0)
                rest >>= 7
            }
            return out
        }
        func chunk(_ track: MusicTrack) -> [UInt8] {
            var pieces: [(tick: Int, order: Int, bytes: [UInt8])] = []
            for entry in track.entries {
                let tick = Int((entry.beat * Double(perBeat)).rounded())
                func add(_ bytes: [UInt8]) { pieces.append((tick, 1, bytes)) }
                func low(_ value: UInt32) -> UInt8 { UInt8(value & 127) }
                switch entry.event {
                case .note(let channel, let key, let velocity, let release, let duration):
                    add([0x90 | UInt8(channel & 15), low(key), low(velocity)])
                    // A note ends before what comes at the same time.
                    pieces.append((tick + max(1, Int((duration * Double(perBeat)).rounded())), 0, [0x80 | UInt8(channel & 15), low(key), low(release)]))
                case .controller(let channel, let type, let value): add([0xb0 | UInt8(channel & 15), UInt8(type & 127), low(value)])
                case .keyPressure(let channel, let key, let pressure): add([0xa0 | UInt8(channel & 15), low(key), low(pressure)])
                case .program(let channel, let number): add([0xc0 | UInt8(channel & 15), low(number)])
                case .pressure(let channel, let pressure): add([0xd0 | UInt8(channel & 15), low(pressure)])
                case .pitchBend(let channel, let value): add([0xe0 | UInt8(channel & 15), low(value), low(value >> 7)])
                case .systemExclusive(let data): add(data.first == 0xf0 ? [0xf0] + variable(data.count - 1) + data.dropFirst() : [0xf7] + variable(data.count) + data)
                case .meta(let type, let data): add([0xff, UInt8(type & 127)] + variable(data.count) + data)
                case .tempo(let tempo): add([0xff, 0x51, 3] + big(min(Int((60_000_000 / tempo).rounded()), 0xffffff), 3))
                case .user, .extendedNote, .parameter, .preset: break
                }
            }
            var out: [UInt8] = [], tick = 0
            for (_, piece) in pieces.enumerated().sorted(by: { ($0.element.tick, $0.element.order, $0.offset) < ($1.element.tick, $1.element.order, $1.offset) }) {
                out += variable(piece.tick - tick) + piece.bytes
                tick = piece.tick
            }
            out += [0, 0xff, 0x2f, 0]
            return Array("MTrk".utf8) + big(out.count, 4) + out
        }
        let all = [tempoTrack] + tracks
        return Data(Array("MThd".utf8) + big(6, 4) + big(1, 2) + big(all.count, 2) + big(perBeat, 2) + all.flatMap(chunk))
    }
}

/// Goes through a sequence as time goes by.
public final class SequencePlayer {
    public let sequence: MusicSequence
    public private(set) var isPlaying = false
    /// Where it is, in beats, and how fast that goes.
    public var position = 0.0 { didSet { if isEnding == false { ending = [] } } }
    public var rate = 1.0
    private var isEnding = false
    /// Notes that sound: which track they are of, and the beat at which they end.
    private var ending: [(track: Int, beat: Double, off: InstrumentMessage)] = []

    public init(_ sequence: MusicSequence) { self.sequence = sequence }
    public func start() { isPlaying = true }
    /// Stops where it is. Notes that still sound end.
    public func stop(_ send: (Int, InstrumentMessage) -> Void = { _, _ in }) {
        isPlaying = false
        for note in ending { send(note.track, note.off) }
        ending = []
    }

    /// Moves on by some seconds, and hands out what happens in them: the track, the event, and how many seconds in it is.
    public func advance(_ seconds: Double, event: (Int, MusicEvent, Double, Double) -> Void, end: (Int, InstrumentMessage, Double) -> Void) {
        guard isPlaying else { return }
        let tempo = sequence.tempo, from = position, start = tempo.seconds(from), to = tempo.beats(start + seconds * rate)
        func delay(_ beat: Double) -> Double { max(0, (tempo.seconds(beat) - start) / max(rate, 1e-6)) }
        let isSolo = sequence.tracks.contains { $0.isSoloed }
        for (index, track) in sequence.tracks.enumerated() where !track.isMuted && (!isSolo || track.isSoloed) {
            for entry in Self.events(track, from: from, to: to) {
                event(index, entry.event, delay(entry.beat), entry.beat)
                switch entry.event {
                case .note(let channel, let key, _, _, let duration): ending.append((index, entry.beat + duration, .noteOff(note: Float(key), channel: Int(channel))))
                case .extendedNote(let note, _, _, let group, let duration): ending.append((index, entry.beat + duration, .noteOff(note: note, channel: Int(group & 15))))
                default: break
                }
            }
        }
        for note in ending where note.beat < to { end(note.track, note.off, delay(note.beat)) }
        ending.removeAll { $0.beat < to }
        isEnding = true
        position = to
        isEnding = false
    }

    /// The events of a track between two beats of the sequence, with its offset and its loop.
    static func events(_ track: MusicTrack, from: Double, to: Double) -> [MusicTrack.Entry] {
        let (start, end) = (from - track.offset, to - track.offset)
        guard track.isLooping, track.loopRange.length > 0 else {
            return track.entries.filter { $0.beat >= start && $0.beat < end }.map { .init(beat: $0.beat + track.offset, event: $0.event) }
        }
        let loop = track.loopRange
        var out: [MusicTrack.Entry] = []
        // What is before the loop is heard once.
        for entry in track.entries {
            if entry.beat < loop.start {
                if entry.beat >= start, entry.beat < end { out.append(entry) }
            } else if entry.beat < loop.end {
                let first = max(0, Int(((start - entry.beat) / loop.length).rounded(.up))), most = track.loops < 0 ? Int.max : track.loops
                var pass = first
                while pass < most, entry.beat + Double(pass) * loop.length < end {
                    out.append(.init(beat: entry.beat + Double(pass) * loop.length, event: entry.event))
                    pass += 1
                }
            }
        }
        return out.sorted { $0.beat < $1.beat }.map { .init(beat: $0.beat + track.offset, event: $0.event) }
    }
}
