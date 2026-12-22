import AudioToolbox
import AVFAudioPrivate
import Foundation

/// What a node asks of the mixers it goes to, or of one of them.
@objc(AVFXMixing) final class MixingCore: NSObject {
    private let get: () -> MixSettings, set: (MixSettings) -> Void, lock: () -> NSRecursiveLock?

    init(_ node: GraphNode) { (get, set, lock) = ({ node.settings }, { node.settings = $0 }, { [weak node] in node?.graph?.lock }) }
    init(_ connection: GraphConnection) {
        (get, set, lock) = ({ connection.settings }, { connection.settings = $0 }, { connection.source.graph?.lock })
    }
    /// The settings, by the numbers that the Objective-C side gives them.
    @objc func value(_ index: Int) -> Double {
        let settings = get()
        return switch index {
        case 0: Double(settings.volume)
        case 1: Double(settings.pan)
        case 2: Double(settings.algorithm)
        case 3: Double(settings.sourceMode)
        case 4: Double(settings.inHeadMode)
        case 5: Double(settings.rate)
        case 6: Double(settings.reverb)
        case 7: Double(settings.obstruction)
        case 8: Double(settings.occlusion)
        case 9: Double(settings.position.x)
        case 10: Double(settings.position.y)
        default: Double(settings.position.z)
        }
    }
    @objc func setValue(_ value: Double, at index: Int) {
        let lock = lock()
        lock?.lock()
        defer { lock?.unlock() }
        var settings = get()
        switch index {
        case 0: settings.volume = Float(value)
        case 1: settings.pan = Float(value)
        case 2: settings.algorithm = Int(value)
        case 3: settings.sourceMode = Int(value)
        case 4: settings.inHeadMode = Int(value)
        case 5: settings.rate = Float(value)
        case 6: settings.reverb = Float(value)
        case 7: settings.obstruction = Float(value)
        case 8: settings.occlusion = Float(value)
        case 9: settings.position.x = Float(value)
        case 10: settings.position.y = Float(value)
        default: settings.position.z = Float(value)
        }
        set(settings)
    }
}

/// The part of a node that makes, changes or mixes sound.
@objc(AVFXNode) final class NodeCore: NSObject {
    let node: GraphNode
    @objc weak var owner: AVAudioNode?
    @objc let mixing: MixingCore
    /// The settings of effects by number, as a program set them: they are not held to what an effect can do.
    private var values: [Int: Double] = [:]

    init(_ node: GraphNode, _ values: [Int: Double] = [:]) {
        (self.node, mixing, self.values) = (node, MixingCore(node), values)
        super.init()
        for (index, value) in values { apply(value, at: index) }
    }
    private func locked<Result>(_ body: () -> Result) -> Result { node.graph.map { $0.lock.withLock(body) } ?? body() }

    @objc func value(_ index: Int) -> Double { values[index] ?? 0 }
    @objc func setValue(_ value: Double, at index: Int) {
        values[index] = value
        locked { apply(value, at: index) }
    }
    private func apply(_ value: Double, at index: Int) {
        let number = Float(value), effect = (node as? EffectNode)?.effect
        switch index {
        case 0:
            (node as? EffectNode)?.isBypassed = value != 0
            (node as? TimeNode)?.isBypassed = value != 0
        case 1: (effect as? Echo)?.time = value
        case 2: (effect as? Echo)?.feedback = number
        case 3: (effect as? Echo)?.cutoff = number
        case 4:
            (effect as? Echo)?.mix = number
            (effect as? Reverb)?.mix = number
            (effect as? Distortion)?.mix = number
        case 5: (effect as? Distortion)?.preGain = number
        case 6: (effect as? Equalizer)?.globalGain = number
        case 7: (node as? TimeNode)?.rate = value
        case 8: (node as? TimeNode)?.pitch = pow(2, value / 1200)
        case 9: break
        case 10:
            (node as? MixerNode)?.volume = number
            (node as? EnvironmentNode)?.volume = number
        case 11: (node as? InstrumentNode)?.stereoPan = number
        case 12: (node as? InstrumentNode)?.gain = number
        case 13: (node as? InstrumentNode)?.tuning = number
        case 14:
            (effect as? Reverb)?.preset = Int(value)
            (effect as? Distortion)?.preset = Int(value)
            (node as? EnvironmentNode)?.reverb.preset = Int(value)
        case 20: (node as? EnvironmentNode)?.listener.position.x = number
        case 21: (node as? EnvironmentNode)?.listener.position.y = number
        case 22: (node as? EnvironmentNode)?.listener.position.z = number
        case 23: (node as? EnvironmentNode)?.distance.model = Int(value)
        case 24: (node as? EnvironmentNode)?.distance.reference = number
        case 25: (node as? EnvironmentNode)?.distance.maximum = number
        case 26: (node as? EnvironmentNode)?.distance.rolloff = number
        case 27: (node as? EnvironmentNode)?.hasReverb = value != 0
        case 28: (node as? EnvironmentNode)?.reverbLevel = number
        default: break
        }
    }

