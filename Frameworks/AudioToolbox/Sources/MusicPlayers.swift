import AudioToolboxPrivate
import Foundation

/// Sends messages to endpoints of Core MIDI. Whoever has an endpoint has loaded that framework, so that its functions are there by then.
private enum EndpointSender {
    private typealias MakeClient = @convention(c) (CFString, UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt32>) -> OSStatus
    private typealias MakePort = @convention(c) (UInt32, CFString, UnsafeMutablePointer<UInt32>) -> OSStatus
    private typealias Send = @convention(c) (UInt32, UInt32, UnsafeRawPointer) -> OSStatus
    private static let port: (id: UInt32, send: Send)? = {
        func function<Function>(_ name: String, _: Function.Type) -> Function? { dlsym(UnsafeMutableRawPointer(bitPattern: -2), name).map { unsafeBitCast($0, to: Function.self) } }
        guard let makeClient = function("MIDIClientCreate", MakeClient.self), let makePort = function("MIDIOutputPortCreate", MakePort.self), let send = function("MIDISend", Send.self) else { return nil }
        var client: UInt32 = 0, port: UInt32 = 0
        guard makeClient("MusicPlayer" as CFString, nil, nil, &client) == noErr, makePort(client, "MusicPlayer" as CFString, &port) == noErr else { return nil }
        return (port, send)
    }()
    static func prepare() { _ = port }
    static func send(_ message: [UInt8], to endpoint: UInt32, at host: UInt64) {
        guard let port, !message.isEmpty, message.count <= 0xffff else { return }
        // A list with one packet: how many there are, its time, its length and its bytes.
        let list = raw(UInt32(1)) + raw(host) + raw(UInt16(message.count)) + message
        list.withUnsafeBytes { _ = port.send(port.id, endpoint, $0.baseAddress!) }
    }
}

