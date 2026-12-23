/// An address of an interface.
public struct InterfaceAddress: Equatable, Sendable {
    public var address: IPAddress, prefixLength: Int, broadcast: IPAddress?, flags: Int
    public init(address: IPAddress, prefixLength: Int, broadcast: IPAddress? = nil, flags: Int = 0) {
        (self.address, self.prefixLength, self.broadcast, self.flags) = (address, prefixLength, broadcast, flags)
    }
}

/// Something that connects the machine to a network.
public struct Interface: Equatable, Sendable {
    public enum Kind: Sendable { case loopback, ethernet, other }
    public var name: String, index: Int, kind: Kind, isActive: Bool, isPointToPoint: Bool
    public var hardwareAddress: [UInt8], mtu: Int, isWireless: Bool
    public var addresses: [InterfaceAddress] = []

    public init(name: String, index: Int, kind: Kind, isActive: Bool = true, isPointToPoint: Bool = false, hardwareAddress: [UInt8] = [], mtu: Int = 1500,
                isWireless: Bool = false) {
        (self.name, self.index, self.kind, self.isActive, self.isPointToPoint) = (name, index, kind, isActive, isPointToPoint)
        (self.hardwareAddress, self.mtu, self.isWireless) = (hardwareAddress, mtu, isWireless)
    }

    // Links the system makes for its own ends: they have hardware addresses, but nobody configures them.
    private static let internalNames = ["anpi", "anri", "ap", "awdl", "bridge", "gif", "llw", "nan", "stf", "utun"]
    /// Whether a person could configure this one.
    public var isConfigurable: Bool {
        let letters = name.prefix { !$0.isNumber }
        return kind == .ethernet && !Self.internalNames.contains(String(letters))
    }

    public var hardwareAddressText: String? {
        guard !hardwareAddress.isEmpty else { return nil }
        return hardwareAddress.map { $0 < 16 ? "0" + String($0, radix: 16) : String($0, radix: 16) }.joined(separator: ":")
    }
}

/// The way out to other networks.
public struct DefaultRoute: Equatable, Sendable {
    public var isVersion4: Bool, router: IPAddress?, interfaceIndex: Int
    public init(isVersion4: Bool, router: IPAddress?, interfaceIndex: Int) { (self.isVersion4, self.router, self.interfaceIndex) = (isVersion4, router, interfaceIndex) }
}

/// What the resolver was told.
public struct Resolver: Equatable, Sendable {
    public var servers: [String] = [], searchDomains: [String] = [], domain: String?
    public init(servers: [String] = [], searchDomains: [String] = [], domain: String? = nil) { (self.servers, self.searchDomains, self.domain) = (servers, searchDomains, domain) }

    /// Reads the lines of a resolv.conf file.
    public init(file: String) {
        for line in file.split(whereSeparator: \.isNewline) {
            let words = line.prefix { $0 != "#" && $0 != ";" }.split(whereSeparator: \.isWhitespace).map(String.init)
            guard words.count > 1 else { continue }
            switch words[0] {
            case "nameserver": servers.append(words[1])
            // The last of these lines counts.
            case "search": searchDomains = Array(words.dropFirst())
            case "domain": domain = words[1]
            default: break
            }
        }
    }
}

/// The network as it is at some moment.
public struct NetworkState: Equatable, Sendable {
    public var interfaces: [Interface], routes: [DefaultRoute], resolver: Resolver
    public init(interfaces: [Interface] = [], routes: [DefaultRoute] = [], resolver: Resolver = Resolver()) { (self.interfaces, self.routes, self.resolver) = (interfaces, routes, resolver) }

    public func interface(of route: DefaultRoute) -> Interface? { interfaces.first { $0.index == route.interfaceIndex } }
    public func defaultRoute(isVersion4: Bool) -> DefaultRoute? { routes.first { $0.isVersion4 == isVersion4 && interface(of: $0) != nil } }

    /// Reads the default routes out of the kernel's routing messages.
    ///
    /// A message has its length first, the index of the interface at byte 4, flags at 8 and a set of the addresses that follow at 12. The
    /// addresses begin at byte 92, each one filled up to a multiple of four.
    public static func routes(in bytes: [UInt8]) -> [DefaultRoute] {
        func number(_ offset: Int, _ size: Int) -> Int { (0..<size).reduce(0) { $0 | Int(bytes[offset + $1]) << ($1 * 8) } }
        let headerSize = 92, isUp = 0x1, hasGateway = 0x2, isScoped = 0x100_0000
        var routes: [DefaultRoute] = [], start = 0
        while start + headerSize <= bytes.count {
            let length = number(start, 2), end = start + length
            guard length >= headerSize, end <= bytes.count else { break }
            defer { start = end }
            let flags = number(start + 8, 4), present = number(start + 12, 4)
            // A scoped route is only for programs that ask for its interface.
            guard flags & isUp != 0, flags & isScoped == 0 else { continue }
            var parts: [Int: [UInt8]] = [:], position = start + headerSize
            for bit in 0..<8 where present & (1 << bit) != 0 && position < end {
                let size = Int(bytes[position])
                parts[bit] = Array(bytes[position..<min(position + size, end)])
                position += size == 0 ? 4 : (size + 3) & ~3
            }
            guard let destination = parts[0], destination.count >= 2, let address = SocketAddress(destination)?.address, address.isUnspecified else { continue }
            // A mask of no bytes, or of zeros only behind its first ones, is that of the default route. One host has none at all.
            guard let mask = parts[2], mask.dropFirst(address.isVersion4 ? 4 : 8).allSatisfy({ $0 == 0 }) else { continue }
            let router = flags & hasGateway == 0 ? nil : parts[1].flatMap(SocketAddress.init)?.address
            routes.append(DefaultRoute(isVersion4: address.isVersion4, router: router, interfaceIndex: number(start + 4, 2)))
        }
        return routes
    }
}