    // MARK: Bands and directions

    private var equalizer: Equalizer? { ((node as? EffectNode)?.effect as? Equalizer) ?? (node as? EnvironmentNode)?.reverbFilter }
    @objc var bandCount: Int { equalizer?.bands.count ?? 0 }
    @objc func bandValue(_ index: Int, band: Int) -> Double {
        guard let band = equalizer?.bands[band] else { return 0 }
        return switch index {
        case 0: Double(band.kind.rawValue)
        case 1: Double(band.frequency)
        case 2: Double(band.bandwidth)
        case 3: Double(band.gain)
        default: band.isBypassed ? 1 : 0
        }
    }
    @objc func setBandValue(_ value: Double, at index: Int, band: Int) {
        guard let equalizer else { return }
        locked {
            switch index {
            case 0: equalizer.bands[band].kind = FilterKind(rawValue: Int(value)) ?? .parametric
            case 1: equalizer.bands[band].frequency = Float(value)
            case 2: equalizer.bands[band].bandwidth = Float(value)
            case 3: equalizer.bands[band].gain = Float(value)
            default: equalizer.bands[band].isBypassed = value != 0
            }
        }
    }
    @objc func getOrientation(_ out: UnsafeMutablePointer<AVAudio3DVectorOrientation>, angles: UnsafeMutablePointer<AVAudio3DAngularOrientation>) {
        guard let facing = (node as? EnvironmentNode)?.listener.facing else { return }
        let (f, u, a) = (facing.forward, facing.up, facing.angles)
        out.pointee = AVAudio3DVectorOrientation(forward: .init(x: f.x, y: f.y, z: f.z), up: .init(x: u.x, y: u.y, z: u.z))
        angles.pointee = AVAudio3DAngularOrientation(yaw: a.yaw, pitch: a.pitch, roll: a.roll)
    }
    @objc func setOrientation(_ vectors: UnsafePointer<AVAudio3DVectorOrientation>) {
        let (f, u) = (vectors.pointee.forward, vectors.pointee.up)
        locked { (node as? EnvironmentNode)?.listener.facing = Facing(forward: Vector(f.x, f.y, f.z), up: Vector(u.x, u.y, u.z)) }
    }
    @objc func setAngles(yaw: Float, pitch: Float, roll: Float) {
        locked { (node as? EnvironmentNode)?.listener.facing = Facing(yaw: yaw, pitch: pitch, roll: roll) }
    }
    @objc func reset() { locked { node.reset() } }

    // MARK: Taps

    @objc func hasTap(_ bus: Int) -> Bool { locked { node.taps[bus] != nil } }
    @objc func removeTap(_ bus: Int) { locked { node.taps[bus] = nil } }
    @objc func installTap(_ bus: Int, frames: UInt32, format: AVAudioFormat, handler: @escaping AVAudioNodeTapBlock) {
        // QUIRK: a tap gets at least a tenth of a second at a time, however little it asks for. Observed on macOS 27 with 100 frames.
        // Test: "a tap".
        let rate = format.sampleRate, count = max(Int(frames), Int(rate / 10))
        let tap = GraphTap(frames: count) { samples, time in
            let planes = samples.count == Int(format.channelCount) ? samples : (0..<Int(format.channelCount)).map { samples[min($0, samples.count - 1)] }
            guard let buffer = AVAudioPCMBuffer(planes.precise, format) else { return }
            handler(buffer, AVAudioTime(sampleTime: time, atRate: rate))
        }
        locked { node.taps[bus] = tap }
    }

    // MARK: Playing

    private var player: PlayerNode? { node as? PlayerNode }
    @objc var isPlaying: Bool { locked { player?.isPlaying ?? false } }
    /// Below zero there is no time to start at.
    @objc func play(at time: Int64) { player?.play(at: time < 0 ? nil : time) }
    @objc func pause() { player?.pause() }
    @objc func stop() { player?.stop() }
    @objc func playerTime(_ time: Int64, _ out: UnsafeMutablePointer<Int64>, reversed: Bool) -> Bool {
        guard let found = reversed ? player?.graphTime(time) : player?.playerTime(time) else { return false }
        out.pointee = found
        return true
    }
    @objc func schedule(_ buffer: AVAudioPCMBuffer, format: AVAudioFormat, at time: Int64, options: UInt, done: (() -> Void)?) {
        let source = SampleSource(buffer.samples.planes).converted(from: buffer.format.sampleRate, to: format.sampleRate, channels: Int(buffer.format.channelCount))
        player?.schedule(source, at: time < 0 ? nil : time, options: ScheduleOptions(rawValue: options), done: done)
    }
    @objc func schedule(_ file: FileCore, format: AVAudioFormat, from start: Int64, frames: UInt32, at time: Int64, done: (() -> Void)?) {
        let channels = Int(file.processing.channelCount), count = max(0, min(Int(frames), Int(file.length - start)))
        let source = SampleSource(frames: count) { from, count in
            let samples = file.read(Int(start) + from, count)?.planes ?? silence(channels, 0)
            return samples.map { $0 + [Float](repeating: 0, count: count - $0.count) }
        }
        player?.schedule(source.converted(from: file.processing.sampleRate, to: format.sampleRate, channels: channels), at: time < 0 ? nil : time, options: [], done: done)
    }

