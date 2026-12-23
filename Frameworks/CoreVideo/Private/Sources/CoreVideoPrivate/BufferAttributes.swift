/// A value of a dictionary that asks for buffers.
@frozen public indirect enum AttributeValue: Hashable {
    case number(Double)
    case list([AttributeValue])
    case record([String: AttributeValue])
    /// Something that is only passed on.
    case other(AnyHashable)

    var number: Double? { if case .number(let number) = self { number } else { nil } }
    var integer: Int? { number.flatMap { Int(exactly: $0.rounded(.towardZero)) } }
}

/// Why wishes for buffers have no common answer.
public enum AttributeError: Error, Equatable {
    /// A value isn't of the kind it has to be.
    case badValue(String)
    /// Two wishes contradict each other.
    case conflict(String)
}

/// The wishes for a buffer, under the names of the attributes.
public struct BufferAttributes: Equatable {
    public var values: [String: AttributeValue]
    public init(_ values: [String: AttributeValue]) { self.values = values }

    static let sizes = ["Width", "Height"]
    static let alignments = ["BytesPerRowAlignment", "PlaneAlignment"]
    static let edgeNames = ["ExtendedPixelsLeft", "ExtendedPixelsRight", "ExtendedPixelsTop", "ExtendedPixelsBottom"]
    static let records = ["IOSurfaceProperties", "PropagatedAttachments", "NonPropagatedAttachments"]
    static let formats = "PixelFormatType", metal = "MetalCompatibility"
    /// The uses a dictionary can ask for.
    static let uses: [PixelFormat.Use] = PixelFormat.Use.allCases.filter { $0 != .quickDraw && $0 != .openGLTextureCache }

    /// A number, or the standard one if there is none.
    public func integer(_ name: String, default standard: Int) -> Int { values[name]?.integer ?? standard }

    public var edges: Edges {
        Edges(left: integer(Self.edgeNames[0], default: 0), right: integer(Self.edgeNames[1], default: 0),
              top: integer(Self.edgeNames[2], default: 0), bottom: integer(Self.edgeNames[3], default: 0))
    }

    /// The formats that are asked for, the best one first. Nil if any will do.
    public var formats: [PixelFormatCode]? {
        switch values[Self.formats] {
        case .number(let number)?: [PixelFormatCode(number)]
        case .list(let list)?: list.compactMap { $0.number.map { PixelFormatCode($0) } }
        default: nil
        }
    }

    func asks(for name: String) -> Bool { (values[name]?.number ?? 0) != 0 }

    /// Whether the memory has to be a surface that other processors reach.
    public var needSurface: Bool {
        values["IOSurfaceProperties"] != nil || asks(for: Self.metal) || asks(for: PixelFormat.Use.surfaceCoreAnimation.rawValue)
    }

