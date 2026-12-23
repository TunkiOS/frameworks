import AudioToolboxPrivate
import Foundation

enum MusicError {
    static let sequenceType = AudioError(-10846), playerState = AudioError(-10852), eventType = AudioError(-10853), noSequence = AudioError(-10854)
    static let destination = AudioError(-10855), start = AudioError(-10856), end = AudioError(-10857), noTrack = AudioError(-10858), index = AudioError(-10859), inUse = AudioError(-10863)
}

/// What a `MusicTrack` stands for. Its sequence keeps it.
final class TrackObject {
    enum Destination { case usual, node(Int32), endpoint(UInt32) }
    let track: EventTrack
    unowned let sequence: SequenceObject
    var destination = Destination.usual
    init(_ track: EventTrack, _ sequence: SequenceObject) { (self.track, self.sequence) = (track, sequence) }
    var handle: OpaquePointer { OpaquePointer(Unmanaged.passUnretained(self).toOpaque()) }
}

/// What a `MusicSequence` stands for.
final class SequenceObject: @unchecked Sendable {
    let lock = NSRecursiveLock(), piece = Composition()
    private(set) lazy var tempoTrack = TrackObject(piece.tempoTrack, self)
    /// The tracks in their order, and those that were made from parts of others and aren't played.
    private(set) var tracks: [TrackObject] = [], loose: [TrackObject] = []
    private var graph: AUGraph?, ownsGraph = false
    var callback: (function: MusicSequenceUserCallback, context: UnsafeMutableRawPointer?)?, players = 0

    deinit { forgetGraph() }
    var handle: OpaquePointer { OpaquePointer(Unmanaged.passUnretained(self).toOpaque()) }

    func newTrack() -> TrackObject {
        tracks.append(TrackObject(piece.addTrack(), self))
        return tracks.last!
    }
    func newTrack(from source: TrackObject, _ start: Double, _ end: Double) throws -> TrackObject {
        let track = TrackObject(EventTrack(), self)
        try track.track.copy(start, end, from: source.track, to: start, makesRoom: false)
        loose.append(track)
        return track
    }
    func remove(_ track: TrackObject) throws {
        if loose.contains(where: { $0 === track }) { return loose.removeAll { $0 === track } }
        guard piece.remove(track.track) else { throw AudioError.parameter }
        tracks.removeAll { $0 === track }
    }
    func load(_ bytes: [UInt8], sortsChannels: Bool) throws {
        try MIDIFile.read(bytes, into: piece, sortsChannels: sortsChannels)
        for track in piece.tracks[tracks.count...] { tracks.append(TrackObject(track, self)) }
    }

    // MARK: The graph that plays it

    private func forgetGraph() {
        if ownsGraph { _ = disposeGraph(graph) }
        (graph, ownsGraph) = (nil, false)
    }
    func setGraph(_ graph: AUGraph?) {
        forgetGraph()
        self.graph = graph
    }
    /// The graph that the program chose, or one with an instrument and the usual output.
    func anyGraph() throws -> AUGraph {
        if let graph { return graph }
        #if os(macOS) || targetEnvironment(macCatalyst)
        let outputKind = "def "
        #else
        let outputKind = "rioc"
        #endif
        func description(_ type: String, _ subtype: String) -> AudioComponentDescription {
            AudioComponentDescription(componentType: code(type), componentSubType: code(subtype), componentManufacturer: code("appl"), componentFlags: 0, componentFlagsMask: 0)
        }
        let made = GraphObject(), instrument = try made.addNode(description("aumu", "dls ")), output = try made.addNode(description("auou", outputKind))
        try made.connect(.init(instrument, 0), to: .init(output, 0))
        (graph, ownsGraph) = (reference(made), true)
        return graph!
    }
}

