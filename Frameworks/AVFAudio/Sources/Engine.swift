import AudioToolbox
import AVFAudioPrivate
import Foundation

/// The graph behind an engine, and what makes it run: a device, or a program that asks for its sound.
@objc(AVFXEngine) final class EngineCore: NSObject {
    let graph: Graph
    @objc let output: NodeCore, input: NodeCore
    @objc private(set) var hostTime: UInt64 = 0
    private let source: SourceNode
    private var stream: AudioStream?, microphone: AudioStream?
    /// Set by an input block of the program that had nothing to give.
    private var isDry = false
    /// Called after each block that went to a device.
    @objc var isIdle = true

    override init() {
        let node = OutputNode()
        (graph, output) = (Graph(output: node), NodeCore(node))
        source = SourceNode(shape: nil, maker: nil)
        input = NodeCore(source)
    }

    // MARK: Nodes

    @objc func attach(_ node: NodeCore) { graph.attach(node.node) }
    @objc func detach(_ node: NodeCore) { graph.detach(node.node) }
    private func core(_ node: GraphNode) -> NodeCore? { cores.object(forKey: node) }
    private let cores = NSMapTable<GraphNode, NodeCore>.weakToWeakObjects()

    @objc func connect(_ node: NodeCore, bus: Int, to nodes: [NodeCore], buses: [NSNumber], format: AVAudioFormat) {
        for known in [node] + nodes { cores.setObject(known, forKey: known.node) }
        (node.node as? PlayerNode)?.shape = format.shape
        graph.connect(node.node, bus: bus, to: zip(nodes, buses).map { ($0.node, $1.intValue) }, shape: format.shape)
    }
    @objc func disconnectInput(_ node: NodeCore, bus: Int) {
        for connection in node.node.inputs.values where bus < 0 || connection.destinationBus == bus { graph.disconnect(connection) }
    }
    @objc func disconnectOutput(_ node: NodeCore, bus: Int) {
        for connection in node.node.outputs.values.joined() where bus < 0 || connection.sourceBus == bus { graph.disconnect(connection) }
    }
    /// Where an input comes from: nil if it is free.
    @objc func source(of node: NodeCore, bus: Int, outputBus: UnsafeMutablePointer<UInt>) -> AVAudioNode? {
        guard let connection = graph.lock.withLock({ node.node.inputs[bus] }) else { return nil }
        outputBus.pointee = UInt(connection.sourceBus)
        return core(connection.source)?.owner
    }
    /// Where an output goes to, a node and a number for each.
    @objc func destinations(of node: NodeCore, bus: Int) -> [Any] {
        graph.lock.withLock { node.node.outputs[bus] ?? [] }.flatMap { connection -> [Any] in
            core(connection.destination)?.owner.map { [$0, NSNumber(value: connection.destinationBus)] } ?? []
        }
    }
    @objc func hasOutput(_ node: NodeCore) -> Bool { graph.lock.withLock { !node.node.outputs.isEmpty } }
    @objc func hasInput(_ node: NodeCore, bus: Int) -> Bool { graph.lock.withLock { node.node.inputs[bus] != nil } }
    /// The settings of one way between two nodes.
    @objc func mixing(from node: NodeCore, to mixer: NodeCore, bus: Int) -> MixingCore? {
        graph.lock.withLock { node.node.outputs.values.joined().first { $0.destination === mixer.node && $0.destinationBus == bus } }.map { MixingCore($0) }
    }

    // MARK: Running

    @objc var sampleTime: Int64 { graph.lock.withLock { graph.time } }
    @objc func reset() { graph.reset() }

    /// Starts to render for the device, and to hear with the other one if the input is used.
    @objc func start(_ format: AVAudioFormat) {
        guard stream == nil else { return }
        let shape = format.shape
        if !source.outputs.isEmpty || !source.taps.isEmpty, let heard = AudioDevices.input {
            let sound = HeardSound(heard)
            microphone = .input(heard) { sound.add($0) }
            source.maker = { frames, _, _ in sound.take(frames) }
        }
        stream = .output(shape) { [weak self] frames in
            guard let self else { return silence(shape.channels, frames) }
            hostTime = mach_absolute_time()
            return graph.render(frames, shape: shape)
        }
    }
    @objc func stop() {
        stream?.stop()
        microphone?.stop()
        (stream, microphone) = (nil, nil)
    }
    deinit { stop() }

    /// What an input block of the program gives while it renders by itself.
    @objc func setInput(_ format: AVAudioFormat, block: @escaping AVAudioIONodeInputBlock) {
        let made = SourceShape(format)
        source.maker = { [weak self] frames, _, _ in
            guard let list = block(AVAudioFrameCount(frames)), let samples = readSamples(list, made.format, frames: frames) else {
                self?.isDry = true
                return silence(Int(made.format.channelCount), frames)
            }
            return samples.planes
        }
    }
    private struct SourceShape { let format: AVAudioFormat; init(_ format: AVAudioFormat) { self.format = format } }

    /// Renders into memory in a format. False if the input ran dry on the way.
    @objc func render(_ frames: UInt32, into list: UnsafeMutablePointer<AudioBufferList>, format: AVAudioFormat) -> Bool {
        isDry = false
        writeSamples(graph.render(Int(frames), shape: format.shape).precise, UnsafePointer(list), format)
        return !isDry
    }

    @objc static var outputFormat: AVAudioFormat { .processing(AudioDevices.output ?? BusShape(rate: 44100, channels: 2)) }
    @objc static var inputFormat: AVAudioFormat? { AudioDevices.input.map { .processing($0) } }
}
