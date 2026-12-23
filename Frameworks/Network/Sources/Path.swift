import Darwin
import Dispatch
import Foundation
import NetworkPrivate

/// What is behind nw_path_t: the way to a peer, or to the network, as it is at a moment.
final class Path: NSObject, OS_nw_path {
    struct Facts {
        /// The numbers of the C interface.
        enum Status: UInt32 { case satisfied = 1, unsatisfied, satisfiable }
        var status = Status.satisfied
        var interfaces: [Interface] = []
        var hasVersion4 = false, hasVersion6 = false, hasNames = false
        var gateways: [EndpointObject] = []
        var local, remote: EndpointObject?
        /// Whether it is a connection's, which data goes over.
        var isViable = false
    }
    let facts: Facts
    init(_ facts: Facts) { self.facts = facts }

    var kinds: [InterfaceKind] { facts.interfaces.map(\.kind) }
    var isExpensive: Bool { kinds.first == .cellular }

    /// The way of a connection that is there.
    convenience init(local: SocketAddress?, remote: SocketAddress?, in network: NetworkSnapshot = NetworkSnapshot()) {
        let link = network.link(with: local), general = Path(InterfaceRules(), in: network).facts
        let isInside = link?.interface.kind == .loopback
        self.init(Facts(interfaces: link.map { [$0.interface] } ?? [], hasVersion4: !isInside && general.hasVersion4, hasVersion6: !isInside && general.hasVersion6,
                        hasNames: !isInside && general.hasNames, gateways: isInside ? [] : general.gateways,
                        local: local.map { EndpointObject($0) }, remote: remote.map { EndpointObject($0) }, isViable: true))
    }

    /// The way to the network over the interfaces that the rules allow.
    convenience init(_ rules: InterfaceRules, in network: NetworkSnapshot = NetworkSnapshot()) {
        let wantsLoopback = rules.requiredKind == .loopback
        let routes = network.routes.filter { route in network.links.contains { Int($0.interface.index) == route.interfaceIndex && rules.allow($0.interface.name.string, $0.interface.kind) } }
        let links = network.linksInOrder.filter { link in
            guard link.isUp, rules.allow(link.interface.name.string, link.interface.kind) else { return false }
            return wantsLoopback || routes.contains { $0.interfaceIndex == Int(link.interface.index) && link.reaches(isVersion4: $0.isVersion4) }
        }
        let indices = Set(links.map { Int($0.interface.index) }), used = wantsLoopback ? [] : routes.filter { indices.contains($0.interfaceIndex) }
        guard !links.isEmpty else {
            self.init(Facts(status: .unsatisfied))
            return
        }
        // The routers are those of the best interface.
        let routers = used.filter { $0.interfaceIndex == Int(links[0].interface.index) }.compactMap(\.router).reduce(into: [[UInt8]]()) { if !$0.contains($1) { $0.append($1) } }
        self.init(Facts(interfaces: links.map(\.interface), hasVersion4: used.contains(where: \.isVersion4), hasVersion6: used.contains { !$0.isVersion4 },
                        hasNames: !wantsLoopback && Self.hasResolver, gateways: routers.compactMap { SocketAddress($0).map { EndpointObject($0) } }))
    }

    private static var hasResolver: Bool {
        guard let file = try? String(contentsOfFile: "/etc/resolv.conf", encoding: .utf8) else { return true }
        return file.split(separator: "\n").contains { $0.hasPrefix("nameserver") }
    }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? Path else { return false }
        return description == other.description && facts.gateways.map(\.description) == other.facts.gateways.map(\.description) &&
            facts.local?.description == other.facts.local?.description && facts.remote?.description == other.facts.remote?.description
    }
    override var hash: Int { description.hashValue }

    override var description: String {
        guard facts.status == .satisfied else { return "unsatisfied (No network route)" }
        var parts = ["satisfied (Path is satisfied)"]
        if facts.isViable { parts.append("viable") }
        parts += facts.interfaces.map { "interface: \($0)" }
        if facts.hasVersion4 { parts.append("ipv4") }
        if facts.hasVersion6 { parts.append("ipv6") }
        if facts.hasNames { parts.append("dns") }
        if isExpensive { parts.append("expensive") }
        return parts.joined(separator: ", ")
    }
}

