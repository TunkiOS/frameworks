#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// An address of version 4 or 6 of the Internet Protocol, as its 4 or 16 bytes.
public struct IPAddress: Hashable, Sendable {
    public let bytes: [UInt8]
    public init?(_ bytes: [UInt8]) {
        guard bytes.count == 4 || bytes.count == 16 else { return nil }
        self.bytes = bytes
    }

    public init?(_ text: String) {
        var four = [UInt8](repeating: 0, count: 4), sixteen = [UInt8](repeating: 0, count: 16)
        // What follows a percent sign names an interface.
        let plain = String(text.prefix { $0 != "%" })
        if inet_pton(AF_INET, plain, &four) == 1 { bytes = four } else if inet_pton(AF_INET6, plain, &sixteen) == 1 { bytes = sixteen } else { return nil }
    }

    public var isVersion4: Bool { bytes.count == 4 }
    public var text: String {
        var buffer = [CChar](repeating: 0, count: 64)
        guard inet_ntop(isVersion4 ? AF_INET : AF_INET6, bytes, &buffer, 64) != nil else { return "" }
        return String(decoding: buffer.prefix { $0 != 0 }.map(UInt8.init(bitPattern:)), as: UTF8.self)
    }

    public var isUnspecified: Bool { bytes.allSatisfy { $0 == 0 } }
    public var isLoopback: Bool { isVersion4 ? bytes[0] == 127 : bytes.dropLast().allSatisfy { $0 == 0 } && bytes[15] == 1 }
    /// Whether the address only means something on the network an interface is on.
    public var isLinkLocal: Bool { isVersion4 ? bytes[0] == 169 && bytes[1] == 254 : bytes[0] == 0xFE && bytes[1] & 0xC0 == 0x80 }
    /// Whether the address is that of several machines.
    public var isMulticast: Bool { isVersion4 ? bytes[0] & 0xF0 == 0xE0 : bytes[0] == 0xFF }
    public var isBroadcast: Bool { isVersion4 && bytes.allSatisfy { $0 == 255 } }

    /// Whether the first bits are the same as another address has.
    public func shares(_ count: Int, bitsWith other: IPAddress) -> Bool {
        guard bytes.count == other.bytes.count else { return false }
        for (index, (one, two)) in zip(bytes, other.bytes).enumerated() {
            let bits = min(max(count - index * 8, 0), 8)
            let mask = bits == 0 ? 0 : UInt8.max << (8 - bits)
            if one & mask != two & mask { return false }
        }
        return true
    }

    /// How many bits a mask such as 255.255.255.0 has.
    public var maskLength: Int { bytes.reduce(0) { $0 + $1.nonzeroBitCount } }
}

/// A socket address as far as the framework looks at one. The bytes are laid out as Darwin has them: a length, a family, and the rest.
public struct SocketAddress: Equatable, Sendable {
    public static let version4: UInt8 = 2, version6: UInt8 = 30
    public let address: IPAddress

    public init?(_ bytes: [UInt8]) {
        guard bytes.count >= 2 else { return nil }
        let length = Int(bytes[0])
        switch bytes[1] {
        case Self.version4 where length >= 8 && bytes.count >= 8: address = IPAddress(Array(bytes[4..<8]))!
        case Self.version6 where length >= 24 && bytes.count >= 24:
            var parts = Array(bytes[8..<24])
            // The kernel keeps the number of the interface inside of an address that is only valid there.
            if IPAddress(parts)!.isLinkLocal { (parts[2], parts[3]) = (0, 0) }
            address = IPAddress(parts)!
        default: return nil
        }
    }
}
