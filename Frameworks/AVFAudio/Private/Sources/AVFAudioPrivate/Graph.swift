import Foundation

/// The rate and the channels of what goes over a connection.
public struct BusShape: Hashable, Sendable {
    public var rate: Double, channels: Int
    public init(rate: Double, channels: Int) { (self.rate, self.channels) = (rate, channels) }
}

/// The way from an output of a node to an input of another.
public final class GraphConnection {
    public let source: GraphNode, sourceBus: Int, destination: GraphNode, destinationBus: Int, shape: BusShape
    /// What the source asks of this one mixer.
    public var settings: MixSettings
    var ramp = GainRamp(), resampler: Resampler?, mufflers = (Muffler(), Muffler())
    fileprivate var waiting: Planes

    init(_ source: GraphNode, _ sourceBus: Int, _ destination: GraphNode, _ destinationBus: Int, _ shape: BusShape) {
        (self.source, self.sourceBus, self.destination, self.destinationBus, self.shape) = (source, sourceBus, destination, destinationBus, shape)
        settings = source.settings
        waiting = silence(shape.channels, 0)
    }

    /// The next samples. When a node goes to several others, all of them get the same ones.
    func pull(_ frames: Int) -> Planes {
        while (waiting.first?.count ?? frames) < frames {
            let made = source.make(frames - waiting[0].count, bus: sourceBus, shape: shape)
            for other in source.outputs[sourceBus] ?? [] {
                for channel in other.waiting.indices { other.waiting[channel] += channel < made.count ? made[channel] : [Float](repeating: 0, count: made.first?.count ?? 0) }
            }
        }
        if (waiting.first?.count ?? 0) == frames {
            defer { waiting = silence(shape.channels, 0) }
            return waiting
        }
        let out = waiting.map { Array($0.prefix(frames)) }
        for channel in waiting.indices { waiting[channel].removeFirst(frames) }
        return out
    }
    /// The next samples at a rate other than the connection's, or read faster or slower.
    func pull(_ frames: Int, rate: Double, speed: Double = 1) -> Planes {
        let step = shape.rate / rate * speed
        guard step != 1 || resampler != nil else { return pull(frames) }
        if resampler == nil { resampler = Resampler(channels: shape.channels, step: step) }
        resampler!.step = step
        let missing = resampler!.shortage(for: frames)
        if missing > 0 { resampler!.push(pull(missing).precise) }
        return resampler!.pull(frames).planes
    }
    func reset() {
        waiting = silence(shape.channels, 0)
        resampler = nil
        ramp.reset()
    }
}

/// Something that listens to what an output of a node makes.
public final class GraphTap {
    let frames: Int, handler: (Planes, Int64) -> Void
    private var held: Planes = [], start: Int64 = 0

    /// The handler gets blocks of at least so many frames, and when each started.
    public init(frames: Int, handler: @escaping (Planes, Int64) -> Void) { (self.frames, self.handler) = (max(1, frames), handler) }

    func hear(_ samples: Planes, at time: Int64, queue: DispatchQueue) {
        if held.isEmpty { (held, start) = (silence(samples.count, 0), time) }
        for channel in held.indices { held[channel] += samples[channel] }
        while held[0].count >= frames {
            let (block, at) = (held.map { Array($0.prefix(frames)) }, start)
            // Only the queue calls it, one block after the other.
            nonisolated(unsafe) let handler = handler
            for channel in held.indices { held[channel].removeFirst(frames) }
            start += Int64(frames)
            queue.async { handler(block, at) }
        }
    }
}

/// Something that makes, changes, mixes or takes sound. A graph of them works from the end: each asks the ones before it.
open class GraphNode {
    public fileprivate(set) weak var graph: Graph?
    public fileprivate(set) var inputs: [Int: GraphConnection] = [:], outputs: [Int: [GraphConnection]] = [:]
    /// What the node asks of every mixer it goes to.
    public var settings = MixSettings() {
        didSet { for connection in outputs.values.joined() { connection.settings = settings } }
    }
    public var taps: [Int: GraphTap] = [:]
    /// How many frames each output made.
    fileprivate var made: [Int: Int64] = [:]
    fileprivate var cycle: Int64 = -1