private func facts(_ object: AnyObject?) -> Path.Facts? { (object as? Path)?.facts }

@_cdecl("nw_path_get_status") public func pathStatus(_ object: AnyObject?) -> UInt32 { facts(object)?.status.rawValue ?? 0 }
/// Nothing here denies a program the network.
@_cdecl("nw_path_get_unsatisfied_reason") public func pathReason(_ object: AnyObject?) -> UInt32 { 0 }
@_cdecl("nw_path_enumerate_interfaces") public func eachInterface(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Bool) {
    _ = facts(object)?.interfaces.allSatisfy { body($0) }
}
@_cdecl("nw_path_enumerate_gateways") public func eachGateway(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Bool) {
    _ = facts(object)?.gateways.allSatisfy { body($0) }
}
@_cdecl("nw_path_is_equal") public func pathsAreEqual(_ a: AnyObject?, _ b: AnyObject?) -> Bool {
    guard let a = a as? Path, let b = b as? Path else { return false }
    return a.isEqual(b)
}
@_cdecl("nw_path_is_expensive") public func pathIsExpensive(_ object: AnyObject?) -> Bool { (object as? Path)?.isExpensive ?? false }
@_cdecl("nw_path_is_constrained") public func pathIsConstrained(_ object: AnyObject?) -> Bool { false }
@_cdecl("nw_path_is_ultra_constrained") public func pathIsUltraConstrained(_ object: AnyObject?) -> Bool { false }
@_cdecl("nw_path_has_ipv4") public func pathHasVersion4(_ object: AnyObject?) -> Bool { facts(object)?.hasVersion4 ?? false }
@_cdecl("nw_path_has_ipv6") public func pathHasVersion6(_ object: AnyObject?) -> Bool { facts(object)?.hasVersion6 ?? false }
@_cdecl("nw_path_has_dns") public func pathHasNames(_ object: AnyObject?) -> Bool { facts(object)?.hasNames ?? false }
@_cdecl("nw_path_uses_interface_type") public func pathUses(_ object: AnyObject?, _ kind: UInt32) -> Bool { (object as? Path)?.kinds.contains { $0.rawValue == kind } ?? false }
@_cdecl("nw_path_copy_effective_local_endpoint") public func pathLocal(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(facts(object)?.local) }
@_cdecl("nw_path_copy_effective_remote_endpoint") public func pathRemote(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(facts(object)?.remote) }
/// Nobody measures it. A way to the network counts as good.
@_cdecl("nw_path_get_link_quality") public func pathQuality(_ object: AnyObject?) -> UInt8 {
    guard let facts = facts(object), facts.status == .satisfied else { return 0 }
    return facts.hasVersion4 || facts.hasVersion6 ? 30 : 0
}

// MARK: The monitor

/// What is behind nw_path_monitor_t.
final class PathMonitor: NSObject, OS_nw_path_monitor {
    private struct State {
        var rules = InterfaceRules()
        var queue: DispatchQueue?
        var update: (@convention(block) (AnyObject) -> Void)?
        var cancel: (@convention(block) () -> Void)?
        var isStarted = false, isCancelled = false
    }
    private let state: Guarded<State>
    private let work = DispatchQueue(label: "Network.path-monitor")
    // Only used on the queue.
    private var source: (any DispatchSourceProtocol)?
    private var last: Path?

    init(_ kind: InterfaceKind) {
        var rules = InterfaceRules()
        rules.requiredKind = kind
        state = Guarded(State(rules: rules))
    }

