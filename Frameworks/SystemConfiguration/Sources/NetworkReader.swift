import Darwin
import Foundation
import SystemConfigurationPrivate

/// Asks the kernel, and the files that are there, what the store and the preferences are made of.
enum NetworkReader {
    static func current() -> NetworkState {
        var state = NetworkState(interfaces: interfaces())
        state.routes = routes()
        if let file = try? String(contentsOfFile: "/etc/resolv.conf", encoding: .utf8) { state.resolver = Resolver(file: file) }
        return state
    }

    private static func bytes(_ address: UnsafePointer<sockaddr>?) -> [UInt8]? {
        address.map { Array(UnsafeRawBufferPointer(start: $0, count: max(Int($0.pointee.sa_len), 2))) }
    }

    static func interfaces() -> [Interface] {
        var first: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&first) == 0 else { return [] }
        defer { freeifaddrs(first) }
        var interfaces: [Interface] = []
        for item in sequence(first: first, next: { $0?.pointee.ifa_next }) {
            guard let entry = item?.pointee, let address = bytes(entry.ifa_addr) else { continue }
            let name = String(cString: entry.ifa_name)
            guard Int32(address[1]) == AF_LINK, address.count >= 8 else {
                guard let index = interfaces.firstIndex(where: { $0.name == name }), let found = SocketAddress(address)?.address else { continue }
                // A mask can leave out zeros at its end, and its family.
                let mask = (bytes(entry.ifa_netmask) ?? []).dropFirst(found.isVersion4 ? 4 : 8).prefix(found.bytes.count)
                let hasBroadcast = Int32(bitPattern: entry.ifa_flags) & IFF_BROADCAST != 0 || interfaces[index].kind == .loopback
                interfaces[index].addresses.append(InterfaceAddress(address: found, prefixLength: mask.reduce(0) { $0 + $1.nonzeroBitCount },
                                                                    broadcast: hasBroadcast ? bytes(entry.ifa_dstaddr).flatMap(SocketAddress.init)?.address : nil))
                continue
            }
            // The index is at byte 2, the lengths of the name and of the hardware address at 5 and 6, and both follow at 8.
            let start = 8 + Int(address[5]), flags = Int32(bitPattern: entry.ifa_flags), data = entry.ifa_data?.loadUnaligned(as: if_data.self)
            let kind: Interface.Kind = flags & IFF_LOOPBACK != 0 ? .loopback : data?.ifi_type == 6 ? .ethernet : .other
            interfaces.append(Interface(
                name: name, index: Int(address[2]) | Int(address[3]) << 8, kind: kind, isActive: flags & IFF_UP != 0 && flags & IFF_RUNNING != 0,
                isPointToPoint: flags & IFF_POINTOPOINT != 0, hardwareAddress: Array(address.dropFirst(start).prefix(Int(address[6]))),
                mtu: Int(data?.ifi_mtu ?? 0), isWireless: isWireless(name)))
        }
        return interfaces
    }

    /// Whether an interface's medium is Wi-Fi.
    private static func isWireless(_ name: String) -> Bool {
        let descriptor = socket(AF_INET, SOCK_DGRAM, 0)
        guard descriptor >= 0 else { return name.hasPrefix("wl") }
        defer { close(descriptor) }
        // The request SIOCGIFMEDIA of net/if_media.h, whose structure has the name, five numbers of which the first is the medium, and a pointer.
        let size = 44, request = UInt(0xC000_0000 | size << 16 | 0x69 << 8 | 56)
        var structure = [UInt8](repeating: 0, count: size)
        structure.replaceSubrange(0..<min(name.utf8.count, 15), with: name.utf8.prefix(15))
        guard ioctl(descriptor, request, &structure) == 0 else { return name.hasPrefix("wl") }
        return structure[16] & 0xE0 == 0x80
    }

    private static func routes() -> [DefaultRoute] {
        // The routing table, of every family.
        var name: [Int32] = [CTL_NET, PF_ROUTE, 0, 0, 1, 0], size = 0
        guard sysctl(&name, 6, nil, &size, nil, 0) == 0 else { return [] }
        // It can grow until it is read.
        size += 4096
        var bytes = [UInt8](repeating: 0, count: size)
        guard sysctl(&name, 6, &bytes, &size, nil, 0) == 0 else { return [] }
        return NetworkState.routes(in: Array(bytes.prefix(size)))
    }

    static func hostName() -> String {
        var buffer = [CChar](repeating: 0, count: 256)
        return gethostname(&buffer, 255) == 0 ? String(cString: buffer) : ""
    }

    static func user() -> ConsoleUser? {
        guard let entry = getpwuid(getuid())?.pointee, let name = entry.pw_name else { return nil }
        return ConsoleUser(name: String(cString: name), user: entry.pw_uid, group: entry.pw_gid)
    }

    /// The preferences of the system, or what they would be if nobody has made any.
    static func preferences(_ interfaces: [Interface]) -> PreferenceTree {
        let file = PreferenceTree(NSDictionary(contentsOfFile: Preferences.path(for: nil)).map(StoreDictionary.init) ?? [:])
        guard file.currentSet == nil else { return file }
        let name = StoreContents.localName(hostName())
        return NetworkConfiguration.standard(for: InterfaceDescription.all(in: interfaces), computerName: name, hostName: name)
    }

    static func contents(_ network: NetworkState) -> StoreDictionary {
        StoreContents.all(network: network, preferences: preferences(network.interfaces), user: user())
    }
}