private func sequence(_ reference: MusicSequence?) throws -> SequenceObject { try object(reference) }
/// Uses a sequence or a track while the player doesn't.
private func with<Result>(_ reference: MusicSequence?, _ body: (SequenceObject) throws -> Result) throws -> Result {
    let sequence: SequenceObject = try object(reference)
    return try sequence.lock.withLock { try body(sequence) }
}
private func with<Result>(track reference: MusicTrack?, _ body: (TrackObject) throws -> Result) throws -> Result {
    let track: TrackObject = try object(reference)
    return try track.sequence.lock.withLock { try body(track) }
}
private func give<Value>(_ target: UnsafeMutablePointer<Value>?, _ value: @autoclosure () throws -> Value) throws {
    guard let target else { throw AudioError.parameter }
    target.pointee = try value()
}
private func present<Value>(_ pointer: UnsafePointer<Value>?) throws -> Value {
    guard let pointer else { throw AudioError.parameter }
    return pointer.pointee
}

// MARK: Sequences

@_cdecl("NewMusicSequence") public func newSequence(_ result: UnsafeMutablePointer<MusicSequence?>?) -> OSStatus { status { try give(result, reference(SequenceObject())) } }
@_cdecl("DisposeMusicSequence")
public func disposeSequence(_ sequence: MusicSequence?) -> OSStatus {
    status {
        guard try with(sequence, { $0.players == 0 }) else { throw MusicError.inUse }
        try dispose(sequence, SequenceObject.self)
    }
}
@_cdecl("MusicSequenceNewTrack") public func newTrack(_ sequence: MusicSequence?, _ track: UnsafeMutablePointer<MusicTrack?>?) -> OSStatus { status { try with(sequence) { try give(track, $0.newTrack().handle) } } }
@_cdecl("MusicSequenceDisposeTrack") public func disposeTrack(_ sequence: MusicSequence?, _ track: MusicTrack?) -> OSStatus { status { try with(sequence) { try $0.remove(try object(track)) } } }
@_cdecl("MusicSequenceGetTrackCount") public func trackCount(_ sequence: MusicSequence?, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { try with(sequence) { try give(count, UInt32($0.tracks.count)) } } }
@_cdecl("MusicSequenceGetIndTrack")
public func track(_ sequence: MusicSequence?, _ index: UInt32, _ track: UnsafeMutablePointer<MusicTrack?>?) -> OSStatus {
    status {
        try with(sequence) {
            guard index < $0.tracks.count else { throw MusicError.index }
            try give(track, $0.tracks[Int(index)].handle)
        }
    }
}
@_cdecl("MusicSequenceGetTrackIndex")
public func trackIndex(_ sequence: MusicSequence?, _ track: MusicTrack?, _ index: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        try with(sequence) {
            guard let found = $0.tracks.firstIndex(where: { $0.handle == track }) else { throw MusicError.noTrack }
            try give(index, UInt32(found))
        }
    }
}
@_cdecl("MusicSequenceGetTempoTrack") public func tempoTrack(_ sequence: MusicSequence?, _ track: UnsafeMutablePointer<MusicTrack?>?) -> OSStatus { status { try with(sequence) { try give(track, $0.tempoTrack.handle) } } }
@_cdecl("MusicSequenceSetAUGraph") public func setSequenceGraph(_ sequence: MusicSequence?, _ graph: AUGraph?) -> OSStatus { status { try with(sequence) { $0.setGraph(graph) } } }
@_cdecl("MusicSequenceGetAUGraph") public func sequenceGraph(_ sequence: MusicSequence?, _ graph: UnsafeMutablePointer<AUGraph?>?) -> OSStatus { status { try with(sequence) { try give(graph, try $0.anyGraph()) } } }
@_cdecl("MusicSequenceSetMIDIEndpoint")
public func setSequenceEndpoint(_ sequence: MusicSequence?, _ endpoint: UInt32) -> OSStatus { status { try with(sequence) { for track in $0.tracks { track.destination = endpoint == 0 ? .usual : .endpoint(endpoint) } } } }
@_cdecl("MusicSequenceSetSequenceType") public func setSequenceType(_ sequence: MusicSequence?, _ type: MusicSequenceType) -> OSStatus { status { try with(sequence) { try $0.piece.setKind(type.rawValue) } } }
@_cdecl("MusicSequenceGetSequenceType")
public func sequenceType(_ sequence: MusicSequence?, _ type: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { try with(sequence) { try give(type, $0.piece.kind) } } }
@_cdecl("MusicSequenceReverse") public func reverse(_ sequence: MusicSequence?) -> OSStatus { status { try with(sequence) { $0.piece.reverse() } } }

