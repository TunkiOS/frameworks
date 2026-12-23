/// A route to everywhere that has no route of its own.
public struct DefaultRoute: Equatable, Sendable {
    public let isVersion4: Bool
    /// The socket address of the router, unless the interface leads there itself.
    public let router: [UInt8]?
    public let interfaceIndex: Int

    /// The default routes, those that count for one interface alone after the others, among the messages of the kernel's routing table, whose layout is that of `rt_msghdr` in `net/route.h`.
    public static func all(in table: [UInt8]) -> [DefaultRoute] {
        func number(_ offset: Int, _ size: Int) -> Int { (0..<size).reduce(0) { $0 | Int(table[offset + $1]) << ($1 * 8) } }
        let headerSize = 92, isUp = 0x1, hasGateway = 0x2, isScoped = 0x100_0000
        var routes: [DefaultRoute] = [], scoped: [DefaultRoute] = [], start = 0
        while start + headerSize <= table.count {
            let length = number(start, 2), end = start + length
            guard length >= headerSize, end <= table.count else { break }
            defer { start = end }
            let flags = number(start + 8, 4), present = number(start + 12, 4)
            guard flags & isUp != 0 else { continue }
            var parts: [Int: [UInt8]] = [:], position = start + headerSize
            for bit in 0..<8 where present & (1 << bit) != 0 && position < end {
                let size = Int(table[position])
                parts[bit] = Array(table[position..<min(position + size, end)])
                position += size == 0 ? 4 : (size + 3) & ~3
            }
            // The families are 2 and 30. An address begins at byte 4 or 8.
            guard let destination = parts[0], destination.count >= 2, [2, 30].contains(destination[1]), let mask = parts[2] else { continue }
            let isVersion4 = destination[1] == 2, address = isVersion4 ? 4..<8 : 8..<24
            guard destination.enumerated().allSatisfy({ !address.contains($0.offset) || $0.element == 0 }),
                  mask.dropFirst(address.lowerBound).allSatisfy({ $0 == 0 }) else { continue }
            let router = flags & hasGateway == 0 ? nil : parts[1].flatMap { $0.count > 2 && $0[1] == destination[1] ? $0 : nil }
            let route = DefaultRoute(isVersion4: isVersion4, router: router, interfaceIndex: number(start + 4, 2))
            if flags & isScoped == 0 { routes.append(route) } else { scoped.append(route) }
        }
        return routes + scoped
    }
}
