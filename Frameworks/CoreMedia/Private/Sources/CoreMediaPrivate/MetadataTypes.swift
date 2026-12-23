import Foundation

/// The types of metadata values by name: the basic ones, and those that a program defines as special cases of others.
public final class MetadataTypeRegistry: @unchecked Sendable {
    private struct Entry {
        var description: String
        var parents: [String]
    }

    private let lock = NSLock()
    public let baseNames: [String]
    private var entries: [String: Entry]

    public init() {
        baseNames = Self.base.map(\.name)
        entries = Dictionary(uniqueKeysWithValues: Self.base.map { ($0.name, Entry(description: $0.description, parents: [])) })
        for type in Self.special { entries[type.name] = Entry(description: type.description, parents: [type.parent]) }
    }

    public func isRegistered(_ name: String) -> Bool { lock.withLock { entries[name] != nil } }
    public func isBase(_ name: String) -> Bool { baseNames.contains(name) }
    public func description(of name: String) -> String? { lock.withLock { entries[name]?.description } }

    /// Those a type was registered to conform to, or nil for a basic or unknown type.
    public func parents(of name: String) -> [String]? {
        lock.withLock { entries[name].flatMap { $0.parents.isEmpty ? nil : $0.parents } }
    }

    /// The basic types that a type comes from. The caller has the lock.
    private func bases(of name: String) -> Set<String> {
        guard let entry = entries[name] else { return [] }
        return entry.parents.isEmpty ? [name] : entry.parents.reduce(into: []) { $0.formUnion(bases(of: $1)) }
    }

    public func base(of name: String) -> String? { lock.withLock { bases(of: name).first } }

    public func conforms(_ name: String, to other: String) -> Bool {
        lock.withLock {
            var rest = [name]
            while let next = rest.popLast() {
                guard let entry = entries[next] else { continue }
                if next == other { return true }
                rest += entry.parents
            }
            return false
        }
    }

    /// Defines a type. It must come from exactly one basic type.
    public func register(_ name: String, description: String, parents: [String]) throws(MediaError) {
        if isBase(name) { throw MediaError(-16313) }
        let code: Int32 = lock.withLock {
            let bases = parents.reduce(into: Set<String>()) { $0.formUnion(self.bases(of: $1)) }
            guard bases.count == 1 else { return bases.isEmpty ? -16314 : -16315 }
            if entries[name] == nil { entries[name] = Entry(description: description, parents: parents) }
            return 0
        }
        if code != 0 { throw MediaError(code) }
    }
}

extension MetadataTypeRegistry {
    private static let special: [(name: String, description: String, parent: String)] = [
        ("com.apple.quicktime.location.ISO6709", "location in ISO 6709 format", "com.apple.metadata.datatype.UTF-8"),
        ("com.apple.quicktime.direction", "direction", "com.apple.metadata.datatype.UTF-8"),
        ("com.apple.quicktime.uuid", "UUID", "com.apple.metadata.datatype.UTF-8"),
        ("com.apple.quicktime.milli-lux", "1/1000th of a Lux", "com.apple.metadata.datatype.uint32"),
    ]

    private static let base: [(name: String, description: String)] = [
        ("com.apple.metadata.datatype.raw-data", "Raw data"),
        ("com.apple.metadata.datatype.UTF-8", "UTF-8 string"),
        ("com.apple.metadata.datatype.UTF-16", "UTF-16 string"),
        ("com.apple.metadata.datatype.MacRoman", "MacRoman string"),
        ("com.apple.metadata.datatype.ISO-8859-1", "ISO-8859-1 string"),
        ("com.apple.metadata.datatype.GIF", "GIF image"),
        ("com.apple.metadata.datatype.JPEG", "JPEG image"),
        ("com.apple.metadata.datatype.PNG", "PNG image"),
        ("com.apple.metadata.datatype.BMP", "BMP image"),
        ("com.apple.metadata.datatype.float32", "32-bit big endian float"),
        ("com.apple.metadata.datatype.float64", "64-bit big endian float"),
        ("com.apple.metadata.datatype.int8", "8 bit integer"),
        ("com.apple.metadata.datatype.int16", "16-bit big endian integer"),
        ("com.apple.metadata.datatype.int32", "32-bit big endian integer"),
        ("com.apple.metadata.datatype.int64", "64-bit big endian integer"),
        ("com.apple.metadata.datatype.uint8", "Unsigned 8 bit integer"),
        ("com.apple.metadata.datatype.uint16", "Unsigned 16-bit big endian integer"),
        ("com.apple.metadata.datatype.uint32", "Unsigned 32-bit big endian integer"),
        ("com.apple.metadata.datatype.uint64", "Unsigned 64-bit big endian integer"),
        ("com.apple.metadata.datatype.point-float32", "X-Y point using 32-bit big endian floats"),
        ("com.apple.metadata.datatype.dimensions-float32", "Width-Height using 32-bit big endian floats"),
        ("com.apple.metadata.datatype.rectangle-float32", "Rectangle using 32-bit big endian floats"),
        ("com.apple.metadata.affine-transform-float64", "3x3 affine transform using 64-bit big endian floats"),
        ("com.apple.metadata.datatype.polygon-float32", "Polygon using 32-bit big endian floats"),
        ("com.apple.metadata.datatype.polyline-float32", "Polyline using 32-bit big endian floats"),
        ("com.apple.metadata.datatype.JSON", "UTF-8 encoded JSON data"),
        ("com.apple.metadata.perspective-transform-float64", "3x3 perspective transform using 64-bit big endian floats"),
        ("com.apple.metadata.datatype.raster-rectangle-value", "Array of 6 unsigned 16-bit big endian integers"),
        ("com.apple.metadata.datatype.extended-raster-rectangle-value",
         "Array of 6 unsigned 16-bit big endian integers, followed by the numbers of left and right edge "
            + "points, followed by the inset edge points"),
        ("com.apple.metadata.datatype.video-atlas-layout-value",
         "Three unsigned 16-bit big endian integers, followed by array of 5 unsigned 32/16-bit big endian "
            + "integers"),
    ]
}