@_cdecl("MusicSequenceGetSecondsForBeats")
public func seconds(_ sequence: MusicSequence?, _ beats: Double, _ seconds: UnsafeMutablePointer<Double>?) -> OSStatus {
    status {
        guard beats >= 0 else { throw AudioError.parameter }
        try with(sequence) { try give(seconds, $0.piece.tempo.seconds(beats)) }
    }
}
@_cdecl("MusicSequenceGetBeatsForSeconds")
public func beats(_ sequence: MusicSequence?, _ seconds: Double, _ beats: UnsafeMutablePointer<Double>?) -> OSStatus {
    status {
        guard seconds >= 0 else { throw AudioError.parameter }
        try with(sequence) { try give(beats, $0.piece.tempo.beats(seconds)) }
    }
}
@_cdecl("MusicSequenceSetUserCallback")
public func setUserCallback(_ sequence: MusicSequence?, _ function: MusicSequenceUserCallback?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status { try with(sequence) { $0.callback = function.map { ($0, context) } } }
}
@_cdecl("MusicSequenceBeatsToBarBeatTime")
public func barTime(_ sequence: MusicSequence?, _ beats: Double, _ parts: UInt32, _ time: UnsafeMutablePointer<CABarBeatTime>?) -> OSStatus {
    status { try with(sequence) { try give(time, barTime($0.piece.meter, beats, parts: parts)) } }
}
@_cdecl("MusicSequenceBarBeatTimeToBeats")
public func beats(_ sequence: MusicSequence?, _ time: UnsafePointer<CABarBeatTime>?, _ beats: UnsafeMutablePointer<Double>?) -> OSStatus {
    status { try with(sequence) { try give(beats, AudioToolbox.beats($0.piece.meter, try present(time))) } }
}
@_cdecl("MusicSequenceGetInfoDictionary")
public func information(_ sequence: MusicSequence) -> Unmanaged<CFDictionary> {
    let information = try? with(sequence) { $0.piece.information }
    var out: [String: Any] = ["tempo": information?.tempo ?? 120]
    for entry in information?.texts ?? [] { out[entry.key] = entry.text }
    return .passRetained(out as CFDictionary)
}

// MARK: Files

/// An error of the file system, in the way that these functions report it.
///
/// QUIRK: a hundred thousand is added to its number. Seen in what MusicSequenceFileLoad gives back for a file that there isn't, on macOS 27.0.
/// Pinned by testSequences.
private func fileError() -> AudioError { AudioError(100_000 + errno) }
private func path(_ url: CFURL?) throws -> String {
    guard let url = url as URL?, url.isFileURL else { throw AudioError.parameter }
    return url.path
}
private func write(_ sequence: MusicSequence?, _ resolution: Int16) throws -> [UInt8] { try with(sequence) { try MIDIFile.write($0.piece, resolution: Int(resolution)) } }

