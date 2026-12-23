import Darwin
import Foundation

/// An address of a socket: of IPv4, IPv6, or a file.
struct SocketAddress: Hashable, @unchecked Sendable {
    private(set) var bytes: [UInt8]

    /// `nil` for one without a length.
    init?(_ address: UnsafePointer<sockaddr>?) {
        guard let address, address.pointee.sa_len >= 2 else { return nil }
        bytes = Array(UnsafeRawBufferPointer(start: address, count: Int(address.pointee.sa_len)))
    }
    init?(_ bytes: [UInt8]) {
        guard bytes.count >= 2 else { return nil }
        self.bytes = bytes
    }

    /// An address that is written as a number, with the zone of an IPv6 address.
    init?(numeric text: String, port: UInt16) {
        guard let found = Self.look(up: text, flags: AI_NUMERICHOST).addresses.first else { return nil }
        self = found
        self.port = port
    }

    /// Every address of the machine.
    static func any(isVersion4: Bool, port: UInt16) -> SocketAddress { SocketAddress(numeric: isVersion4 ? "0.0.0.0" : "::", port: port)! }

    /// Asks the system's resolver. It can take a while.
    static func look(up name: String, flags: Int32 = 0) -> (addresses: [SocketAddress], status: Int32) {
        var hints = addrinfo(), list: UnsafeMutablePointer<addrinfo>?
        (hints.ai_socktype, hints.ai_flags) = (SOCK_STREAM, flags)
        let status = getaddrinfo(name, nil, &hints, &list)
        guard status == 0 else { return ([], status) }
        defer { freeaddrinfo(list) }
        return (sequence(first: list, next: { $0?.pointee.ai_next }).compactMap { SocketAddress($0?.pointee.ai_addr) }.filter(\.isInternet), 0)
    }

    /// A filled in address by one of the socket functions.
    static func from(_ body: (UnsafeMutablePointer<sockaddr>, UnsafeMutablePointer<socklen_t>) -> Int32) -> (SocketAddress?, Int32) {
        var storage = sockaddr_storage(), length = socklen_t(MemoryLayout<sockaddr_storage>.size)
        let result = withUnsafeMutablePointer(to: &storage) { $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { body($0, &length) } }
        guard result >= 0, length >= 2 else { return (nil, result) }
        return (withUnsafeBytes(of: storage) { SocketAddress(Array($0.prefix(Int(length)))) }, result)
    }
    static func local(_ descriptor: Int32) -> SocketAddress? { from { getsockname(descriptor, $0, $1) }.0 }
    static func remote(_ descriptor: Int32) -> SocketAddress? { from { getpeername(descriptor, $0, $1) }.0 }

    func access<Result>(_ body: (UnsafePointer<sockaddr>, socklen_t) -> Result) -> Result {
        // The memory of an array is aligned for the numbers in it.
        bytes.withUnsafeBytes { body($0.baseAddress!.assumingMemoryBound(to: sockaddr.self), socklen_t($0.count)) }
    }

    var family: Int32 { Int32(bytes[1]) }
    var isVersion4: Bool { family == AF_INET }
    var isInternet: Bool { isVersion4 && bytes.count >= 16 || family == AF_INET6 && bytes.count >= 28 }

    var port: UInt16 {
        get { isInternet ? UInt16(bytes[2]) << 8 | UInt16(bytes[3]) : 0 }
        set { if isInternet { bytes.replaceSubrange(2..<4, with: [UInt8(newValue >> 8), UInt8(newValue & 0xff)]) } }
    }
    /// The address itself, in the order of the network.
    var number: ArraySlice<UInt8> { isInternet ? (isVersion4 ? bytes[4..<8] : bytes[8..<24]) : [] }
    var isMulticast: Bool { isInternet && (isVersion4 ? number.first! & 0xf0 == 0xe0 : number.first! == 0xff) }
    var isLoopback: Bool { isInternet && (isVersion4 ? number.first! == 127 : number.dropLast().allSatisfy { $0 == 0 } && number.last! == 1) }

    /// The number as it is written, with its zone if there is one.
    var text: String {
        guard isInternet else {
            return String(decoding: bytes.dropFirst(2).prefix { $0 != 0 }, as: UTF8.self)
        }
        var buffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        guard access({ getnameinfo($0, $1, &buffer, socklen_t(buffer.count), nil, 0, NI_NUMERICHOST) }) == 0 else { return "" }
        return String(cString: buffer)
    }
    var textWithoutZone: String { String(text.prefix { $0 != "%" }) }
    var textWithPort: String { isInternet ? text + (isVersion4 ? ":" : ".") + String(port) : text }
}