/// What a `MusicPlayer` stands for. The graph of the sequence tells it how time goes by: with each slice of sound that the output asks for,
/// it sends what happens in that slice to the units. So it keeps to the sound, also when that is rendered faster than it is heard.
final class PlayerObject: @unchecked Sendable {
    private struct Ending { let beat: Double, end: (UInt32) -> Void }
    private let lock = NSRecursiveLock()
    private var sequence: SequenceObject?, graph: GraphObject?, output: ComponentInstance?
    private var position = 0.0, next = 0.0, rate = 1.0, isPlaying = false, renderedAt: UInt64 = 0, endings: [Ending] = []
    private var context: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }

    private func locked<Result>(_ body: () throws -> Result) rethrows -> Result { try lock.withLock(body) }
    private func present() throws -> SequenceObject {
        guard let sequence else { throw MusicError.noSequence }
        return sequence
    }
    var current: SequenceObject { get throws { try locked { try present() } } }
    func set(_ sequence: SequenceObject?) throws {
        try locked {
            guard !isPlaying else { throw MusicError.playerState }
            self.sequence?.lock.withLock { self.sequence!.players -= 1 }
            sequence?.lock.withLock { sequence!.players += 1 }
            // The player needs it for as long as it has it, and it can't be disposed of before.
            self.sequence = sequence
            (position, next) = (0, 0)
        }
    }
    func dispose() {
        try? stop()
        try? set(nil)
    }

    /// Makes the graph ready, so that it can start at once.
    func prepare() throws {
        try locked {
            let sequence = try present(), graph: GraphObject = try object(try sequence.lock.withLock { try sequence.anyGraph() })
            try graph.open()
            try graph.initialize()
            guard let output = graph.output else { throw GraphError.noNode }
            (self.graph, self.output) = (graph, output)
            if sequence.tracks.contains(where: { if case .endpoint = $0.destination { true } else { false } }) { EndpointSender.prepare() }
        }
    }
    func start() throws {
        let graph = try locked { () -> GraphObject? in
            _ = try present()
            guard !isPlaying else { return nil }
            try prepare()
            (isPlaying, renderedAt, next) = (true, HostClock.now, position)
            catchUp()
            return self.graph
        }
        // The first slice may be asked for before these return, on another thread.
        guard let graph else { return }
        do {
            try graph.addNotification(Self.function, context)
            try graph.start()
        } catch {
            try? graph.removeNotification(Self.function, context)
            locked { isPlaying = false }
            throw error
        }
    }
    func stop() throws {
        let graph = try locked { () -> GraphObject? in
            _ = try present()
            guard isPlaying else { return nil }
            isPlaying = false
            position = next
            endNotes()
            return self.graph
        }
        try graph?.stop()
        try graph?.removeNotification(Self.function, context)
    }

    // MARK: Time

    var time: Double { locked { position } }
    func setTime(_ beats: Double) {
        locked {
            guard sequence != nil else { return }
            (position, next) = (beats, beats)
            guard isPlaying else { return }
            endNotes()
            renderedAt = HostClock.now
            catchUp()
        }
    }
    var speed: Double { locked { rate } }
    func setSpeed(_ rate: Double) throws {
        guard rate > 0, rate.isFinite else { throw AudioError.parameter }
        locked { self.rate = rate }
    }
    var playing: Bool { locked { isPlaying } }
    private func tempo() throws -> TempoMap {
        guard isPlaying else { throw MusicError.playerState }
        let sequence = try present()
        return sequence.lock.withLock { sequence.piece.tempo }
    }
    func host(_ beats: Double) throws -> UInt64 {
        try locked {
            let tempo = try tempo(), delay = (tempo.seconds(beats) - tempo.seconds(position)) / rate
            return delay >= 0 ? renderedAt &+ HostClock.ticks(delay) : renderedAt &- min(renderedAt, HostClock.ticks(-delay))
        }
    }
    func beats(_ host: UInt64) throws -> Double {
        try locked {
            let tempo = try tempo(), passed = host >= renderedAt ? HostClock.seconds(host - renderedAt) : -HostClock.seconds(renderedAt - host)
            return tempo.beats(tempo.seconds(position) + passed * rate)
        }
    }

    // MARK: What happens

    private static let function: AURenderCallback = { context, flags, time, bus, frames, _ in
        guard flags.pointee.contains(.unitRenderAction_PreRender), bus == 0 else { return noErr }
        Unmanaged<PlayerObject>.fromOpaque(context).takeUnretainedValue().advance(Int(frames), time.pointee)
        return noErr
    }
    private func advance(_ frames: Int, _ time: AudioTimeStamp) {
        locked {
            guard isPlaying, let sequence, let format = output?.value(8, 2, of: AudioStreamBasicDescription.self), format.mSampleRate > 0 else { return }
            sequence.lock.withLock {
                let tempo = sequence.piece.tempo, from = next, start = tempo.seconds(from), step = rate / format.mSampleRate, to = tempo.beats(start + Double(frames) * step)
                (position, renderedAt) = (from, time.mFlags.contains(.hostTimeValid) ? time.mHostTime : HostClock.now)
                func frame(_ beat: Double) -> UInt32 { UInt32(max(0, min(Double(frames - 1), (tempo.seconds(beat) - start) / step))) }
                // What ends comes before what begins at the same time.
                end(before: to, frame)
                for heard in sequence.piece.heard(from: from, to: to) {
                    guard let track = sequence.tracks.first(where: { $0.track === heard.track }) else { continue }
                    let host = renderedAt &+ HostClock.ticks((tempo.seconds(heard.beat) - start) / rate)
                    send(heard.event, at: heard.beat, of: track, frame(heard.beat), host, slice: (from, to))
                }
                end(before: to, frame)
                next = to
            }
        }
    }
    private func end(before beat: Double, _ frame: (Double) -> UInt32) {
        let done = endings.filter { $0.beat < beat }
        endings.removeAll { $0.beat < beat }
        for ending in done { ending.end(frame(ending.beat)) }
    }
    private func endNotes() {
        let all = endings
        endings = []
        for ending in all { ending.end(0) }
    }
    /// What was set before the place where it starts counts there, too. Only the notes are left out.
    private func catchUp() {
        guard let sequence, position > 0 else { return }
        sequence.lock.withLock {
            for heard in sequence.piece.heard(from: 0, to: position) where heard.event.duration == 0 {
                guard let track = sequence.tracks.first(where: { $0.track === heard.track }) else { continue }
                send(heard.event, at: heard.beat, of: track, 0, renderedAt, slice: (position, position))
            }
        }
    }

    private func send(_ event: TrackEvent, at beat: Double, of track: TrackObject, _ frame: UInt32, _ host: UInt64, slice: (Double, Double)) {
        typealias Kind = TrackEvent.Kind
        let bytes = event.bytes
        if event.type == Kind.user {
            guard let callback = track.sequence.callback else { return }
            typealias Function = @convention(c) (UnsafeMutableRawPointer?, OpaquePointer, OpaquePointer, Double, UnsafeRawPointer, Double, Double) -> Void
            let memory = UnsafeMutableRawPointer.allocate(byteCount: max(16, bytes.count), alignment: 16)
            defer { memory.deallocate() }
            bytes.withUnsafeBytes { memory.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
            return unsafeBitCast(callback.function, to: Function.self)(callback.context, track.sequence.handle, track.handle, beat, memory, slice.0, slice.1)
        }
        func ends(_ end: @escaping (UInt32) -> Void) { endings.append(Ending(beat: beat + max(0, event.duration), end: end)) }
        if case .endpoint(let endpoint) = track.destination {
            switch event.type {
            case Kind.note:
                EndpointSender.send([0x90 | bytes[0] & 15, bytes[1], bytes[2]], to: endpoint, at: host)
                ends { _ in EndpointSender.send([0x80 | bytes[0] & 15, bytes[1], bytes[3]], to: endpoint, at: 0) }
            case Kind.channel: EndpointSender.send([bytes[0], bytes[1]] + ([12, 13].contains(bytes[0] >> 4) ? [] : [bytes[2]]), to: endpoint, at: host)
            case Kind.raw: EndpointSender.send(Array(bytes.dropFirst(4)), to: endpoint, at: host)
            default: break
            }
            return
        }
        var node = graph?.instrument
        if case .node(let chosen) = track.destination { node = chosen }
        guard let node, let unit = graph?.unit(at: node) else { return }
        func midi(_ status: UInt8, _ first: UInt8, _ second: UInt8, _ frame: UInt32) { try? unit.midi(UInt32(status), UInt32(first), UInt32(second), frame) }
        switch event.type {
        case Kind.note:
            midi(0x90 | bytes[0] & 15, bytes[1], bytes[2], frame)
            ends { midi(0x80 | bytes[0] & 15, bytes[1], bytes[3], $0) }
        case Kind.channel: midi(bytes[0], bytes[1], bytes[2], frame)
        case Kind.raw:
            let data = Array(bytes.dropFirst(4))
            if data.count <= 3, let status = data.first, (0x80..<0xf0).contains(status) {
                midi(status, data.count > 1 ? data[1] : 0, data.count > 2 ? data[2] : 0, frame)
            } else if unit.can(Int16(kMusicDeviceSysExSelect)) { _ = MusicDeviceSysEx(unit.handle, data, UInt32(data.count)) }
        case Kind.extendedNote:
            guard let instrument: UInt32 = try? plain(bytes), let group: UInt32 = try? plain(Array(bytes[4...])), let pitch: Float = try? plain(Array(bytes[16...])),
                  let velocity: Float = try? plain(Array(bytes[20...])) else { return }
            if unit.can(Int16(kMusicDeviceStartNoteSelect)) {
                var note: NoteInstanceID = 0
                let status = Array(bytes[12...]).withUnsafeBytes { MusicDeviceStartNote(unit.handle, instrument, group, &note, frame, $0.baseAddress!.assumingMemoryBound(to: MusicDeviceNoteParams.self)) }
                if status == noErr { ends { _ = MusicDeviceStopNote(unit.handle, group, note, $0) } }
            } else {
                // A unit that knows only the messages of MIDI plays the nearest key.
                let key = UInt8(max(0, min(127, pitch.rounded()))), channel = UInt8(group & 15)
                midi(0x90 | channel, key, UInt8(max(0, min(127, velocity))), frame)
                ends { midi(0x80 | channel, key, 0, $0) }
            }
        case Kind.parameter:
            guard let words: (UInt32, UInt32, UInt32, Float) = try? plain(bytes) else { return }
            try? unit.setParameter(words.0, words.1, words.2, words.3, frame)
        case Kind.control:
            guard let words: (UInt32, UInt32, Float) = try? plain(bytes) else { return }
            try? unit.setParameter(words.1, 4, words.0, words.2, frame)
        case Kind.preset:
            guard let words: (UInt32, UInt32) = try? plain(bytes) else { return }
            try? unit.setProperty(UInt32(kAudioUnitProperty_ClassInfo), words.0, words.1, Array(bytes[8...]), 8)
        default: break
        }
    }
}