@_cdecl("MusicSequenceFileLoadData")
public func load(_ sequence: MusicSequence?, _ data: CFData?, _ hint: MusicSequenceFileTypeID, _ flags: MusicSequenceLoadFlags) -> OSStatus {
    status {
        guard let data = data as Data? else { throw AudioError.parameter }
        try with(sequence) { try $0.load(Array(data), sortsChannels: flags.contains(.smf_ChannelsToTracks)) }
    }
}
@_cdecl("MusicSequenceFileLoad")
public func load(_ sequence: MusicSequence?, _ url: CFURL?, _ hint: MusicSequenceFileTypeID, _ flags: MusicSequenceLoadFlags) -> OSStatus {
    status {
        let path = try path(url)
        guard access(path, R_OK) == 0 else { throw fileError() }
        guard let data = FileManager.default.contents(atPath: path) else { throw MIDIFile.notAFile }
        try with(sequence) { try $0.load(Array(data), sortsChannels: flags.contains(.smf_ChannelsToTracks)) }
    }
}
@_cdecl("MusicSequenceFileCreateData")
public func createData(_ sequence: MusicSequence?, _ type: MusicSequenceFileTypeID, _ flags: MusicSequenceFileFlags, _ resolution: Int16, _ data: UnsafeMutablePointer<Unmanaged<CFData>?>?) -> OSStatus {
    status { try give(data, .passRetained(Data(try write(sequence, resolution)) as CFData)) }
}
@_cdecl("MusicSequenceFileCreate")
public func createFile(_ sequence: MusicSequence?, _ url: CFURL?, _ type: MusicSequenceFileTypeID, _ flags: MusicSequenceFileFlags, _ resolution: Int16) -> OSStatus {
    status {
        let path = try path(url), bytes = try write(sequence, resolution)
        guard flags.contains(.eraseFile) || access(path, F_OK) != 0 else { throw AudioError(-54) }
        let file = Darwin.open(path, O_WRONLY | O_CREAT | O_TRUNC, 0o666)
        guard file >= 0 else { throw fileError() }
        defer { close(file) }
        guard Darwin.write(file, bytes, bytes.count) == bytes.count else { throw fileError() }
    }
}
@_cdecl("MusicSequenceLoadSMFDataWithFlags")
public func load(_ sequence: MusicSequence?, _ data: CFData?, _ flags: MusicSequenceLoadFlags) -> OSStatus { load(sequence, data, MusicSequenceFileTypeID(rawValue: 0)!, flags) }
@_cdecl("MusicSequenceSaveSMFData")
public func saveData(_ sequence: MusicSequence?, _ data: UnsafeMutablePointer<Unmanaged<CFData>?>?, _ resolution: UInt16) -> OSStatus {
    createData(sequence, MusicSequenceFileTypeID(rawValue: 0)!, [], Int16(bitPattern: resolution), data)
}

// MARK: Tracks

