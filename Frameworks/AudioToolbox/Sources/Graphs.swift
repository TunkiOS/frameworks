import AudioToolboxPrivate
import Foundation

/// Units that are opened, connected, started and closed together.
final class GraphObject: @unchecked Sendable {
    private struct Node { let description: AudioComponentDescription; var unit: ComponentInstance?, part: GraphObject? }
    private struct Notification { let function: AURenderCallback, context: UnsafeMutableRawPointer? }
    typealias End = GraphPlan<AURenderCallbackStruct>.End
    typealias Link = (source: GraphPlan<AURenderCallbackStruct>.Source, input: End)

    private let lock = NSRecursiveLock()
    private var plan = GraphPlan<AURenderCallbackStruct>(), nodes: [Int32: Node] = [:]
    private(set) var isOpen = false, isInitialized = false
    private var starts = 0, notifications: [Notification] = []
    private let meter = GraphMeter()

    private func locked<Result>(_ body: () throws -> Result) rethrows -> Result { try lock.withLock(body) }

    // MARK: Nodes

    var nodeIDs: [Int32] { locked { plan.nodes } }
    private func node(_ id: Int32, or error: AudioError = GraphError.noNode) throws -> Node {
        guard let node = nodes[id] else { throw error }
        return node
    }
    func addNode(_ description: AudioComponentDescription) throws -> Int32 {
        try locked {
            let isOutput = description.componentType == code("auou")
            guard !isOutput || !nodes.values.contains(where: { $0.description.componentType == code("auou") }) else { throw GraphError.secondOutput }
            var node = Node(description: description)
            if isOpen { node.unit = try Self.make(description) }
            let id = plan.addNode()
            nodes[id] = node
            return id
        }
    }
    func addPart() -> Int32 {
        locked {
            let id = plan.addNode()
            nodes[id] = Node(description: AudioComponentDescription(), part: GraphObject())
            return id
        }
    }
    func removeNode(_ id: Int32) throws {
        try locked {
            for link in plan.links(of: id) { release(link.input) }
            try plan.removeNode(id)
            if let node = nodes.removeValue(forKey: id) { Self.close(node) }
        }
    }
    func part(_ id: Int32) throws -> GraphObject {
        try locked {
            guard let part = try node(id).part else { throw AudioError.parameter }
            return part
        }
    }
    func isPart(_ id: Int32) throws -> Bool { try locked { try node(id).part != nil } }
    func info(_ id: Int32) throws -> (AudioComponentDescription, AudioUnit?) {
        try locked {
            let node = try node(id)
            guard node.part == nil else { throw AudioError.parameter }
            return (node.description, node.unit?.handle)
        }
    }
    /// The unit that others are connected to. A graph within the graph has that of its output.
    private func unit(_ id: Int32) -> ComponentInstance? {
        guard let node = nodes[id] else { return nil }
        return node.part.flatMap { $0.output } ?? node.unit
    }
    var output: ComponentInstance? { locked { nodes.values.first { $0.description.componentType == code("auou") }.flatMap(\.unit) } }
    /// The first node that plays notes.
    var instrument: Int32? {
        locked { plan.nodes.first { [code("aumu"), code("aumf")].contains(nodes[$0]?.description.componentType ?? 0) } }
    }
    func unit(at id: Int32) -> ComponentInstance? { locked { unit(id) } }

    private static func make(_ description: AudioComponentDescription) throws -> ComponentInstance {
        guard let component = ComponentObject.all.first(where: { $0.matches(description) }) else { throw AudioError(-2005) }
        // It is given out as a reference, which the graph counts as its own.
        let unit = try component.make()
        _ = Unmanaged.passRetained(unit)
        return unit
    }
    private static func close(_ node: Node) {
        if let unit = node.unit { _ = disposeInstance(unit.handle) }
        node.part?.close()
    }

    // MARK: Connections