    // MARK: Instruments

    private var instrument: InstrumentNode? { node as? InstrumentNode }
    @objc func start(note: Float, velocity: Float, channel: Int) { instrument?.send(.noteOn(note: note, velocity: velocity, channel: channel)) }
    @objc func stop(note: Float, channel: Int) { instrument?.send(.noteOff(note: note, channel: channel)) }
    @objc func sendMIDI(_ status: UInt8, _ data1: UInt8, _ data2: UInt8) {
        if let message = InstrumentMessage(status: status, data1, data2) { instrument?.send(message) }
    }
    @objc func load(_ files: [URL]) -> OSStatus {
        var recordings: [InstrumentSample] = []
        for url in files {
            do {
                let file = try SoundFileReader(url), samples = try file.read(from: 0, frames: file.length).planes
                recordings.append(InstrumentSample(samples: samples, rate: file.format.sampleRate, note: InstrumentSample.note(named: url.deletingPathExtension().lastPathComponent)))
            } catch {
                return OSStatus(truncatingIfNeeded: (error as? SoundFileError)?.rawValue ?? SoundFileError.unknownKind.rawValue)
            }
        }
        locked { instrument?.recordings = recordings }
        return noErr
    }
}

/// A node of a kind that needs nothing from the program, by the numbers in Internal.h.
@_cdecl("AVFXMakeNode")
func makeNode(_ kind: Int, _ extra: Int) -> UnsafeMutableRawPointer {
    let core: NodeCore
    switch kind {
    case 0: core = NodeCore(MixerNode(), [10: 1])
    case 1: core = NodeCore(PlayerNode())
    case 2: core = NodeCore(EnvironmentNode(), [10: 1, 23: 2, 24: 1, 25: 100_000, 26: 1])
    case 3: core = NodeCore(EffectNode(Echo()), [1: 1, 2: 50, 3: 15_000, 4: 50])
    case 4: core = NodeCore(EffectNode(Reverb()), [4: 100])
    case 5: core = NodeCore(EffectNode(Distortion()), [5: Double(Float(-0.9)), 4: Double(Float(44.6))])
    case 6: core = NodeCore(EffectNode(Equalizer(bands: extra)))
    case 7: core = NodeCore(TimeNode(isTape: true), [7: 1])
    case 8: core = NodeCore(TimeNode(isTape: false), [7: 1, 9: 8])
    default: core = NodeCore(InstrumentNode())
    }
    return Unmanaged.passRetained(core).toOpaque()
}

@_cdecl("AVFXMakeSourceNode")
func makeSourceNode(_ format: AVAudioFormat?, _ block: @escaping AVAudioSourceNodeRenderBlock) -> UnsafeMutableRawPointer {
    let node = SourceNode(shape: format?.shape) { frames, time, shape in
        let format = format ?? .processing(shape)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frames)) else { return silence(shape.channels, frames) }
        buffer.frameLength = AVAudioFrameCount(frames)
        var isSilent = ObjCBool(false), time = stamp(time)
        guard block(&isSilent, &time, AVAudioFrameCount(frames), buffer.mutableAudioBufferList) == noErr, !isSilent.boolValue else { return silence(shape.channels, frames) }
        return buffer.samples.planes
    }
    return Unmanaged.passRetained(NodeCore(node)).toOpaque()
}
@_cdecl("AVFXMakeSinkNode")
func makeSinkNode(_ block: @escaping AVAudioSinkNodeReceiverBlock) -> UnsafeMutableRawPointer {
    final class Shape { var format: AVAudioFormat? }
    let known = Shape()
    let node = SinkNode { samples, time in
        guard let connection = samples.first else { return }
        if known.format?.channelCount != AVAudioChannelCount(samples.count) { known.format = .processing(BusShape(rate: 44100, channels: samples.count)) }
        guard let format = known.format, let buffer = AVAudioPCMBuffer(samples.precise, format) else { return }
        var time = stamp(time)
        _ = block(&time, AVAudioFrameCount(connection.count), buffer.audioBufferList)
    }
    return Unmanaged.passRetained(NodeCore(node)).toOpaque()
}