@_cdecl("MusicTrackGetSequence") public func sequence(_ track: MusicTrack?, _ sequence: UnsafeMutablePointer<MusicSequence?>?) -> OSStatus { status { try with(track: track) { try give(sequence, $0.sequence.handle) } } }
@_cdecl("MusicTrackSetDestNode")
public func setNode(_ track: MusicTrack?, _ node: AUNode) -> OSStatus {
    status {
        try with(track: track) {
            let graph: GraphObject = try object(try $0.sequence.anyGraph())
            guard graph.nodeIDs.contains(node) else { throw AudioError.parameter }
            $0.destination = .node(node)
        }
    }
}
@_cdecl("MusicTrackGetDestNode")
public func node(_ track: MusicTrack?, _ node: UnsafeMutablePointer<AUNode>?) -> OSStatus {
    status {
        try with(track: track) {
            switch $0.destination {
            case .node(let chosen): try give(node, chosen)
            case .usual: try give(node, -1)
            case .endpoint: throw MusicError.destination
            }
        }
    }
}
@_cdecl("MusicTrackSetDestMIDIEndpoint")
public func setEndpoint(_ track: MusicTrack?, _ endpoint: UInt32) -> OSStatus { status { try with(track: track) { $0.destination = endpoint == 0 ? .usual : .endpoint(endpoint) } } }
@_cdecl("MusicTrackGetDestMIDIEndpoint")
public func endpoint(_ track: MusicTrack?, _ endpoint: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        try with(track: track) {
            guard case .endpoint(let chosen) = $0.destination else { throw MusicError.destination }
            try give(endpoint, chosen)
        }
    }
}
@_cdecl("MusicTrackSetProperty")
public func setTrackProperty(_ track: MusicTrack?, _ property: UInt32, _ data: UnsafeMutableRawPointer?, _ size: UInt32) -> OSStatus {
    status {
        let given = bytes(data, size)
        func read<Value: BitwiseCopyable>(_: Value.Type = Value.self) throws -> Value { try plain(given, or: .parameter) }
        try with(track: track) {
            let track = $0.track
            switch property {
            case 0: track.loop = (try read(), try plain(Array(given.dropFirst(8)), or: .parameter))
            case 1: track.offset = try read()
            case 2: track.isMuted = try read(UInt8.self) != 0
            case 3: track.isSoloed = try read(UInt8.self) != 0
            case 4: track.automates = try read()
            case 5: track.length = try read()
            default: throw AudioError.parameter
            }
        }
    }
}
@_cdecl("MusicTrackGetProperty")
public func trackProperty(_ track: MusicTrack?, _ property: UInt32, _ data: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        try with(track: track) {
            let track = $0.track, value: [UInt8]
            switch property {
            case 0: value = raw(track.loop.duration) + raw(track.loop.count) + [0, 0, 0, 0]
            case 1: value = raw(track.offset)
            case 2: value = [track.isMuted ? 1 : 0]
            case 3: value = [track.isSoloed ? 1 : 0]
            case 4: value = raw(track.automates)
            case 5: value = raw(track.length)
            case 6 where track.isTempoTrack: value = raw(Int16(truncatingIfNeeded: $0.sequence.piece.resolution))
            default: throw AudioError.parameter
            }
            try PropertyValue.bytes(value).give(size, data, error: .parameter)
        }
    }
}
@_cdecl("MusicTrackMoveEvents") public func moveEvents(_ track: MusicTrack?, _ start: Double, _ end: Double, _ beats: Double) -> OSStatus { status { try with(track: track) { try $0.track.move(start, end, by: beats) } } }
@_cdecl("MusicTrackClear") public func clearEvents(_ track: MusicTrack?, _ start: Double, _ end: Double) -> OSStatus { status { try with(track: track) { try $0.track.clear(start, end) } } }
@_cdecl("MusicTrackCut") public func cutEvents(_ track: MusicTrack?, _ start: Double, _ end: Double) -> OSStatus { status { try with(track: track) { try $0.track.cut(start, end) } } }
private func copy(_ source: MusicTrack?, _ start: Double, _ end: Double, _ target: MusicTrack?, _ beat: Double, makesRoom: Bool) -> OSStatus {
    status { try with(track: source) { source in try with(track: target) { try $0.track.copy(start, end, from: source.track, to: beat, makesRoom: makesRoom) } } }
}
@_cdecl("MusicTrackCopyInsert")
public func insertEvents(_ source: MusicTrack?, _ start: Double, _ end: Double, _ target: MusicTrack?, _ beat: Double) -> OSStatus { copy(source, start, end, target, beat, makesRoom: true) }
@_cdecl("MusicTrackMerge")
public func mergeEvents(_ source: MusicTrack?, _ start: Double, _ end: Double, _ target: MusicTrack?, _ beat: Double) -> OSStatus { copy(source, start, end, target, beat, makesRoom: false) }
@_cdecl("NewMusicTrackFrom")
public func newTrack(_ source: MusicTrack?, _ start: Double, _ end: Double, _ track: UnsafeMutablePointer<MusicTrack?>?) -> OSStatus {
    status { try with(track: source) { try give(track, try $0.sequence.newTrack(from: $0, start, end).handle) } }
}

// MARK: Events