    func prohibit(_ kind: InterfaceKind) { state.access { $0.rules.prohibit(kind) } }
    func setQueue(_ queue: DispatchQueue?) { state.access { $0.queue = queue } }
    func setUpdate(_ block: (@convention(block) (AnyObject) -> Void)?) { state.access { $0.update = block } }
    func setCancel(_ block: (@convention(block) () -> Void)?) { state.access { $0.cancel = block } }

    /// It keeps itself until it is cancelled.
    func start() {
        guard state.access({ state in
            defer { state.isStarted = true }
            return !state.isStarted && !state.isCancelled
        }) else { return }
        work.async { [self] in
            look()
            watch()
        }
    }

    func cancel() {
        let wasCancelled = state.access { state in
            defer { state.isCancelled = true }
            return state.isCancelled
        }
        guard !wasCancelled else { return }
        work.async { [self] in
            source?.cancel()
            source = nil
            let old = state.value
            (old.queue ?? .global()).async { old.cancel?() }
            state.value = State(isStarted: true, isCancelled: true)
        }
    }

    private func look() {
        let state = state.value, path = Path(state.rules)
        guard !state.isCancelled, last?.isEqual(path) != true else { return }
        last = path
        (state.queue ?? .global()).async { [self] in
            if !self.state.value.isCancelled { state.update?(path) }
        }
    }

    private func watch() {
        guard !state.value.isCancelled else { return }
        let descriptor = socket(PF_ROUTE, SOCK_RAW, 0)
        if descriptor >= 0 {
            _ = fcntl(descriptor, F_SETFL, O_NONBLOCK)
            let source = DispatchSource.makeReadSource(fileDescriptor: descriptor, queue: work)
            source.setEventHandler { [self] in
                var buffer = [UInt8](repeating: 0, count: 4096)
                while read(descriptor, &buffer, buffer.count) > 0 {}
                // One change comes as several messages, so this waits for the others.
                work.asyncAfter(deadline: .now() + .milliseconds(100)) { self.look() }
            }
            source.setCancelHandler { close(descriptor) }
            source.resume()
            self.source = source
        } else {
            // Without the kernel's word, look now and then.
            let timer = DispatchSource.makeTimerSource(queue: work)
            timer.schedule(deadline: .now() + 2, repeating: 2, leeway: .milliseconds(500))
            timer.setEventHandler { [self] in look() }
            timer.resume()
            source = timer
        }
    }
}

@_cdecl("nw_path_monitor_create") public func createMonitor() -> Unmanaged<AnyObject>? { owned(PathMonitor(.other)) }
@_cdecl("nw_path_monitor_create_with_type") public func createMonitor(_ kind: UInt32) -> Unmanaged<AnyObject>? { owned(PathMonitor(InterfaceKind(rawValue: kind) ?? .other)) }
@_cdecl("nw_path_monitor_create_for_ethernet_channel") public func createEthernetMonitor() -> Unmanaged<AnyObject>? { owned(PathMonitor(.wired)) }
@_cdecl("nw_path_monitor_prohibit_interface_type") public func prohibitMonitored(_ object: AnyObject?, _ kind: UInt32) {
    if let kind = InterfaceKind(rawValue: kind) { (object as? PathMonitor)?.prohibit(kind) }
}
@_cdecl("nw_path_monitor_set_queue") public func setMonitorQueue(_ object: AnyObject?, _ queue: DispatchQueue?) { (object as? PathMonitor)?.setQueue(queue) }
@_cdecl("nw_path_monitor_set_update_handler") public func setMonitorUpdate(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Void)?) {
    (object as? PathMonitor)?.setUpdate(block)
}
@_cdecl("nw_path_monitor_set_cancel_handler") public func setMonitorCancel(_ object: AnyObject?, _ block: (@convention(block) () -> Void)?) { (object as? PathMonitor)?.setCancel(block) }
@_cdecl("nw_path_monitor_start") public func startMonitor(_ object: AnyObject?) { (object as? PathMonitor)?.start() }
@_cdecl("nw_path_monitor_cancel") public func cancelMonitor(_ object: AnyObject?) { (object as? PathMonitor)?.cancel() }