    var links: [Link] { locked { plan.links } }
    func links(of node: Int32) -> [Link] { locked { plan.links(of: node) } }
    func connect(_ from: End, to input: End) throws {
        try locked {
            try plan.connect(from, to: input)
            if isOpen, let link = plan.links.first(where: { $0.input == input }) { try? apply(link) }
        }
    }
    func setCallback(_ callback: AURenderCallbackStruct, for input: End) throws {
        try locked {
            try plan.setCallback(callback, for: input)
            if isOpen, let link = plan.links.first(where: { $0.input == input }) { try? apply(link) }
        }
    }
    func disconnect(_ input: End) throws {
        try locked {
            try plan.disconnect(input)
            release(input)
        }
    }
    func disconnectAll() {
        locked {
            for link in plan.links { release(link.input) }
            plan.disconnectAll()
        }
    }
    private func apply(_ link: Link) throws {
        guard let target = unit(link.input.node) else { throw GraphError.noNode }
        switch link.source {
        case .callback(var callback): try target.setProperty(23, 1, link.input.bus, &callback, UInt32(MemoryLayout<AURenderCallbackStruct>.size))
        case .output(let end):
            guard let source = unit(end.node) else { throw GraphError.noNode }
            var connection = AudioUnitConnection(sourceAudioUnit: source.handle, sourceOutputNumber: end.bus, destInputNumber: link.input.bus)
            try target.setProperty(1, 1, link.input.bus, &connection, UInt32(MemoryLayout<AudioUnitConnection>.size))
        }
    }
    private func release(_ input: End) {
        var none = AudioUnitConnection(sourceAudioUnit: nil, sourceOutputNumber: 0, destInputNumber: input.bus)
        try? unit(input.node)?.setProperty(1, 1, input.bus, &none, UInt32(MemoryLayout<AudioUnitConnection>.size))
    }

    // MARK: From one state to the next

    /// Makes the units and connects them.
    func open() throws {
        try locked {
            guard !isOpen else { return }
            var failure: (any Error)?
            for id in plan.nodes where nodes[id]?.unit == nil {
                do {
                    guard var node = nodes[id] else { continue }
                    if let part = node.part { try part.open() } else { node.unit = try Self.make(node.description) }
                    nodes[id] = node
                } catch { failure = failure ?? error }
            }
            // A graph with a unit that there isn't has the others all the same, and can be opened again.
            if let failure { throw failure }
            isOpen = true
            for link in plan.links { try? apply(link) }
        }
    }
    func close() {
        locked {
            try? uninitialize()
            for id in plan.nodes {
                if let node = nodes[id] { Self.close(node) }
                nodes[id]?.unit = nil
            }
            isOpen = false
        }
    }
    func initialize() throws {
        try locked {
            guard isOpen else { throw AudioError.parameter }
            guard !isInitialized else { return }
            guard plan.isComplete else { throw GraphError.noNode }
            try initializeUnits()
            isInitialized = true
        }
    }
    /// The units that make sound come before those that take it.
    private func initializeUnits() throws {
        var done: Set<Int32> = []
        func visit(_ id: Int32) throws {
            guard done.insert(id).inserted else { return }
            for link in plan.links where link.input.node == id { if case .output(let end) = link.source { try visit(end.node) } }
            if let part = nodes[id]?.part { try part.initialize() } else { try nodes[id]?.unit?.initialize() }
        }
        for id in plan.nodes { try visit(id) }
    }
    func uninitialize() throws {
        try locked {
            while starts > 0 { try stop() }
            for id in plan.nodes {
                try? nodes[id]?.part?.uninitialize()
                try? nodes[id]?.unit?.uninitialize()
            }
            isInitialized = false
        }
    }
    /// What was changed since the graph was initialized begins to count.
    func update() throws { try locked { if isInitialized { try initializeUnits() } } }

    var isRunning: Bool { locked { starts > 0 } }
    func start() throws {
        try locked {
            guard isInitialized || nodes.isEmpty || output == nil else { throw GraphError.badMoment }
            guard let output else { throw isOpen ? GraphError.noNode : GraphError.badMoment }
            if starts == 0 {
                meter.reset()
                try output.addNotification(GraphMeter.function, meter.context)
                for notification in notifications { try output.addNotification(notification.function, notification.context) }
                try output.start()
            }
            starts += 1
        }
    }
    /// A graph stops when it was asked to as often as to start.
    func stop() throws {
        try locked {
            guard starts > 0 else { return }
            starts -= 1
            guard starts == 0, let output else { return }
            try output.stop()
            try? output.removeNotification(GraphMeter.function, meter.context)
            for notification in notifications { try? output.removeNotification(notification.function, notification.context) }
        }
    }
    func addNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws {
        try locked {
            notifications.append(Notification(function: function, context: context))
            if starts > 0 { try output?.addNotification(function, context) }
        }
    }
    func removeNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws {
        try locked {
            notifications.removeAll { unsafeBitCast($0.function, to: Int.self) == unsafeBitCast(function, to: Int.self) && $0.context == context }
            if starts > 0 { try output?.removeNotification(function, context) }
        }
    }
    var load: Float { meter.average }
    func takeHighestLoad() -> Float { meter.takeHighest() }
}