/// An event from what C has of it.
private func event(_ beat: Double, _ type: UInt32, _ data: UnsafeRawPointer?) throws -> TrackEvent {
    guard let data else { throw AudioError.parameter }
    func some(_ count: Int) -> [UInt8] { Array(UnsafeRawBufferPointer(start: data, count: count)) }
    func word(_ offset: Int) -> Int { Int(data.loadUnaligned(fromByteOffset: offset, as: UInt32.self)) }
    typealias Kind = TrackEvent.Kind
    let bytes: [UInt8]
    switch type {
    case Kind.extendedNote:
        // The pitch and the velocity count as two of the values that a note has.
        let more = 8 * max(0, word(12) - 2)
        bytes = some(24 + more) + [UInt8](repeating: 0, count: 8)
    case Kind.control: bytes = some(12)
    case Kind.tempo, Kind.note: bytes = some(8)
    case Kind.user, Kind.raw: bytes = some(4 + word(0))
    case Kind.meta: bytes = some(8 + word(4))
    case Kind.channel: bytes = some(4)
    case Kind.parameter: bytes = some(16)
    case Kind.preset:
        let preset = data.loadUnaligned(fromByteOffset: 8, as: UnsafeRawPointer?.self)
        return TrackEvent(beat, type, some(16), attachment: preset.map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() })
    default: throw MusicError.eventType
    }
    return TrackEvent(beat, type, bytes)
}
private func add(_ track: MusicTrack?, _ beat: Double, _ type: UInt32, _ data: UnsafeRawPointer?) -> OSStatus { status { try with(track: track) { try $0.track.add(try event(beat, type, data)) } } }

@_cdecl("MusicTrackNewMIDINoteEvent") public func addNote(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<MIDINoteMessage>?) -> OSStatus { add(track, beat, TrackEvent.Kind.note, data) }
@_cdecl("MusicTrackNewMIDIChannelEvent") public func addChannel(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<MIDIChannelMessage>?) -> OSStatus { add(track, beat, TrackEvent.Kind.channel, data) }
@_cdecl("MusicTrackNewMIDIRawDataEvent") public func addRaw(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<MIDIRawData>?) -> OSStatus { add(track, beat, TrackEvent.Kind.raw, data) }
@_cdecl("MusicTrackNewExtendedNoteEvent") public func addExtendedNote(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<ExtendedNoteOnEvent>?) -> OSStatus { add(track, beat, TrackEvent.Kind.extendedNote, data) }
@_cdecl("MusicTrackNewParameterEvent") public func addParameter(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<ParameterEvent>?) -> OSStatus { add(track, beat, TrackEvent.Kind.parameter, data) }
@_cdecl("MusicTrackNewExtendedTempoEvent")
public func addTempo(_ track: MusicTrack?, _ beat: Double, _ tempo: Double) -> OSStatus { status { try with(track: track) { try $0.track.add(.tempo(beat, tempo)) } } }
@_cdecl("MusicTrackNewMetaEvent") public func addMeta(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<MIDIMetaEvent>?) -> OSStatus { add(track, beat, TrackEvent.Kind.meta, data) }
@_cdecl("MusicTrackNewUserEvent") public func addUser(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<MusicEventUserData>?) -> OSStatus { add(track, beat, TrackEvent.Kind.user, data) }
@_cdecl("MusicTrackNewAUPresetEvent") public func addPreset(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<AUPresetEvent>?) -> OSStatus { add(track, beat, TrackEvent.Kind.preset, data) }
@_cdecl("MusicTrackNewExtendedControlEvent") public func addControl(_ track: MusicTrack?, _ beat: Double, _ data: UnsafePointer<ExtendedControlEvent>?) -> OSStatus { add(track, beat, TrackEvent.Kind.control, data) }

// MARK: Going through events

/// What a `MusicEventIterator` stands for: a place among the events of a track. It stays the same place when events come or go.
private final class EventIterator {
    let track: TrackObject
    var index = 0
    /// What was last given out, for as long as the program may look at it.
    private var given: UnsafeMutableRawPointer?, attachment: AnyObject?
    init(_ track: TrackObject) { self.track = track }
    deinit { given?.deallocate() }