/// Something that wants to hear when the network changes.
protocol NetworkObserver: AnyObject {
    func networkChanged(_ network: NetworkState, keys: [String])
}

/// Looks at the network each time the kernel says that something about it changed.
final class NetworkWatcher {
    static let shared = NetworkWatcher()
    private let queue = DispatchQueue(label: "SystemConfiguration.network")
    private struct Weak { weak var observer: (any NetworkObserver)? }
    private var observers: [Weak] = [], contents: StoreDictionary = [:]
    private var source: (any DispatchSourceProtocol)?, willLook = false

    func add(_ observer: any NetworkObserver) {
        queue.sync {
            start()
            observers.removeAll { $0.observer == nil || $0.observer === observer }
            observers.append(Weak(observer: observer))
        }
    }
    func remove(_ observer: any NetworkObserver) { queue.sync { observers.removeAll { $0.observer == nil || $0.observer === observer } } }

    private func start() {
        guard source == nil else { return }
        contents = NetworkReader.contents(NetworkReader.current())
        let descriptor = socket(PF_ROUTE, SOCK_RAW, 0)
        if descriptor >= 0 {
            _ = fcntl(descriptor, F_SETFL, O_NONBLOCK)
            let source = DispatchSource.makeReadSource(fileDescriptor: descriptor, queue: queue)
            source.setEventHandler { [unowned self] in
                var buffer = [UInt8](repeating: 0, count: 4096)
                while read(descriptor, &buffer, buffer.count) > 0 {}
                lookSoon()
            }
            source.resume()
            self.source = source
        } else {
            // Without the kernel's word, look now and then.
            let timer = DispatchSource.makeTimerSource(queue: queue)
            timer.schedule(deadline: .now() + 2, repeating: 2, leeway: .milliseconds(500))
            timer.setEventHandler { [unowned self] in look() }
            timer.resume()
            source = timer
        }
    }

    /// One change comes as several messages, so this waits for the others.
    private func lookSoon() {
        guard !willLook else { return }
        willLook = true
        queue.asyncAfter(deadline: .now() + .milliseconds(100)) { [self] in
            willLook = false
            look()
        }
    }

    private func look() {
        let network = NetworkReader.current(), new = NetworkReader.contents(network), keys = changedKeys(from: contents, to: new)
        contents = new
        guard !keys.isEmpty else { return }
        for observer in observers.compactMap(\.observer) { observer.networkChanged(network, keys: keys) }
    }
}
