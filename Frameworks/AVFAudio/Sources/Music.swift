import AudioToolbox
import AVFAudioPrivate
import Foundation

private typealias Sequence = AVFAudioPrivate.MusicSequence
private typealias Track = AVFAudioPrivate.MusicTrack

/// What the public headers don't say of an event.
@objc(AVFXEventContents) protocol EventContents {
    @objc(AVFXContents) var contents: Data { get }
    @objc(AVFXRelease) var release: UInt32 { get set }
}

private extension AVMusicEvent {
    var hidden: any EventContents { unsafeBitCast(self, to: (any EventContents).self) }

    /// The event as a sequence keeps it.
    var value: MusicEvent? {
        switch self {
        case let event as AVMIDINoteEvent:
            .note(channel: event.channel, key: event.key, velocity: event.velocity, release: hidden.release, duration: event.duration)
        case let event as AVMIDIControlChangeEvent: .controller(channel: event.channel, type: event.messageType.rawValue, value: event.value)
        case let event as AVMIDIPolyPressureEvent: .keyPressure(channel: event.channel, key: event.key, pressure: event.pressure)
        case let event as AVMIDIProgramChangeEvent: .program(channel: event.channel, number: event.programNumber)
        case let event as AVMIDIChannelPressureEvent: .pressure(channel: event.channel, pressure: event.pressure)
        case let event as AVMIDIPitchBendEvent: .pitchBend(channel: event.channel, value: event.value)
        case is AVMIDISysexEvent: .systemExclusive([UInt8](hidden.contents))
        case let event as AVMIDIMetaEvent: .meta(type: event.type.rawValue, data: [UInt8](hidden.contents))
        case is AVMusicUserEvent: .user([UInt8](hidden.contents))
        case let event as AVExtendedNoteOnEvent:
            .extendedNote(note: event.midiNote, velocity: event.velocity, instrument: event.instrumentID, group: event.groupID, duration: event.duration)
        case let event as AVParameterEvent: .parameter(id: event.parameterID, scope: event.scope, element: event.element, value: event.value)
        case let event as AVAUPresetEvent:
            (try? PropertyListSerialization.data(fromPropertyList: event.presetDictionary, format: .binary, options: 0)).map { .preset(scope: event.scope, element: event.element, dictionary: $0) }
        case let event as AVExtendedTempoEvent: .tempo(event.tempo)
        default: nil
        }
    }
    static func object(_ event: MusicEvent) -> AVMusicEvent {
        switch event {
        case .note(let channel, let key, let velocity, let release, let duration):
            let note = AVMIDINoteEvent(channel: channel, key: key, velocity: velocity, duration: duration)
            note.hidden.release = release
            return note
        case .controller(let channel, let type, let value):
            return AVMIDIControlChangeEvent(channel: channel, messageType: .init(rawValue: type)!, value: value)
        case .keyPressure(let channel, let key, let pressure): return AVMIDIPolyPressureEvent(channel: channel, key: key, pressure: pressure)
        case .program(let channel, let number): return AVMIDIProgramChangeEvent(channel: channel, programNumber: number)
        case .pressure(let channel, let pressure): return AVMIDIChannelPressureEvent(channel: channel, pressure: pressure)
        case .pitchBend(let channel, let value): return AVMIDIPitchBendEvent(channel: channel, value: value)
        case .systemExclusive(let data): return AVMIDISysexEvent(data: Data(data))
        case .meta(let type, let data): return AVMIDIMetaEvent(type: .init(rawValue: type)!, data: Data(data))
        case .user(let data): return AVMusicUserEvent(data: Data(data))
        case .extendedNote(let note, let velocity, let instrument, let group, let duration):
            return AVExtendedNoteOnEvent(midiNote: note, velocity: velocity, instrumentID: instrument, groupID: group, duration: duration)
        case .parameter(let id, let scope, let element, let value): return AVParameterEvent(parameterID: id, scope: scope, element: element, value: value)
        case .preset(let scope, let element, let data):
            let contents = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [AnyHashable: Any] ?? [:]
            return AVAUPresetEvent(scope: scope, element: element, dictionary: contents)
        case .tempo(let tempo): return AVExtendedTempoEvent(tempo: tempo)
        }
    }
}