    var events: [TrackEvent] { track.track.entries }
    func current() throws -> TrackEvent {
        guard events.indices.contains(index) else { throw MusicError.end }
        return events[index]
    }
    func give(_ event: TrackEvent) -> UnsafeRawPointer {
        given?.deallocate()
        let memory = UnsafeMutableRawPointer.allocate(byteCount: max(16, event.bytes.count), alignment: 16)
        event.bytes.withUnsafeBytes { memory.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
        (given, attachment) = (memory, event.attachment)
        return UnsafeRawPointer(memory)
    }
}
private func with<Result>(iterator reference: MusicEventIterator?, _ body: (EventIterator) throws -> Result) throws -> Result {
    let iterator: EventIterator = try object(reference)
    return try iterator.track.sequence.lock.withLock { try body(iterator) }
}
@_cdecl("NewMusicEventIterator") public func newIterator(_ track: MusicTrack?, _ iterator: UnsafeMutablePointer<MusicEventIterator?>?) -> OSStatus { status { try give(iterator, reference(EventIterator(try object(track)))) } }
@_cdecl("DisposeMusicEventIterator") public func disposeIterator(_ iterator: MusicEventIterator?) -> OSStatus { status { try dispose(iterator, EventIterator.self) } }
@_cdecl("MusicEventIteratorSeek")
public func seek(_ iterator: MusicEventIterator?, _ beat: Double) -> OSStatus { status { try with(iterator: iterator) { it in it.index = it.events.firstIndex { $0.beat >= beat } ?? it.events.count } } }
@_cdecl("MusicEventIteratorNextEvent")
public func nextEvent(_ iterator: MusicEventIterator?) -> OSStatus {
    status {
        try with(iterator: iterator) {
            guard $0.index < $0.events.count else { throw MusicError.end }
            $0.index += 1
        }
    }
}
@_cdecl("MusicEventIteratorPreviousEvent")
public func previousEvent(_ iterator: MusicEventIterator?) -> OSStatus {
    status {
        try with(iterator: iterator) {
            guard $0.index > 0 else { throw MusicError.start }
            $0.index = min($0.index, $0.events.count) - 1
        }
    }
}
@_cdecl("MusicEventIteratorGetEventInfo")
public func eventInfo(_ iterator: MusicEventIterator?, _ beat: UnsafeMutablePointer<Double>?, _ type: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutablePointer<UnsafeRawPointer?>?,
                      _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        try with(iterator: iterator) {
            let event = try $0.current()
            beat?.pointee = event.beat
            type?.pointee = event.type
            data?.pointee = $0.give(event)
            size?.pointee = UInt32(event.bytes.count)
        }
    }
}
@_cdecl("MusicEventIteratorSetEventInfo")
public func setEventInfo(_ iterator: MusicEventIterator?, _ type: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status { try with(iterator: iterator) { try $0.track.track.replace(at: $0.index, with: try event(try $0.current().beat, type, data)) } }
}
@_cdecl("MusicEventIteratorSetEventTime")
public func setEventTime(_ iterator: MusicEventIterator?, _ beat: Double) -> OSStatus {
    status {
        try with(iterator: iterator) {
            var event = try $0.current()
            event.beat = beat
            try $0.track.track.replace(at: $0.index, with: event)
        }
    }
}
@_cdecl("MusicEventIteratorDeleteEvent")
public func deleteEvent(_ iterator: MusicEventIterator?) -> OSStatus {
    status {
        try with(iterator: iterator) {
            $0.track.track.remove(at: $0.index)
        }
    }
}
private func ask(_ iterator: MusicEventIterator?, _ result: UnsafeMutablePointer<DarwinBoolean>?, _ body: (EventIterator) -> Bool) -> OSStatus {
    status { try with(iterator: iterator) { try give(result, DarwinBoolean(body($0))) } }
}
@_cdecl("MusicEventIteratorHasPreviousEvent") public func hasPrevious(_ iterator: MusicEventIterator?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { ask(iterator, result) { $0.index > 0 && !$0.events.isEmpty } }
@_cdecl("MusicEventIteratorHasNextEvent") public func hasNext(_ iterator: MusicEventIterator?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { ask(iterator, result) { $0.index + 1 < $0.events.count } }
@_cdecl("MusicEventIteratorHasCurrentEvent") public func hasCurrent(_ iterator: MusicEventIterator?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { ask(iterator, result) { $0.index < $0.events.count } }