    public init() {}

    /// The next samples of an output, in the shape of what they go over.
    open func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes { silence(shape.channels, frames) }
    /// Forgets the sound that is still under way in the node.
    open func reset() {}

    final func make(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        let samples = render(frames, bus: bus, shape: shape)
        if let graph {
            cycle = graph.time
            taps[bus]?.hear(samples, at: graph.time + (made[bus] ?? 0), queue: graph.queue)
        }
        made[bus, default: 0] += Int64(frames)
        return samples
    }
    fileprivate func startCycle() { made = [:] }
    func resetAll() {
        reset()
        for connection in inputs.values { connection.reset() }
    }
}

/// Nodes and the ways between them. Whoever renders does it on one thread; everything else may come from others.
public final class Graph {
    public let lock = NSRecursiveLock()
    /// Where a program's handlers are called.
    public let queue = DispatchQueue(label: "avfaudio.callbacks")
    public private(set) var nodes: [GraphNode] = []
    /// How many frames were rendered.
    public private(set) var time: Int64 = 0
    /// The last node, which the rendering starts from.
    public let output: GraphNode
    /// Things that need to know that time goes on, before each block: how many frames there are, and in how many seconds.
    public var clocks: [ObjectIdentifier: (Int, Double) -> Void] = [:]

    public init(output: GraphNode) {
        self.output = output
        attach(output)
    }

    public func attach(_ node: GraphNode) {
        lock.withLock {
            guard node.graph !== self else { return }
            node.graph?.detach(node)
            nodes.append(node)
            node.graph = self
        }
    }
    public func detach(_ node: GraphNode) {
        lock.withLock {
            guard node.graph === self else { return }
            for connection in Array(node.inputs.values) + node.outputs.values.joined() { disconnect(connection) }
            nodes.removeAll { $0 === node }
            node.graph = nil
        }
    }
    /// Makes ways from an output, in place of the ones it had and of what the inputs were connected to.
    public func connect(_ source: GraphNode, bus: Int, to destinations: [(node: GraphNode, bus: Int)], shape: BusShape) {
        lock.withLock {
            let old = source.outputs[bus] ?? []
            for connection in old { disconnect(connection) }
            for destination in destinations {
                if let taken = destination.node.inputs[destination.bus] { disconnect(taken) }
                let connection = GraphConnection(source, bus, destination.node, destination.bus, shape)
                // What was asked of this mixer before still holds.
                if let before = old.first(where: { $0.destination === destination.node && $0.destinationBus == destination.bus }) { connection.settings = before.settings }
                source.outputs[bus, default: []].append(connection)
                destination.node.inputs[destination.bus] = connection
            }
        }
    }
    public func disconnect(_ connection: GraphConnection) {
        lock.withLock {
            connection.source.outputs[connection.sourceBus]?.removeAll { $0 === connection }
            if connection.source.outputs[connection.sourceBus]?.isEmpty == true { connection.source.outputs[connection.sourceBus] = nil }
            if connection.destination.inputs[connection.destinationBus] === connection { connection.destination.inputs[connection.destinationBus] = nil }
        }
    }

    /// The next frames of what comes out at the end.
    public func render(_ frames: Int, shape: BusShape) -> Planes {
        lock.withLock {
            for node in nodes { node.startCycle() }
            for clock in clocks.values { clock(frames, Double(frames) / shape.rate) }
            let out = output.render(frames, bus: 0, shape: shape)
            // Nodes that take sound in, and ones that only somebody's tap listens to, are asked too.
            for node in nodes where node !== output {
                if let sink = node as? SinkNode {
                    sink.take(frames, rate: shape.rate)
                } else if node.cycle != time {
                    for bus in node.taps.keys where node.outputs[bus] == nil {
                        _ = node.make(frames, bus: bus, shape: node.tapShape(bus) ?? shape)
                    }
                }
            }
            time += Int64(frames)
            return out
        }
    }
    public func reset() { lock.withLock { for node in nodes { node.resetAll() } } }
}

