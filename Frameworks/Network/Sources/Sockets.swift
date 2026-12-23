import Darwin
import Dispatch
import Foundation

/// A socket, and what its queue does when it can be read or written.
final class Channel {
    let descriptor: Int32
    private let queue: DispatchQueue
    private var reader, writer: (any DispatchSourceProtocol)?
    private var isReading = false, isWriting = false, isClosed = false
    private let onRead, onWrite: () -> Void

    /// The socket is this object's from here on.
    init(_ descriptor: Int32, on queue: DispatchQueue, read: @escaping () -> Void, write: @escaping () -> Void = {}) {
        (self.descriptor, self.queue, onRead, onWrite) = (descriptor, queue, read, write)
    }
    deinit { close() }

    func setReading(_ isOn: Bool) {
        guard !isClosed, isOn != isReading else { return }
        isReading = isOn
        if reader == nil {
            reader = DispatchSource.makeReadSource(fileDescriptor: descriptor, queue: queue)
            reader?.setEventHandler { [weak self] in if let self, isReading { onRead() } }
        }
        if isOn { reader?.resume() } else { reader?.suspend() }
    }
    func setWriting(_ isOn: Bool) {
        guard !isClosed, isOn != isWriting else { return }
        isWriting = isOn
        if writer == nil {
            writer = DispatchSource.makeWriteSource(fileDescriptor: descriptor, queue: queue)
            writer?.setEventHandler { [weak self] in if let self, isWriting { onWrite() } }
        }
        if isOn { writer?.resume() } else { writer?.suspend() }
    }

    func close() {
        guard !isClosed else { return }
        isClosed = true
        // The number may be given to another socket as soon as it is free, so that both sources have to be done with it.
        let group = DispatchGroup(), descriptor = descriptor
        for (source, isOn) in [(reader, isReading), (writer, isWriting)] {
            guard let source else { continue }
            group.enter()
            source.setCancelHandler { group.leave() }
            source.cancel()
            // A source that is suspended would never get to its end.
            if !isOn { source.resume() }
        }
        (reader, writer) = (nil, nil)
        if group.wait(timeout: .now()) == .success { Darwin.close(descriptor) } else { group.notify(queue: queue) { Darwin.close(descriptor) } }
    }
}

enum Sockets {
    /// IPV6_DONTFRAG and IPV6_USE_MIN_MTU of RFC 3542, which netinet6/in6.h only has for those who ask for them.
    private static let ipv6DontFragment: Int32 = 62, ipv6MinimumMTU: Int32 = 42

    static func make(_ family: Int32, isStream: Bool) -> Int32 {
        let descriptor = socket(family, isStream ? SOCK_STREAM : SOCK_DGRAM, 0)
        if descriptor >= 0 { prepare(descriptor) }
        return descriptor
    }
    static func prepare(_ descriptor: Int32) {
        _ = fcntl(descriptor, F_SETFL, fcntl(descriptor, F_GETFL) | O_NONBLOCK)
        _ = fcntl(descriptor, F_SETFD, FD_CLOEXEC)
        // A program isn't stopped because its peer is gone.
        set(descriptor, SOL_SOCKET, SO_NOSIGPIPE, 1)
    }

    @discardableResult static func set(_ descriptor: Int32, _ level: Int32, _ name: Int32, _ value: Int32) -> Bool {
        var value = value
        return setsockopt(descriptor, level, name, &value, socklen_t(MemoryLayout<Int32>.size)) == 0
    }
    static func get(_ descriptor: Int32, _ level: Int32, _ name: Int32) -> Int32 {
        var value: Int32 = 0, size = socklen_t(MemoryLayout<Int32>.size)
        return getsockopt(descriptor, level, name, &value, &size) == 0 ? value : 0
    }

    /// What the options ask of a socket before it is connected or bound.
    static func apply(_ parameters: Parameters, to descriptor: Int32, isVersion4: Bool) {
        let protocols = parameters.stack.protocols.value, settings = parameters.settings.value
        if settings.reusesAddress {
            set(descriptor, SOL_SOCKET, SO_REUSEADDR, 1)
            set(descriptor, SOL_SOCKET, SO_REUSEPORT, 1)
        }
        // Best effort, background, video, voice, responsive data and signaling, as sys/socket.h numbers them.
        let classes: [Int32] = [0, 1, 3, 4, 7, 2]
        if settings.serviceClass != 0, classes.indices.contains(Int(settings.serviceClass)) {
            set(descriptor, SOL_SOCKET, SO_NET_SERVICE_TYPE, classes[Int(settings.serviceClass)])
        }
        if let ip = protocols.internet?.settings.value.ip {
            let level = isVersion4 ? IPPROTO_IP : IPPROTO_IPV6
            if ip.hopLimit != 0 { set(descriptor, level, isVersion4 ? IP_TTL : IPV6_UNICAST_HOPS, Int32(ip.hopLimit)) }
            if ip.disablesFragmentation { set(descriptor, level, isVersion4 ? IP_DONTFRAG : ipv6DontFragment, 1) }
            if ip.disablesMulticastLoopback { set(descriptor, level, isVersion4 ? IP_MULTICAST_LOOP : IPV6_MULTICAST_LOOP, 0) }
            if ip.usesMinimumMTU, !isVersion4 { set(descriptor, level, ipv6MinimumMTU, 1) }
        }
        if protocols.transport?.settings.value.hasNoChecksum == true, protocols.transport?.definition.kind == .udp, isVersion4 {
            set(descriptor, IPPROTO_UDP, UDP_NOCKSUM, 1)
        }
        guard protocols.transport?.definition.kind == .tcp, let tcp = protocols.transport?.settings.value.tcp else { return }
        func option(_ name: Int32, _ value: UInt32) { if value != 0 { set(descriptor, IPPROTO_TCP, name, Int32(clamping: value)) } }
        option(TCP_NODELAY, tcp.hasNoDelay ? 1 : 0)
        option(TCP_NOPUSH, tcp.hasNoPush ? 1 : 0)
        option(TCP_NOOPT, tcp.hasNoOptions ? 1 : 0)
        option(TCP_SENDMOREACKS, tcp.disablesStretching ? 1 : 0)
        option(TCP_RXT_FINDROP, tcp.dropsAfterFinish ? 1 : 0)
        option(TCP_MAXSEG, tcp.segmentSize)
        option(TCP_CONNECTIONTIMEOUT, tcp.connectionTimeout)
        option(PERSIST_TIMEOUT, tcp.persistTimeout)
        option(TCP_RXT_CONNDROPTIME, tcp.dropTime)
        if tcp.keepsAlive {
            set(descriptor, SOL_SOCKET, SO_KEEPALIVE, 1)
            option(TCP_KEEPALIVE, tcp.keepAliveIdle)
            option(TCP_KEEPINTVL, tcp.keepAliveInterval)
            option(TCP_KEEPCNT, tcp.keepAliveCount)
        }
    }

    static func bind(_ descriptor: Int32, to address: SocketAddress) -> Bool { address.access { Darwin.bind(descriptor, $0, $1) == 0 } }
    static func bind(_ descriptor: Int32, to interface: Interface, isVersion4: Bool) -> Bool {
        set(descriptor, isVersion4 ? IPPROTO_IP : IPPROTO_IPV6, isVersion4 ? IP_BOUND_IF : IPV6_BOUND_IF, Int32(interface.index))
    }
}