private func player(_ reference: MusicPlayer?) throws -> PlayerObject { try object(reference) }
private func give<Value>(_ target: UnsafeMutablePointer<Value>?, _ value: @autoclosure () throws -> Value) throws {
    guard let target else { throw AudioError.parameter }
    target.pointee = try value()
}

@_cdecl("NewMusicPlayer") public func newPlayer(_ result: UnsafeMutablePointer<MusicPlayer?>?) -> OSStatus { status { try give(result, reference(PlayerObject())) } }
@_cdecl("DisposeMusicPlayer")
public func disposePlayer(_ player: MusicPlayer?) -> OSStatus {
    status {
        try AudioToolbox.player(player).dispose()
        try dispose(player, PlayerObject.self)
    }
}
@_cdecl("MusicPlayerSetSequence")
public func setSequence(_ player: MusicPlayer?, _ sequence: MusicSequence?) -> OSStatus { status { try AudioToolbox.player(player).set(try sequence.map { try object($0) }) } }
@_cdecl("MusicPlayerGetSequence")
public func sequence(ofPlayer player: MusicPlayer?, _ sequence: UnsafeMutablePointer<MusicSequence?>?) -> OSStatus { status { try give(sequence, try AudioToolbox.player(player).current.handle) } }
@_cdecl("MusicPlayerSetTime") public func setPlayerTime(_ player: MusicPlayer?, _ beats: Double) -> OSStatus { status { try AudioToolbox.player(player).setTime(beats) } }
@_cdecl("MusicPlayerGetTime") public func playerTime(_ player: MusicPlayer?, _ beats: UnsafeMutablePointer<Double>?) -> OSStatus { status { try give(beats, try AudioToolbox.player(player).time) } }
@_cdecl("MusicPlayerGetHostTimeForBeats")
public func hostTime(_ player: MusicPlayer?, _ beats: Double, _ host: UnsafeMutablePointer<UInt64>?) -> OSStatus { status { try give(host, try AudioToolbox.player(player).host(beats)) } }
@_cdecl("MusicPlayerGetBeatsForHostTime")
public func beats(_ player: MusicPlayer?, _ host: UInt64, _ beats: UnsafeMutablePointer<Double>?) -> OSStatus { status { try give(beats, try AudioToolbox.player(player).beats(host)) } }
@_cdecl("MusicPlayerPreroll") public func prepare(_ player: MusicPlayer?) -> OSStatus { status { try AudioToolbox.player(player).prepare() } }
@_cdecl("MusicPlayerStart") public func startPlayer(_ player: MusicPlayer?) -> OSStatus { status { try AudioToolbox.player(player).start() } }
@_cdecl("MusicPlayerStop") public func stopPlayer(_ player: MusicPlayer?) -> OSStatus { status { try AudioToolbox.player(player).stop() } }
@_cdecl("MusicPlayerIsPlaying")
public func isPlaying(_ player: MusicPlayer?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { status { try give(result, DarwinBoolean(try AudioToolbox.player(player).playing)) } }
@_cdecl("MusicPlayerSetPlayRateScalar") public func setPlayerRate(_ player: MusicPlayer?, _ rate: Double) -> OSStatus { status { try AudioToolbox.player(player).setSpeed(rate) } }
@_cdecl("MusicPlayerGetPlayRateScalar") public func playerRate(_ player: MusicPlayer?, _ rate: UnsafeMutablePointer<Double>?) -> OSStatus { status { try give(rate, try AudioToolbox.player(player).speed) } }