extension GraphNode {
    /// The shape of an output that goes nowhere: that of what the node makes by itself.
    fileprivate func tapShape(_ bus: Int) -> BusShape? { (self as? SourceNode)?.shape ?? (self as? PlayerNode)?.shape }
}

/// The end of a graph. It gives what comes in as it is; channels that there is no room for are left out.
public final class OutputNode: GraphNode {
    public override func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        guard let input = inputs[0] else { return silence(shape.channels, frames) }
        let samples = input.pull(frames, rate: shape.rate)
        if samples.count == 1, shape.channels > 1 { return Planes(repeating: samples[0], count: shape.channels) }
        return (0..<shape.channels).map { $0 < samples.count ? samples[$0] : [Float](repeating: 0, count: frames) }
    }
}

/// Adds up what comes in.
public final class MixerNode: GraphNode {
    public var volume: Float = 1

    public override func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        var out = silence(shape.channels, frames)
        for (_, input) in inputs.sorted(by: { $0.key < $1.key }) {
            let samples = input.pull(frames, rate: shape.rate)
            let gains = input.settings.gains(from: samples.count, to: shape.channels).map { $0 * max(0, volume) }
            input.ramp.mix(samples, into: &out, gains: gains, rate: shape.rate)
        }
        return out
    }
}

/// Adds up what comes in as somebody hears it who stands among it.
public final class EnvironmentNode: GraphNode {
    public var volume: Float = 1, listener = Listener(), distance = DistanceModel()
    public var hasReverb = false, reverbLevel: Float = 0
    public let reverb = Reverb(), reverbFilter = Equalizer(bands: 1)

    public override init() {
        super.init()
        reverbFilter.bands[0].frequency = 800
        reverbFilter.bands[0].bandwidth = 3
        reverbFilter.bands[0].isBypassed = false
    }
    public override func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        var out = silence(shape.channels, frames), room = silence(shape.channels, frames)
        for (_, input) in inputs.sorted(by: { $0.key < $1.key }) {
            let settings = input.settings
            var samples = input.pull(frames, rate: shape.rate, speed: Double(min(max(settings.rate, 0.5), 2)))
            var gains: [Float]
            // Only a single channel is a point in space, unless every channel is asked to be one. 5 lets a sound through as it is.
            let isPoint = settings.sourceMode != 1 && settings.algorithm != 5 && (samples.count == 1 || settings.sourceMode == 2)
            if isPoint, shape.channels > 1 {
                if samples.count > 1 { samples = [(0..<frames).map { frame in samples.reduce(0) { $0 + $1[frame] } / Float(samples.count) }] }
                let place = listener.pan(settings.position), gain = distance.gain(place.distance) * max(0, settings.volume)
                gains = [Float](repeating: 0, count: shape.channels)
                (gains[0], gains[1]) = (place.left * gain, place.right * gain)
                input.mufflers.0.process(&samples[0], decibels: settings.obstruction, rate: shape.rate)
                input.mufflers.1.process(&samples[0], decibels: settings.occlusion, rate: shape.rate)
            } else {
                gains = settings.gains(from: samples.count, to: shape.channels)
            }
            gains = gains.map { $0 * max(0, volume) }
            if hasReverb, settings.reverb > 0 {
                let part = min(settings.reverb, 1)
                for channel in room.indices {
                    let source = samples[min(channel, samples.count - 1)]
                    for frame in 0..<frames { room[channel][frame] += source[frame] * part * 0.5 }
                }
            }
            input.ramp.mix(samples, into: &out, gains: gains, rate: shape.rate)
        }
        if hasReverb {
            reverb.process(&room, rate: shape.rate)
            reverbFilter.process(&room, rate: shape.rate)
            let level = Float(pow(10, Double(min(max(reverbLevel, -40), 40)) / 20))
            for channel in out.indices { for frame in 0..<frames { out[channel][frame] += room[channel][frame] * level } }
        }
        return out
    }
    public override func reset() { reverb.reset() }
}

/// Changes what comes in with an effect.
public final class EffectNode: GraphNode {
    public let effect: any SoundEffect
    public var isBypassed = false
    public init(_ effect: any SoundEffect) { self.effect = effect }