/// The track behind an AVMusicTrack.
@objc(AVFXTrack) final class TrackCore: NSObject {
    fileprivate let track: Track
    private weak var sequencer: SequencerCore?
    @objc weak var owner: AVMusicTrack?
    /// Where its events go: an instrument, or else a function that gets MIDI messages and when they are due.
    @objc var instrument: NodeCore?
    @objc var sender: ((UnsafePointer<UInt8>, Int, UInt64) -> Void)?

    fileprivate init(_ track: Track, _ sequencer: SequencerCore) { (self.track, self.sequencer) = (track, sequencer) }
    private func locked<Result>(_ body: () -> Result) -> Result { sequencer?.lock.withLock(body) ?? body() }

    @objc var isTempoTrack: Bool { track.isTempoTrack }
    @objc var resolution: Int { sequencer?.resolution ?? 0 }
    @objc var length: Double { get { locked { track.length } } set { locked { track.length = newValue } } }
    @objc var offset: Double { get { track.offset } set { locked { track.offset = newValue } } }
    @objc var isLooping: Bool { get { track.isLooping } set { locked { track.isLooping = newValue } } }
    @objc var loops: Int { get { track.loops } set { locked { track.loops = newValue } } }
    @objc var isMuted: Bool { get { track.isMuted } set { locked { track.isMuted = newValue } } }
    @objc var isSoloed: Bool { get { track.isSoloed } set { locked { track.isSoloed = newValue } } }
    @objc var lengthInSeconds: Double {
        get { sequencer?.seconds(length) ?? length / 2 }
        set { length = sequencer?.beats(newValue) ?? newValue * 2 }
    }
    @objc func getLoop(_ start: UnsafeMutablePointer<Double>, _ length: UnsafeMutablePointer<Double>) {
        let range = locked { track.loopRange }
        (start.pointee, length.pointee) = (range.start, range.length)
    }
    @objc func setLoop(_ start: Double, _ length: Double) { locked { track.loopRange = BeatRange(start: start, length: length) } }

    @objc func add(_ event: AVMusicEvent, at beat: Double) -> Bool { event.value.map { value in locked { track.isTempoTrack == value.isTempo && track.add(value, at: beat) } } ?? false }
    @objc func move(_ start: Double, _ length: Double, by beats: Double) { locked { track.move(BeatRange(start: start, length: length), by: beats) } }
    @objc func clear(_ start: Double, _ length: Double) { locked { track.clear(BeatRange(start: start, length: length)) } }
    @objc func cut(_ start: Double, _ length: Double) { locked { track.cut(BeatRange(start: start, length: length)) } }
    @objc func copy(_ start: Double, _ length: Double, from other: TrackCore, to beat: Double, isInserted: Bool) {
        locked { track.copy(BeatRange(start: start, length: length), from: other.track, to: beat, isInserted: isInserted) }
    }
    @objc func enumerate(_ start: Double, _ length: Double, _ body: AVMusicEventEnumerationBlock) {
        locked {
            track.visit(BeatRange(start: start, length: length)) { entry in
                let event = AVMusicEvent.object(entry.event)
                var beat = entry.beat, isRemoved = ObjCBool(false)
                body(event, &beat, &isRemoved)
                return isRemoved.boolValue ? nil : .init(beat: beat, event: event.value ?? entry.event)
            }
        }
    }
}

/// The sequence behind an AVAudioSequencer or an AVMIDIPlayer, and its place in time.
@objc(AVFXSequencer) final class SequencerCore: NSObject {
    let lock = NSRecursiveLock()
    private let sequence = Sequence()
    private let player: SequencePlayer
    @objc private(set) var tracks: [TrackCore] = []
    @objc private(set) var tempoTrack: TrackCore!
    private weak var engine: EngineCore?
    @objc var userCallback: AVAudioSequencerUserCallback?
    /// Its own instrument and device, for a player without an engine.
    private var instrument: InstrumentNode?, own: Graph?, stream: AudioStream?
    @objc var finished: (() -> Void)?
    /// The time at which it was at a beat.
    private var anchor: (host: UInt64, seconds: Double)?

