/// What stands between the machine and a target, with the values of the system's flags.
public struct Reachability: OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static let transientConnection = Reachability(rawValue: 1 << 0), reachable = Reachability(rawValue: 1 << 1)
    public static let isLocalAddress = Reachability(rawValue: 1 << 16), isDirect = Reachability(rawValue: 1 << 17)
}

/// What a program wants to reach.
public enum ReachabilityTarget: Equatable, Sendable {
    case address(IPAddress), name(String)

    /// The target of a host's name. A name that is an address counts as that address.
    public init?(name: String) {
        guard !name.isEmpty else { return nil }
        self = IPAddress(name).map(ReachabilityTarget.address) ?? .name(name)
    }

    /// Of two ends of a connection, what matters is the other one.
    public init?(local: IPAddress?, remote: IPAddress?) {
        guard let end = remote ?? local else { return nil }
        self = .address(end)
    }

    /// Whether finding the target takes a while, so that a program is told when it is done.
    public var needsResolving: Bool { if case .name = self { true } else { false } }
}

extension NetworkState {
    public func reachability(of target: ReachabilityTarget) -> Reachability {
        switch target {
        case .name(let name):
            // Other names count as reachable when there is a way to other networks. They are not looked up.
            return name.lowercased() == "localhost" ? [.reachable, .isLocalAddress, .isDirect] : defaultPath
        case .address(let address):
            if address.isLoopback { return [.reachable, .isLocalAddress, .isDirect] }
            if address.isUnspecified { return defaultPath }
            for interface in interfaces {
                if interface.addresses.contains(where: { $0.address == address }) { return [.reachable, .isLocalAddress, .isDirect] }
            }
            if address.isVersion4, address.isLinkLocal || address.isMulticast || address.isBroadcast { return defaultPath.isEmpty ? [] : defaultPath.union(.isDirect) }
            if address.isLinkLocal || address.isMulticast { return [] }
            for interface in interfaces where interface.isActive && !interface.isPointToPoint {
                if interface.addresses.contains(where: { !$0.address.isLinkLocal && address.shares($0.prefixLength, bitsWith: $0.address) }) { return [.reachable, .isDirect] }
            }
            return path(isVersion4: address.isVersion4)
        }
    }

    private var defaultPath: Reachability {
        let four = path(isVersion4: true)
        return four.isEmpty ? path(isVersion4: false) : four
    }

    private func path(isVersion4: Bool) -> Reachability {
        guard let route = defaultRoute(isVersion4: isVersion4), let interface = interface(of: route), interface.isActive else { return [] }
        return interface.isPointToPoint ? [.reachable, .transientConnection] : [.reachable]
    }
}