    public override func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        guard let input = inputs[0] else { return silence(shape.channels, frames) }
        var samples = fit(input.pull(frames, rate: shape.rate), shape.channels)
        if !isBypassed { effect.process(&samples, rate: shape.rate) }
        return samples
    }
    public override func reset() { effect.reset() }
}

/// As many channels as are wanted, from the ones there are.
func fit(_ samples: Planes, _ channels: Int) -> Planes {
    guard samples.count != channels, let first = samples.first else { return samples }
    if samples.count == 1 { return Planes(repeating: first, count: channels) }
    return (0..<channels).map { $0 < samples.count ? samples[$0] : [Float](repeating: 0, count: first.count) }
}

/// Reads what comes in at another speed, at another pitch or both.
public final class TimeNode: GraphNode {
    /// How fast the sound goes by, and how much higher it is, as a factor.
    public var rate = 1.0, pitch = 1.0
    /// Whether the pitch follows the speed, as with a tape.
    public let isTape: Bool
    public var isBypassed = false
    private var stretcher: TimeStretcher?, resampler: Resampler?

    public init(isTape: Bool) { self.isTape = isTape }

    public override func render(_ frames: Int, bus: Int, shape: BusShape) -> Planes {
        guard let input = inputs[0] else { return silence(shape.channels, frames) }
        let rate = isBypassed ? 1 : min(max(self.rate, isTape ? 0.25 : 1.0 / 32), isTape ? 4 : 32), pitch = isBypassed ? 1 : min(max(self.pitch, 0.25), 4)
        // Until something is changed the sound goes through as it is.
        if rate == 1, pitch == 1, resampler == nil { return fit(input.pull(frames, rate: shape.rate), shape.channels) }
        if resampler == nil { resampler = Resampler(channels: shape.channels, step: 1) }
        resampler!.step = isTape ? rate : pitch
        if !isTape {
            if stretcher == nil { stretcher = TimeStretcher(channels: shape.channels, rate: 1, sampleRate: shape.rate) }
            stretcher!.rate = rate / pitch
        }
        while resampler!.shortage(for: frames) > 0 {
            if isTape {
                resampler!.push(fit(input.pull(resampler!.shortage(for: frames), rate: shape.rate), shape.channels).precise)
            } else if let piece = stretcher!.pull() {
                resampler!.push(piece.precise)
            } else {
                stretcher!.push(fit(input.pull(512, rate: shape.rate), shape.channels))
            }
        }
        return resampler!.pull(frames).planes
    }
    public override func reset() { (stretcher, resampler) = (nil, nil) }
}

/// Makes sound with somebody's function: a program's, or a device's that hears something.
public final class SourceNode: GraphNode {
    public let shape: BusShape?
    /// Gets a number of frames, the time, and what is wanted.
    public var maker: ((Int, Int64, BusShape) -> Planes)?
    private var resampler: Resampler?

    public init(shape: BusShape?, maker: ((Int, Int64, BusShape) -> Planes)?) { (self.shape, self.maker) = (shape, maker) }

    public override func render(_ frames: Int, bus: Int, shape wanted: BusShape) -> Planes {
        guard let maker else { return silence(wanted.channels, frames) }
        let own = shape ?? wanted, time = graph?.time ?? 0
        guard own.rate != wanted.rate else { return fit(maker(frames, time, own), wanted.channels) }
        if resampler == nil { resampler = Resampler(channels: own.channels, step: own.rate / wanted.rate) }
        let missing = resampler!.shortage(for: frames)
        if missing > 0 { resampler!.push(maker(missing, time, own).precise) }
        return fit(resampler!.pull(frames).planes, wanted.channels)
    }
    public override func reset() { resampler = nil }
}

/// Hands what comes in to somebody.
public final class SinkNode: GraphNode {
    private let taker: (Planes, Int64) -> Void
    public init(taker: @escaping (Planes, Int64) -> Void) { self.taker = taker }
    func take(_ frames: Int, rate: Double) {
        guard let input = inputs[0] else { return }
        taker(input.pull(frames, rate: input.shape.rate), graph?.time ?? 0)
    }
}