    override init() {
        player = SequencePlayer(sequence)
        super.init()
        wrap()
    }
    private func wrap() {
        tempoTrack = TrackCore(sequence.tempoTrack, self)
        tracks = sequence.tracks.map { TrackCore($0, self) }
    }

    @objc func load(_ data: Data, channelsToTracks: Bool) -> Bool {
        lock.withLock {
            guard sequence.load(data, channelsToTracks: channelsToTracks) else { return false }
            wrap()
            return true
        }
    }
    @objc func data(_ resolution: Int) -> Data { lock.withLock { sequence.file(resolution: resolution) } }
    @objc var resolution: Int { lock.withLock { sequence.resolution } }
    @objc func seconds(_ beats: Double) -> Double { lock.withLock { sequence.tempo.seconds(beats) } }
    @objc func beats(_ seconds: Double) -> Double { lock.withLock { sequence.tempo.beats(seconds) } }
    @objc func reverse() { lock.withLock { sequence.reverse() } }
    @objc var length: Double { lock.withLock { sequence.length } }
    @objc func addTrack() -> TrackCore {
        lock.withLock {
            tracks.append(TrackCore(sequence.addTrack(), self))
            return tracks.last!
        }
    }
    @objc func remove(_ track: TrackCore) -> Bool {
        lock.withLock {
            guard sequence.remove(track.track) else { return false }
            tracks.removeAll { $0 === track }
            return true
        }
    }
    @objc var information: [String: Any] { lock.withLock { Dictionary(uniqueKeysWithValues: sequence.information.map { ($0.key, $0.value) }) } }

    // MARK: Playing

    @objc var position: Double {
        get { lock.withLock { player.position } }
        set {
            lock.withLock {
                player.position = max(0, newValue)
                anchor = nil
            }
        }
    }
    @objc var rate: Double { get { player.rate } set { lock.withLock { player.rate = max(0, newValue) } } }
    @objc var isPlaying: Bool { lock.withLock { player.isPlaying } }

    /// Plays along with an engine.
    @objc func start(_ engine: EngineCore) {
        self.engine = engine
        let id = ObjectIdentifier(self)
        engine.graph.lock.withLock {
            lock.withLock { player.start() }
            engine.graph.clocks[id] = { [weak self, weak engine] frames, seconds in self?.advance(seconds, frames: frames, engine: engine) }
        }
    }
    /// Plays with an instrument of its own.
    @objc func startAlone() {
        if own == nil {
            let shape = AudioDevices.output ?? BusShape(rate: 44100, channels: 2), output = OutputNode(), graph = Graph(output: output), node = InstrumentNode()
            graph.attach(node)
            graph.connect(node, bus: 0, to: [(output, 0)], shape: shape)
            graph.clocks[ObjectIdentifier(self)] = { [weak self] frames, seconds in self?.advance(seconds, frames: frames, engine: nil) }
            (instrument, own) = (node, graph)
        }
        lock.withLock { player.start() }
        guard stream == nil, let own else { return }
        let shape = AudioDevices.output ?? BusShape(rate: 44100, channels: 2)
        stream = .output(shape) { own.render($0, shape: shape) }
    }
    @objc func stop() {
        let clocks = engine?.graph ?? own
        clocks?.lock.lock()
        defer { clocks?.lock.unlock() }
        lock.withLock {
            player.stop { track, message in deliver(message, track: track, delay: 0, frames: 0, seconds: 1) }
            anchor = nil
        }
        engine?.graph.clocks[ObjectIdentifier(self)] = nil
        stream?.stop()
        stream = nil
    }
    deinit { stream?.stop() }