/// Measures how long the output of a graph takes for its slices.
private final class GraphMeter: @unchecked Sendable {
    private let lock = NSLock()
    private var meter = LoadMeter(), began: UInt64 = 0
    var context: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }
    static let function: AURenderCallback = { context, flags, _, _, frames, _ in
        let meter = Unmanaged<GraphMeter>.fromOpaque(context).takeUnretainedValue()
        meter.note(isStart: flags.pointee.contains(.unitRenderAction_PreRender), frames)
        return noErr
    }
    private func note(isStart: Bool, _ frames: UInt32) {
        let now = HostClock.now
        lock.withLock { if isStart { began = now } else { meter.add(HostClock.seconds(now &- began), of: Double(frames) / 44100) } }
    }
    func reset() { lock.withLock { meter.reset() } }
    var average: Float { lock.withLock { meter.average } }
    func takeHighest() -> Float { lock.withLock { meter.takeHighest() } }
}

private func graph(_ reference: AUGraph?) throws -> GraphObject { try object(reference) }
private func give<Value>(_ target: UnsafeMutablePointer<Value>?, _ value: @autoclosure () throws -> Value) throws {
    guard let target else { throw AudioError.parameter }
    target.pointee = try value()
}

@_cdecl("NewAUGraph") public func newGraph(_ result: UnsafeMutablePointer<AUGraph?>?) -> OSStatus { status { try give(result, reference(GraphObject())) } }
@_cdecl("DisposeAUGraph")
public func disposeGraph(_ graph: AUGraph?) -> OSStatus {
    status {
        try AudioToolbox.graph(graph).close()
        try dispose(graph, GraphObject.self)
    }
}
@_cdecl("AUGraphAddNode")
public func addNode(_ graph: AUGraph?, _ description: UnsafePointer<AudioComponentDescription>?, _ node: UnsafeMutablePointer<AUNode>?) -> OSStatus {
    status {
        guard let description else { throw AudioError.parameter }
        try give(node, try AudioToolbox.graph(graph).addNode(description.pointee))
    }
}
@_cdecl("AUGraphRemoveNode") public func removeNode(_ graph: AUGraph?, _ node: AUNode) -> OSStatus { status { try AudioToolbox.graph(graph).removeNode(node) } }
@_cdecl("AUGraphGetNodeCount") public func nodeCount(_ graph: AUGraph?, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { try give(count, UInt32(try AudioToolbox.graph(graph).nodeIDs.count)) } }
@_cdecl("AUGraphGetIndNode")
public func node(_ graph: AUGraph?, _ index: UInt32, _ node: UnsafeMutablePointer<AUNode>?) -> OSStatus {
    status {
        let nodes = try AudioToolbox.graph(graph).nodeIDs
        guard index < nodes.count else { throw GraphError.noNode }
        try give(node, nodes[Int(index)])
    }
}
@_cdecl("AUGraphNodeInfo")
public func nodeInfo(_ graph: AUGraph?, _ node: AUNode, _ description: UnsafeMutablePointer<AudioComponentDescription>?, _ unit: UnsafeMutablePointer<AudioUnit?>?) -> OSStatus {
    status {
        let info = try AudioToolbox.graph(graph).info(node)
        description?.pointee = info.0
        unit?.pointee = info.1
    }
}
@_cdecl("AUGraphConnectNodeInput")
public func connect(_ graph: AUGraph?, _ source: AUNode, _ bus: UInt32, _ node: AUNode, _ input: UInt32) -> OSStatus {
    status { try AudioToolbox.graph(graph).connect(.init(source, bus), to: .init(node, input)) }
}
@_cdecl("AUGraphSetNodeInputCallback")
public func setCallback(_ graph: AUGraph?, _ node: AUNode, _ input: UInt32, _ callback: UnsafePointer<AURenderCallbackStruct>?) -> OSStatus {
    status {
        guard let callback else { throw AudioError.parameter }
        try AudioToolbox.graph(graph).setCallback(callback.pointee, for: .init(node, input))
    }
}
@_cdecl("AUGraphDisconnectNodeInput") public func disconnect(_ graph: AUGraph?, _ node: AUNode, _ input: UInt32) -> OSStatus { status { try AudioToolbox.graph(graph).disconnect(.init(node, input)) } }
@_cdecl("AUGraphClearConnections") public func disconnectAll(_ graph: AUGraph?) -> OSStatus { status { try AudioToolbox.graph(graph).disconnectAll() } }

