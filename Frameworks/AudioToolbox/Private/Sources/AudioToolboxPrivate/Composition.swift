/// The value of some type at a place in bytes. Zeros stand for what isn't there.
func value<Value: BitwiseCopyable>(_ bytes: [UInt8], at offset: Int, as _: Value.Type = Value.self) -> Value {
    let size = MemoryLayout<Value>.size, there = bytes.dropFirst(offset).prefix(size)
    return (Array(there) + [UInt8](repeating: 0, count: size - there.count)).withUnsafeBytes { $0.loadUnaligned(as: Value.self) }
}
private func rawBytes<Value: BitwiseCopyable>(_ value: Value) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }

/// Something that happens at a beat of a track. What it is made of is kept the way that C has it, so that it comes back as it was given.
public struct TrackEvent {
    public enum Kind { public static let extendedNote: UInt32 = 1, control: UInt32 = 2, tempo: UInt32 = 3, user: UInt32 = 4, meta: UInt32 = 5, note: UInt32 = 6, channel: UInt32 = 7, raw: UInt32 = 8, parameter: UInt32 = 9, preset: UInt32 = 10 }
    public var beat: Double, type: UInt32, bytes: [UInt8]
    /// What the bytes only point to.
    public var attachment: AnyObject?
    public init(_ beat: Double, _ type: UInt32, _ bytes: [UInt8], attachment: AnyObject? = nil) { (self.beat, self.type, self.bytes, self.attachment) = (beat, type, bytes, attachment) }

    public static func note(_ beat: Double, channel: UInt8, key: UInt8, velocity: UInt8, release: UInt8 = 0, duration: Float) -> TrackEvent {
        TrackEvent(beat, Kind.note, [channel, key, velocity, release] + rawBytes(duration))
    }
    public static func tempo(_ beat: Double, _ tempo: Double) -> TrackEvent { TrackEvent(beat, Kind.tempo, rawBytes(tempo)) }
    public static func meta(_ beat: Double, _ type: UInt8, _ data: [UInt8]) -> TrackEvent { TrackEvent(beat, Kind.meta, [type, 0, 0, 0] + rawBytes(UInt32(data.count)) + data) }
    public static func raw(_ beat: Double, _ data: [UInt8]) -> TrackEvent { TrackEvent(beat, Kind.raw, rawBytes(UInt32(data.count)) + data) }
    public static func channel(_ beat: Double, _ status: UInt8, _ first: UInt8, _ second: UInt8 = 0) -> TrackEvent { TrackEvent(beat, Kind.channel, [status, first, second, 0]) }

    /// How many beats it lasts.
    public var duration: Double {
        switch type {
        case Kind.note: Double(value(bytes, at: 4, as: Float.self))
        case Kind.extendedNote: Double(value(bytes, at: 8, as: Float.self))
        default: 0
        }
    }
    /// The tempo that it sets. Nil if it doesn't.
    public var tempo: Double? {
        guard type == Kind.tempo else { return nil }
        let tempo: Double = value(bytes, at: 0)
        return tempo > 0 && tempo.isFinite ? tempo : nil
    }
    /// The type and the data of what a file says of itself.
    public var meta: (type: UInt8, data: [UInt8])? { type == Kind.meta && bytes.count >= 8 ? (bytes[0], Array(bytes[8...])) : nil }
    /// Whether it's about the whole: that belongs on the track with the tempo.
    var isForAll: Bool { type == Kind.tempo || (meta.map { [0x51, 0x54, 0x58].contains($0.type) } ?? false) }
}

/// Events in the order of their beats.
public final class EventTrack {
    public private(set) var entries: [TrackEvent] = []
    private var chosenLength = 0.0
    public let isTempoTrack: Bool
    public var offset = 0.0, isMuted = false, isSoloed = false, automates: UInt32 = 0
    /// How long the part at its end is that is repeated, and how often it is heard. Nothing is repeated without a length, and it has no end at zero.
    public var loop = (duration: 0.0, count: Int32(1))

    public init(isTempoTrack: Bool = false) { self.isTempoTrack = isTempoTrack }
    /// A track is as long as it was said to be, but not shorter than what is on it. The tempo has no length.
    public var length: Double {
        get { max(chosenLength, isTempoTrack ? 0 : entries.map { $0.beat + $0.duration }.max() ?? 0) }
        set { chosenLength = max(0, newValue) }
    }

    /// Puts an event after those at the same beat, or before them.
    public func add(_ event: TrackEvent, isFirst: Bool = false) throws {
        guard isTempoTrack || !event.isForAll else { throw AudioError(-10855) }
        insert(event, isFirst: isFirst)
    }
    private func insert(_ event: TrackEvent, isFirst: Bool = false) {
        entries.insert(event, at: entries.firstIndex { isFirst ? $0.beat >= event.beat : $0.beat > event.beat } ?? entries.count)
    }
    public func remove(at index: Int) { if entries.indices.contains(index) { entries.remove(at: index) } }
    /// Puts another event in the place of one, or where its beat says.
    public func replace(at index: Int, with event: TrackEvent) throws {
        guard entries.indices.contains(index) else { return }
        guard isTempoTrack || !event.isForAll else { throw AudioError(-10855) }
        if entries[index].beat == event.beat {
            entries[index] = event
        } else {
            entries.remove(at: index)
            insert(event)
        }
    }