    /// Moves on with the graph that renders, which holds its lock.
    private func advance(_ seconds: Double, frames: Int, engine: EngineCore?) {
        var hasEnded = false
        lock.withLock {
            guard player.isPlaying else { return }
            anchor = (mach_absolute_time(), sequence.tempo.seconds(player.position))
            let position = player.position
            player.advance(seconds) { index, event, delay, beat in
                switch event {
                case .user(let data):
                    if let userCallback, let track = tracks[index].owner { engine?.graph.queue.async { userCallback(track, Data(data), beat) } }
                case .parameter, .preset, .meta, .systemExclusive, .tempo: break
                case .note(let channel, let key, let velocity, _, _):
                    deliver(.noteOn(note: Float(key), velocity: Float(velocity), channel: Int(channel)), track: index, delay: delay, frames: frames, seconds: seconds)
                case .extendedNote(let note, let velocity, _, let group, _):
                    deliver(.noteOn(note: note, velocity: velocity, channel: Int(group & 15)), track: index, delay: delay, frames: frames, seconds: seconds)
                case .controller(let channel, let type, let value):
                    deliver(.controller(type, value: Int(value), channel: Int(channel)), track: index, delay: delay, frames: frames, seconds: seconds)
                case .program(let channel, let number): deliver(.program(Int(number), channel: Int(channel)), track: index, delay: delay, frames: frames, seconds: seconds)
                case .pressure(let channel, let pressure): deliver(.pressure(Int(pressure), channel: Int(channel)), track: index, delay: delay, frames: frames, seconds: seconds)
                case .pitchBend(let channel, let value): deliver(.pitchBend(Int(value), channel: Int(channel)), track: index, delay: delay, frames: frames, seconds: seconds)
                case .keyPressure: break
                }
            } end: { index, message, delay in
                deliver(message, track: index, delay: delay, frames: frames, seconds: seconds)
            }
            hasEnded = own != nil && position <= sequence.length && player.position > sequence.length
        }
        if hasEnded, let finished { DispatchQueue.global().async(execute: finished) }
    }

    private func deliver(_ message: InstrumentMessage, track index: Int, delay: Double, frames: Int, seconds: Double) {
        guard tracks.indices.contains(index) else { return }
        let track = tracks[index]
        if let sender = track.sender, let bytes = message.bytes {
            var base = mach_timebase_info()
            mach_timebase_info(&base)
            bytes.withUnsafeBufferPointer { sender($0.baseAddress!, $0.count, mach_absolute_time() + UInt64(delay * 1e9 * Double(base.denom) / Double(base.numer))) }
            return
        }
        // Without a destination the events go to the first instrument there is.
        let node = track.instrument?.node as? InstrumentNode ?? instrument ?? engine?.graph.nodes.lazy.compactMap { $0 as? InstrumentNode }.first
        node?.send(message, after: min(max(0, frames - 1), Int(delay / seconds * Double(frames))))
    }

    /// The time at which a beat is played. Zero if that isn't known.
    @objc func hostTime(_ beats: Double) -> UInt64 {
        lock.withLock {
            guard player.isPlaying, let anchor, player.rate > 0 else { return 0 }
            let seconds = (sequence.tempo.seconds(beats) - anchor.seconds) / player.rate, time = AVAudioTime.seconds(forHostTime: anchor.host) + seconds
            return time > 0 ? AVAudioTime.hostTime(forSeconds: time) : 0
        }
    }
    @objc func beats(hostTime: UInt64) -> Double {
        lock.withLock {
            guard player.isPlaying, let anchor else { return -1 }
            let seconds = AVAudioTime.seconds(forHostTime: hostTime) - AVAudioTime.seconds(forHostTime: anchor.host)
            return sequence.tempo.beats(anchor.seconds + seconds * player.rate)
        }
    }
}

private extension InstrumentMessage {
    /// The message as MIDI writes it. Nil for a note between the keys' numbers.
    var bytes: [UInt8]? {
        func low(_ value: Int) -> UInt8 { UInt8(min(max(value, 0), 127)) }
        return switch self {
        case .noteOn(let note, let velocity, let channel): [0x90 | UInt8(channel & 15), low(Int(note)), low(Int(velocity))]
        case .noteOff(let note, let channel): [0x80 | UInt8(channel & 15), low(Int(note)), 64]
        case .controller(let number, let value, let channel): [0xb0 | UInt8(channel & 15), low(number), low(value)]
        case .program(let number, let channel): [0xc0 | UInt8(channel & 15), low(number)]
        case .pressure(let pressure, let channel): [0xd0 | UInt8(channel & 15), low(pressure)]
        case .pitchBend(let value, let channel): [0xe0 | UInt8(channel & 15), low(value & 127), low(value >> 7)]
        }
    }
}
