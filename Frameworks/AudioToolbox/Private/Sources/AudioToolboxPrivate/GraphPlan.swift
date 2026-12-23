/// What goes wrong with a graph of units.
public enum GraphError {
    public static let noNode = AudioError(-10860), badConnection = AudioError(-10861), secondOutput = AudioError(-10862), badMoment = AudioError(-10863), badUnit = AudioError(-10864)
}

/// The nodes of a graph and what goes from one to the other, without the units themselves.
public struct GraphPlan<Callback> {
    public struct End: Hashable, Sendable {
        public var node: Int32, bus: UInt32
        public init(_ node: Int32, _ bus: UInt32) { (self.node, self.bus) = (node, bus) }
    }
    /// What an input of a node gets its sound from.
    public enum Source { case output(End), callback(Callback) }
    public private(set) var nodes: [Int32] = []
    /// What was connected, in its order, and after it the callbacks in theirs.
    ///
    /// QUIRK: they are listed that way whatever came first. Seen in AUGraphGetInteractionInfo on macOS 27.0. Pinned by testGraphs.
    public private(set) var links: [(source: Source, input: End)] = []
    private var next: Int32 = 1
    public init() {}

    public mutating func addNode() -> Int32 {
        defer { next += 1 }
        nodes.append(next)
        return next
    }
    /// Takes a node away, and all that leads to it or from it.
    public mutating func removeNode(_ node: Int32) throws {
        guard let index = nodes.firstIndex(of: node) else { throw AudioError.parameter }
        nodes.remove(at: index)
        links = links.filter { $0.input.node != node && output($0)?.node != node }
    }
    private func output(_ link: (source: Source, input: End)) -> End? { if case .output(let end) = link.source { end } else { nil } }

    /// Each output goes to one input, and each input has one source. A node doesn't hear itself. Whether the nodes exist matters only when
    /// the graph is initialized.
    public mutating func connect(_ from: End, to input: End) throws {
        guard from.node != input.node, !isTaken(input), !links.contains(where: { output($0) == from }) else { throw GraphError.badConnection }
        links.insert((.output(from), input), at: links.firstIndex { output($0) == nil } ?? links.count)
    }
    public mutating func setCallback(_ callback: Callback, for input: End) throws {
        guard !isTaken(input) else { throw GraphError.badConnection }
        links.append((.callback(callback), input))
    }
    private func isTaken(_ input: End) -> Bool { links.contains { $0.input == input } }
    public mutating func disconnect(_ input: End) throws {
        guard let index = links.firstIndex(where: { $0.input == input }) else { throw GraphError.noNode }
        links.remove(at: index)
    }
    public mutating func disconnectAll() { links = [] }
    /// Whether every link has a node at both ends.
    public var isComplete: Bool { links.allSatisfy { link in nodes.contains(link.input.node) && output(link).map { nodes.contains($0.node) } ?? true } }
    /// The links that begin or end at a node.
    public func links(of node: Int32) -> [(source: Source, input: End)] { links.filter { $0.input.node == node || output($0)?.node == node } }
}

/// How much of its time the making of sound takes: on average, and at most since somebody asked.
public struct LoadMeter: Sendable {
    public private(set) var average: Float = 0
    private var highest: Float = 0
    public init() {}
    public mutating func add(_ seconds: Double, of available: Double) {
        guard available > 0 else { return }
        let load = Float(seconds / available)
        average = average * 0.9 + load * 0.1
        highest = max(highest, load)
    }
    public mutating func takeHighest() -> Float {
        defer { highest = 0 }
        return highest
    }
    public mutating func reset() { self = LoadMeter() }
}
