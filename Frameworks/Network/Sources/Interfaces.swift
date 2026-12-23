import Darwin
import Foundation
import NetworkPrivate

/// What is behind nw_interface_t.
final class Interface: NSObject, OS_nw_interface {
    let name: Text
    let index: UInt32
    let kind: InterfaceKind
    init(_ name: String, index: UInt32, kind: InterfaceKind) { (self.name, self.index, self.kind) = (Text(name), index, kind) }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? Interface else { return false }
        return index == other.index && name.string == other.name.string
    }
    override var hash: Int { Int(index) }
    override var description: String { name.string }
}

@_cdecl("nw_interface_get_name") public func interfaceName(_ object: AnyObject?) -> CText? { (object as? Interface)?.name.pointer }
@_cdecl("nw_interface_get_index") public func interfaceIndex(_ object: AnyObject?) -> UInt32 { (object as? Interface)?.index ?? 0 }
@_cdecl("nw_interface_get_type") public func interfaceKind(_ object: AnyObject?) -> UInt32 { (object as? Interface)?.kind.rawValue ?? 0 }

/// What the kernel says of the interfaces and of the routes.
struct NetworkSnapshot {
    struct Link {
        let interface: Interface
        let isUp: Bool
        let mtu: Int
        var addresses: [SocketAddress] = []
        /// Whether something but the machine itself, or its neighbours, can be reached with the addresses of a family.
        func reaches(isVersion4: Bool) -> Bool {
            addresses.contains { address in
                guard address.isVersion4 == isVersion4, !address.isLoopback else { return false }
                let number = Array(address.number)
                return isVersion4 ? !(number[0] == 169 && number[1] == 254) : !(number[0] == 0xfe && number[1] & 0xc0 == 0x80)
            }
        }
    }

    private(set) var links: [Link] = []
    let routes: [DefaultRoute]

    init() {
        routes = Self.readRoutes()
        var first: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&first) == 0 else { return }
        defer { freeifaddrs(first) }
        for item in sequence(first: first, next: { $0?.pointee.ifa_next }) {
            guard let entry = item?.pointee, let address = SocketAddress(entry.ifa_addr) else { continue }
            let name = String(cString: entry.ifa_name)
            if address.isInternet {
                if let index = links.firstIndex(where: { $0.interface.name.string == name }) { links[index].addresses.append(address) }
            } else if address.family == AF_LINK {
                let flags = Int32(bitPattern: entry.ifa_flags), data = entry.ifa_data?.loadUnaligned(as: if_data.self)
                let interface = Interface(name, index: if_nametoindex(name), kind: Self.kind(name, flags: flags, type: data?.ifi_type))
                links.append(Link(interface: interface, isUp: flags & IFF_UP != 0 && flags & IFF_RUNNING != 0, mtu: Int(data?.ifi_mtu ?? 0)))
            }
        }
    }

    private static func kind(_ name: String, flags: Int32, type: UInt8?) -> InterfaceKind {
        if flags & IFF_LOOPBACK != 0 { return .loopback }
        if name.hasPrefix("pdp_ip") { return .cellular }
        guard flags & IFF_POINTOPOINT == 0, type == 6 else { return .other }
        return isWireless(name) ? .wifi : .wired
    }

    /// Whether an interface's medium is Wi-Fi.
    private static func isWireless(_ name: String) -> Bool {
        let descriptor = socket(AF_INET, SOCK_DGRAM, 0)
        guard descriptor >= 0 else { return false }
        defer { close(descriptor) }
        // The request SIOCGIFMEDIA of net/if_media.h, whose structure has the name, five numbers of which the first is the medium, and a pointer.
        let size = 44, request = UInt(0xC000_0000 | size << 16 | 0x69 << 8 | 56)
        var structure = [UInt8](repeating: 0, count: size)
        structure.replaceSubrange(0..<min(name.utf8.count, 15), with: name.utf8.prefix(15))
        guard ioctl(descriptor, request, &structure) == 0 else { return false }
        return structure[16] & 0xE0 == 0x80
    }

    private static func readRoutes() -> [DefaultRoute] {
        var name: [Int32] = [CTL_NET, PF_ROUTE, 0, 0, 1, 0], size = 0
        guard sysctl(&name, 6, nil, &size, nil, 0) == 0 else { return [] }
        // The table can grow until it is read.
        size += 4096
        var bytes = [UInt8](repeating: 0, count: size)
        guard sysctl(&name, 6, &bytes, &size, nil, 0) == 0 else { return [] }
        return DefaultRoute.all(in: Array(bytes.prefix(size)))
    }

    /// The interface that has an address.
    func link(with address: SocketAddress?) -> Link? {
        guard let address else { return nil }
        // IPv4 in IPv6, as a listener for both has it.
        let mapped = !address.isVersion4 && address.isInternet && address.number.prefix(12).elementsEqual([UInt8](repeating: 0, count: 10) + [255, 255])
        return links.first { link in
            link.addresses.contains { $0.number == address.number || (mapped && $0.isVersion4 && $0.number.elementsEqual(address.number.suffix(4))) }
        }
    }

    /// Those with a default route first, in the order of the routes.
    var linksInOrder: [Link] {
        let first = routes.reduce(into: [Int]()) { if !$0.contains($1.interfaceIndex) { $0.append($1.interfaceIndex) } }
        func rank(_ link: Link) -> Int { first.firstIndex(of: Int(link.interface.index)) ?? first.count }
        return links.enumerated().sorted { (rank($0.element), $0.offset) < (rank($1.element), $1.offset) }.map(\.element)
    }
}