private func interaction(_ link: GraphObject.Link) -> AUNodeInteraction {
    var out = AUNodeInteraction()
    switch link.source {
    case .output(let end):
        out.nodeInteractionType = 1
        out.nodeInteraction.connection = AUNodeConnection(sourceNode: end.node, sourceOutputNumber: end.bus, destNode: link.input.node, destInputNumber: link.input.bus)
    case .callback(let callback):
        out.nodeInteractionType = 2
        out.nodeInteraction.inputCallback = AUNodeRenderCallback(destNode: link.input.node, destInputNumber: link.input.bus, cback: callback)
    }
    return out
}
@_cdecl("AUGraphGetNumberOfInteractions")
public func interactionCount(_ graph: AUGraph?, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { try give(count, UInt32(try AudioToolbox.graph(graph).links.count)) } }
@_cdecl("AUGraphGetInteractionInfo")
public func interactionInfo(_ graph: AUGraph?, _ index: UInt32, _ result: UnsafeMutablePointer<AUNodeInteraction>?) -> OSStatus {
    status {
        let links = try AudioToolbox.graph(graph).links
        guard index < links.count else { throw AudioError.parameter }
        try give(result, interaction(links[Int(index)]))
    }
}
@_cdecl("AUGraphCountNodeInteractions")
public func interactionCount(_ graph: AUGraph?, _ node: AUNode, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { try give(count, UInt32(try AudioToolbox.graph(graph).links(of: node).count)) } }
@_cdecl("AUGraphGetNodeInteractions")
public func interactions(_ graph: AUGraph?, _ node: AUNode, _ count: UnsafeMutablePointer<UInt32>?, _ result: UnsafeMutablePointer<AUNodeInteraction>?) -> OSStatus {
    status {
        guard let count, let result else { throw AudioError.parameter }
        let links = try AudioToolbox.graph(graph).links(of: node).prefix(Int(count.pointee))
        for (index, link) in links.enumerated() { result[index] = interaction(link) }
        count.pointee = UInt32(links.count)
    }
}
@_cdecl("AUGraphUpdate")
public func update(_ graph: AUGraph?, _ isUpdated: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        try AudioToolbox.graph(graph).update()
        isUpdated?.pointee = true
    }
}
@_cdecl("AUGraphOpen") public func open(_ graph: AUGraph?) -> OSStatus { status { try AudioToolbox.graph(graph).open() } }
@_cdecl("AUGraphClose") public func close(_ graph: AUGraph?) -> OSStatus { status { try AudioToolbox.graph(graph).close() } }
@_cdecl("AUGraphInitialize") public func initializeGraph(_ graph: AUGraph?) -> OSStatus { status { try AudioToolbox.graph(graph).initialize() } }
@_cdecl("AUGraphUninitialize") public func uninitializeGraph(_ graph: AUGraph?) -> OSStatus { status { try AudioToolbox.graph(graph).uninitialize() } }
@_cdecl("AUGraphStart") public func startGraph(_ graph: AUGraph?) -> OSStatus { status { try AudioToolbox.graph(graph).start() } }
@_cdecl("AUGraphStop") public func stopGraph(_ graph: AUGraph?) -> OSStatus { status { try AudioToolbox.graph(graph).stop() } }
@_cdecl("AUGraphIsOpen") public func isOpen(_ graph: AUGraph?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { status { try give(result, DarwinBoolean(try AudioToolbox.graph(graph).isOpen)) } }
@_cdecl("AUGraphIsInitialized")
public func isInitialized(_ graph: AUGraph?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { status { try give(result, DarwinBoolean(try AudioToolbox.graph(graph).isInitialized)) } }
@_cdecl("AUGraphIsRunning") public func isRunning(_ graph: AUGraph?, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { status { try give(result, DarwinBoolean(try AudioToolbox.graph(graph).isRunning)) } }
@_cdecl("AUGraphGetCPULoad") public func load(_ graph: AUGraph?, _ load: UnsafeMutablePointer<Float>?) -> OSStatus { status { try give(load, try AudioToolbox.graph(graph).load) } }
@_cdecl("AUGraphGetMaxCPULoad") public func highestLoad(_ graph: AUGraph?, _ load: UnsafeMutablePointer<Float>?) -> OSStatus { status { try give(load, try AudioToolbox.graph(graph).takeHighestLoad()) } }
@_cdecl("AUGraphAddRenderNotify")
public func addGraphNotification(_ graph: AUGraph?, _ function: AURenderCallback?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try AudioToolbox.graph(graph).addNotification(function, context)
    }
}
@_cdecl("AUGraphRemoveRenderNotify")
public func removeGraphNotification(_ graph: AUGraph?, _ function: AURenderCallback?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try AudioToolbox.graph(graph).removeNotification(function, context)
    }
}

#if os(macOS)
@_cdecl("AUGraphNewNodeSubGraph") public func newSubGraph(_ graph: AUGraph?, _ node: UnsafeMutablePointer<AUNode>?) -> OSStatus { status { try give(node, try AudioToolbox.graph(graph).addPart()) } }
@_cdecl("AUGraphGetNodeInfoSubGraph")
public func subGraph(_ graph: AUGraph?, _ node: AUNode, _ result: UnsafeMutablePointer<AUGraph?>?) -> OSStatus {
    status { try give(result, OpaquePointer(Unmanaged.passUnretained(try AudioToolbox.graph(graph).part(node)).toOpaque())) }
}
@_cdecl("AUGraphIsNodeSubGraph")
public func isSubGraph(_ graph: AUGraph?, _ node: AUNode, _ result: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { status { try give(result, DarwinBoolean(try AudioToolbox.graph(graph).isPart(node))) } }

// The oldest functions, from before there were audio components and callbacks between nodes. What they call a component's description is laid
// out like today's. A node's class data were never used.
@_cdecl("AUGraphNewNode")
public func addNode(_ graph: AUGraph?, _ description: UnsafePointer<AudioComponentDescription>?, _ size: UInt32, _ data: UnsafeRawPointer?, _ node: UnsafeMutablePointer<AUNode>?) -> OSStatus {
    addNode(graph, description, node)
}
@_cdecl("AUGraphGetNodeInfo")
public func nodeInfo(_ graph: AUGraph?, _ node: AUNode, _ description: UnsafeMutablePointer<AudioComponentDescription>?, _ size: UnsafeMutablePointer<UInt32>?,
                     _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ unit: UnsafeMutablePointer<AudioUnit?>?) -> OSStatus {
    size?.pointee = 0
    data?.pointee = nil
    return nodeInfo(graph, node, description, unit)
}
private func connections(_ links: [GraphObject.Link]) -> [AUNodeConnection] {
    links.map { interaction($0) }.filter { $0.nodeInteractionType == 1 }.map(\.nodeInteraction.connection)
}
@_cdecl("AUGraphGetNumberOfConnections")
public func connectionCount(_ graph: AUGraph?, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { try give(count, UInt32(connections(try AudioToolbox.graph(graph).links).count)) } }
@_cdecl("AUGraphGetConnectionInfo")
public func connectionInfo(_ graph: AUGraph?, _ index: UInt32, _ source: UnsafeMutablePointer<AUNode>?, _ bus: UnsafeMutablePointer<UInt32>?, _ node: UnsafeMutablePointer<AUNode>?,
                           _ input: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        let all = connections(try AudioToolbox.graph(graph).links)
        guard index < all.count else { throw AudioError.parameter }
        let one = all[Int(index)]
        try give(source, one.sourceNode)
        try give(bus, one.sourceOutputNumber)
        try give(node, one.destNode)
        try give(input, one.destInputNumber)
    }
}
@_cdecl("AUGraphCountNodeConnections")
public func connectionCount(_ graph: AUGraph?, _ node: AUNode, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status { try give(count, UInt32(connections(try AudioToolbox.graph(graph).links(of: node)).count)) }
}
@_cdecl("AUGraphGetNodeConnections")
public func connections(_ graph: AUGraph?, _ node: AUNode, _ result: UnsafeMutablePointer<AUNodeConnection>?, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        guard let count, let result else { throw AudioError.parameter }
        let all = connections(try AudioToolbox.graph(graph).links(of: node)).prefix(Int(count.pointee))
        for (index, one) in all.enumerated() { result[index] = one }
        count.pointee = UInt32(all.count)
    }
}
#endif