    /// One dictionary with all wishes of several. Names that aren't known are left out.
    ///
    /// - Parameter known: The formats there are.
    public static func resolve(_ wishes: [BufferAttributes], known: [PixelFormat]) throws(AttributeError) -> BufferAttributes {
        var result: [String: AttributeValue] = [:]
        for wish in wishes {
            for name in sizes { try merge(wish, name, &result) { a, b throws(AttributeError) in
                guard a == b else { throw .conflict(name) }
                return a
            } }
            for name in alignments { try merge(wish, name, &result) { a, b throws(AttributeError) in
                guard let a = Int(exactly: a), let b = Int(exactly: b), a >= 0, b >= 0 else { throw .badValue(name) }
                guard max(a, b) < 1 << 31 else { throw .conflict(name) }
                return Double(leastCommonMultiple(a, b))
            } }
            for name in edgeNames { try merge(wish, name, &result) { a, b in max(a, b) } }
            for name in records {
                guard let value = wish.values[name] else { continue }
                guard case .record(let record) = value else { throw .badValue(name) }
                guard case .record(var old)? = result[name] else { result[name] = value; continue }
                for (key, item) in record {
                    guard old[key] == nil || old[key] == item else { throw .conflict(name) }
                    old[key] = item
                }
                result[name] = .record(old)
            }
            for name in uses.map(\.rawValue) + [metal] where wish.asks(for: name) { result[name] = .number(1) }
            if let allocator = wish.values["MemoryAllocator"] {
                guard case .other = allocator else { throw .badValue("MemoryAllocator") }
                guard result["MemoryAllocator"] == nil || result["MemoryAllocator"] == allocator else { throw .conflict("MemoryAllocator") }
                result["MemoryAllocator"] = allocator
            }
        }
        // Formats that no one asks for by name are the ones that work for what is asked.
        let wanted = uses.filter { result[$0.rawValue] != nil }
        var codes = known.filter { format in wanted.allSatisfy { format.uses.contains($0) } }.map(\.code)
        var isFirst = true
        for wish in wishes where wish.values[formats] != nil {
            guard let list = wish.formats, wish.isFormatList else { throw .badValue(formats) }
            codes = isFirst ? list.filter(Set(codes).contains) : codes.filter(Set(list).contains)
            isFirst = false
        }
        guard !codes.isEmpty else { throw .conflict(formats) }
        result[formats] = .list(codes.map { .number(Double($0.number)) })
        return BufferAttributes(result)
    }

    private var isFormatList: Bool {
        guard case .list(let list)? = values[Self.formats] else { return true }
        return list.allSatisfy { $0.number != nil }
    }

    private static func merge(_ wish: BufferAttributes, _ name: String, _ result: inout [String: AttributeValue],
                              _ join: (Double, Double) throws(AttributeError) -> Double) throws(AttributeError) {
        guard let value = wish.values[name] else { return }
        guard let number = value.number else { throw .badValue(name) }
        result[name] = .number(try result[name]?.number.map { old throws(AttributeError) in try join(old, number) } ?? number)
    }

    /// Whether a buffer is as it is wished for.
    ///
    /// - Parameters:
    ///   - format: The buffer's, or nil if it isn't known.
    ///   - surface: Whether its memory is a surface.
    public func allow(width: Int, height: Int, code: PixelFormatCode, format: PixelFormat?, layout: BufferShape, surface: Bool) -> Bool {
        if let wanted = values["Width"]?.integer, wanted != width { return false }
        if let wanted = values["Height"]?.integer, wanted != height { return false }
        if let formats, !formats.contains(code) { return false }
        let row = integer("BytesPerRowAlignment", default: 1), plane = integer("PlaneAlignment", default: 1)
        if row > 1, !layout.rows.allSatisfy({ $0 % row == 0 }) { return false }
        if plane > 1, layout.isPlanar, !layout.offsets.allSatisfy({ $0 % plane == 0 }) { return false }
        let edges = edges, room = layout.edges
        guard room.left >= edges.left, room.right >= edges.right, room.top >= edges.top, room.bottom >= edges.bottom else { return false }
        if !surface, values["IOSurfaceProperties"] != nil || asks(for: Self.metal) { return false }
        // QUIRK: every buffer goes with Core Graphics, even one of a format that says it doesn't. Observed on macOS 27.0;
        // testCompatibility pins it.
        return Self.uses.allSatisfy { use in
            use == .image || use == .bitmapContext || !asks(for: use.rawValue) || format?.uses.contains(use) == true
        }
    }
}

/// What the memory of a buffer is like, whoever laid it out.
public struct BufferShape: Equatable, Sendable {
    public var rows: [Int], offsets: [Int], isPlanar: Bool, edges: Edges
    public init(rows: [Int], offsets: [Int], isPlanar: Bool, edges: Edges) {
        (self.rows, self.offsets, self.isPlanar, self.edges) = (rows, offsets, isPlanar, edges)
    }
}

extension PixelFormatCode {
    /// The code in a number of a dictionary, where the high ones may have been taken for negative numbers.
    init(_ number: Double) {
        self.init(UInt32(truncatingIfNeeded: Int64(exactly: number.rounded(.towardZero)) ?? 0))
    }
}
