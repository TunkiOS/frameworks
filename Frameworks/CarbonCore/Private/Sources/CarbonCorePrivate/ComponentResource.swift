// The 'thng' resource, which describes a component in a file: what it is, and which resources its code and its texts are in.

public struct ComponentResource: Equatable, Sendable {

    /// The type of the resource, and that of one with the name of a function of the file's code.
    public static let type: UInt32 = 0x7468_6E67, functionType: UInt32 = 0x646C_6C65

    /// A resource by its type and ID. A type of 0 is none.
    public struct Place: Equatable, Sendable {
        public var type: UInt32, id: Int16
    }

    /// What a component is on one kind of processor.
    public struct Platform: Equatable, Sendable {
        public var flags: UInt32, code: Place, kind: Int16
    }

    public var descriptor: ComponentDescriptor
    public var code: Place, name: Place, info: Place, icon: Place
    public var version: UInt32 = 0, registration: UInt32 = 0, iconFamily: Int16 = 0
    public var platforms: [Platform] = []

    private static let hasPlatforms: UInt32 = 1 << 3

    /// The number of the kind of code this process runs: functions by their names, for PowerPC or Intel.
    public static let currentPlatform: Int16 = {
        #if _endian(big)
        return 5
        #else
        return 6
        #endif
    }()

    /// The sizes of the resource's numbers in their order, of so many bytes.
    private static func fields(_ size: Int) -> [Int] {
        let place = [4, 2], short = [4, 4, 4, 4, 4] + place + place + place + place
        guard size >= 58 else { return short }
        return short + [4, 4, 2, 4] + Array(repeating: [4] + place + [2], count: (size - 58) / 12).joined()
    }

    /// Reads a resource whose numbers have their most significant bytes first or last; nil for one that is too short.
    public init?(_ bytes: [UInt8], isBigEndian: Bool) {
        let sizes = Self.fields(bytes.count)
        guard bytes.count >= 44 else { return nil }
        var offset = 0, index = 0
        func next() -> UInt32 {
            let field = bytes[offset ..< offset + sizes[index]]
            offset += sizes[index]
            index += 1
            return isBigEndian ? field.reduce(0) { $0 << 8 | UInt32($1) } : field.reversed().reduce(0) { $0 << 8 | UInt32($1) }
        }
        func short() -> Int16 { Int16(truncatingIfNeeded: next()) }
        func place() -> Place { Place(type: next(), id: short()) }
        descriptor = ComponentDescriptor(type: next(), subtype: next(), manufacturer: next(), flags: next(), mask: next())
        (code, name, info, icon) = (place(), place(), place(), place())
        guard bytes.count >= 58 else { return }
        version = next()
        registration = next()
        iconFamily = short()
        let count = min(Int(next()), (bytes.count - 58) / 12)
        platforms = (0 ..< count).map { _ in Platform(flags: next(), code: place(), kind: short()) }
    }

    /// The bytes with each number's turned around.
    public static func swapped(_ bytes: [UInt8]) -> [UInt8] {
        guard bytes.count >= 44 else { return bytes }
        var result = bytes, offset = 0
        for size in fields(bytes.count) {
            result.replaceSubrange(offset ..< offset + size, with: bytes[offset ..< offset + size].reversed())
            offset += size
        }
        return result
    }

    /// The component as it is on a kind of processor, and where its code is; nil if it has none for it.
    public func component(on platform: Int16 = Self.currentPlatform) -> (descriptor: ComponentDescriptor, code: Place)? {
        guard registration & Self.hasPlatforms != 0 else { return (descriptor, code) }
        guard let found = platforms.first(where: { $0.kind == platform }) else { return nil }
        var descriptor = descriptor
        descriptor.flags = found.flags
        return (descriptor, found.code)
    }
}