    private func check(_ start: Double, _ end: Double) throws { guard start <= end else { throw AudioError.parameter } }
    private func events(_ start: Double, _ end: Double) -> [TrackEvent] { entries.filter { $0.beat >= start && $0.beat < end } }
    private func shift(_ beats: Double, from start: Double, to end: Double = .infinity) {
        let moved = entries.filter { $0.beat >= start && $0.beat < end }
        entries.removeAll { $0.beat >= start && $0.beat < end }
        for var event in moved {
            event.beat += beats
            insert(event)
        }
    }
    public func move(_ start: Double, _ end: Double, by beats: Double) throws {
        try check(start, end)
        shift(beats, from: start, to: end)
    }
    public func clear(_ start: Double, _ end: Double) throws {
        try check(start, end)
        entries.removeAll { $0.beat >= start && $0.beat < end }
    }
    /// Takes events out and closes the gap.
    public func cut(_ start: Double, _ end: Double) throws {
        try clear(start, end)
        shift(start - end, from: end)
    }
    /// Copies events from a track: among those here, or after making room for them.
    public func copy(_ start: Double, _ end: Double, from other: EventTrack, to beat: Double, makesRoom: Bool) throws {
        try check(start, end)
        let copied = other.events(start, end)
        if makesRoom { shift(end - start, from: beat) }
        for var event in copied where isTempoTrack || !event.isForAll {
            event.beat += beat - start
            try add(event, isFirst: true)
        }
    }
    /// Turns the events round, so that the last one comes where the first one was.
    ///
    /// QUIRK: that is reckoned from where the events begin, not from where they end, for each track by itself. Seen in the beats of the events
    /// after MusicSequenceReverse on macOS 27.0. Pinned by testSequences.
    public func reverse() {
        guard let first = entries.first?.beat, let last = entries.last?.beat else { return }
        entries = entries.reversed().map { event in
            var event = event
            event.beat = first + last - event.beat
            return event
        }
    }

    /// What is heard between two beats of the whole, with the offset of the track and its repetitions, and where it is written on the track.
    public func heard(from: Double, to: Double) -> [(beat: Double, event: TrackEvent)] {
        let (from, to) = (from - offset, to - offset), length = length, part = min(loop.duration, length)
        var out: [(Double, TrackEvent)] = []
        for event in entries where event.beat < to {
            let beat = event.beat
            if beat >= from { out.append((beat, event)) }
            guard part > 0, beat >= length - part, beat < length else { continue }
            // The first time counts as one of them.
            var turn = max(1, Int(((from - beat) / part).rounded(.up)))
            while loop.count <= 0 || turn < loop.count, beat + Double(turn) * part < to {
                out.append((beat + Double(turn) * part, event))
                turn += 1
            }
        }
        return out.sorted { $0.0 < $1.0 }.map { ($0.0 + offset, $0.1) }
    }
    /// The beat at which nothing more is heard. Nil if it goes on forever.
    public var end: Double? {
        let part = min(loop.duration, length)
        guard part > 0 else { return offset + length }
        return loop.count <= 0 ? nil : offset + length + Double(loop.count - 1) * part
    }
}

/// How fast the beats go by.
public struct TempoMap: Equatable, Sendable {
    public struct Change: Equatable, Sendable { public var beat: Double, seconds: Double, tempo: Double }
    public private(set) var changes = [Change(beat: 0, seconds: 0, tempo: 120)]
    public init(_ entries: [(beat: Double, tempo: Double)] = []) {
        for entry in entries where entry.tempo > 0 && entry.tempo.isFinite {
            let at = seconds(entry.beat)
            // What is there from the start counts for all that is before it, too.
            if changes.last!.beat == entry.beat { changes.removeLast() }
            changes.append(Change(beat: entry.beat, seconds: at, tempo: entry.tempo))
        }
    }
    private func change(_ isBefore: (Change) -> Bool) -> Change { changes.last(where: isBefore) ?? changes[0] }
    public func seconds(_ beats: Double) -> Double {
        guard !changes.isEmpty else { return 0 }
        let change = change { $0.beat <= beats }
        return change.seconds + (beats - change.beat) * 60 / change.tempo
    }
    public func beats(_ seconds: Double) -> Double {
        let change = change { $0.seconds <= seconds }
        return change.beat + (seconds - change.seconds) * change.tempo / 60
    }
    public func tempo(at beats: Double) -> Double { change { $0.beat <= beats }.tempo }
}

/// The bars of a piece, and the beats that they have.
public struct MeterMap: Sendable {
    /// Where a meter begins, in beats, how many of its units a bar has, and which part of a whole note each is.
    public var changes: [(beat: Double, count: Int, unit: Int)]
    public init(_ changes: [(beat: Double, count: Int, unit: Int)] = []) {
        let valid = changes.filter { $0.count > 0 && $0.unit > 0 }.sorted { $0.beat < $1.beat }
        self.changes = valid.isEmpty || valid[0].beat > 0 ? [(0, 4, 4)] + valid : valid
    }
    /// The bar and the beat, counted from one, and what is left, in beats of the piece and not of the bar.
    public func place(_ beats: Double) -> (bar: Int, beat: Int, rest: Double) {
        var bar = 1
        for (index, change) in changes.enumerated() {
            let unit = 4 / Double(change.unit), units = (beats - change.beat) / unit
            if index + 1 < changes.count, beats >= changes[index + 1].beat {
                bar += Int(((changes[index + 1].beat - change.beat) / unit / Double(change.count)).rounded(.up))
                continue
            }
            // A millionth of a beat is only what reckoning loses.
            let whole = (units + 1e-6).rounded(.down), bars = (whole / Double(change.count)).rounded(.down)
            return (bar + Int(bars), Int(whole - bars * Double(change.count)) + 1, max(0, units - whole) * unit)
        }
        return (bar, 1, 0)
    }
    public func beats(bar: Int, beat: Int, rest: Double) -> Double {
        var first = 1
        for (index, change) in changes.enumerated() {
            let unit = 4 / Double(change.unit)
            if index + 1 < changes.count {
                let bars = Int(((changes[index + 1].beat - change.beat) / unit / Double(change.count)).rounded(.up))
                if bar >= first + bars {
                    first += bars
                    continue
                }
            }
            return change.beat + Double((bar - first) * change.count + beat - 1) * unit + rest
        }
        return 0
    }
}

/// Tracks that are played together, and one with their tempo.
public final class Composition {
    public private(set) var tracks: [EventTrack] = []
    public let tempoTrack = EventTrack(isTempoTrack: true)
    /// What its files count: steps of a beat, or parts of a second.
    public enum Kind: UInt32, Sendable { case beats = 0x62656174, seconds = 0x73656373, samples = 0x73616d70 }
    public private(set) var kind: UInt32 = Kind.beats.rawValue
    /// How many steps a beat has in a file.
    public var resolution = 480
    public init() {}

    /// Beats that are set to a tempo can't be counted otherwise.
    ///
    /// QUIRK: any other number is taken as a kind. Seen in what MusicSequenceSetSequenceType gives back on macOS 27.0. Pinned by testSequences.
    public func setKind(_ kind: UInt32) throws {
        guard kind == Kind.beats.rawValue || tempoTrack.entries.allSatisfy({ $0.tempo == nil }) else { throw AudioError(-10846) }
        self.kind = kind
    }

    public var tempo: TempoMap { TempoMap(tempoTrack.entries.compactMap { event in event.tempo.map { (event.beat, $0) } }) }
    public var meter: MeterMap {
        MeterMap(tempoTrack.entries.compactMap { event in
            guard let meta = event.meta, meta.type == 0x58, meta.data.count >= 2 else { return nil }
            return (event.beat, Int(meta.data[0]), 1 << min(Int(meta.data[1]), 16))
        })
    }
    /// Where the last track ends. Nil if one of them never does.
    public var end: Double? {
        var end = 0.0
        for track in tracks {
            guard let own = track.end else { return nil }
            end = max(end, own)
        }
        return end
    }
    public func addTrack() -> EventTrack {
        tracks.append(EventTrack())
        return tracks.last!
    }
    public func remove(_ track: EventTrack) -> Bool {
        guard let index = tracks.firstIndex(where: { $0 === track }) else { return false }
        tracks.remove(at: index)
        return true
    }
    public func reverse() { for track in tracks { track.reverse() } }

    /// What it says of itself.
    public var information: (tempo: Double, texts: [(key: String, text: String)]) {
        let change = meter.changes[0]
        var texts = [("time signature", "\(change.count)/\(change.unit)")]
        for event in tempoTrack.entries + tracks.flatMap(\.entries) {
            guard let meta = event.meta, let key = [2: "copyright", 3: "title"][meta.type], !texts.contains(where: { $0.0 == key }) else { continue }
            texts.append((key, String(decoding: meta.data, as: UTF8.self)))
        }
        return (tempoTrack.entries.lazy.compactMap(\.tempo).first ?? 120, texts)
    }
    /// What is heard between two beats, from the tracks that aren't silenced.
    public func heard(from: Double, to: Double) -> [(track: EventTrack, beat: Double, event: TrackEvent)] {
        let isSolo = tracks.contains(where: \.isSoloed)
        return tracks.filter { !$0.isMuted && (!isSolo || $0.isSoloed) }.flatMap { track in track.heard(from: from, to: to).map { (track, $0.beat, $0.event) } }.sorted { $0.1 < $1.1 }
    }
}
