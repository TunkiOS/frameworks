/// What a component of a pixel is.
public struct SurfaceComponent: Equatable, Sendable {
    public var name = 0, type = 0, range = 0, bitDepth = 0, bitOffset = 0
    public init() {}

    static let limit = 4

    /// The components that some lists tell of. The lists that are there have to be of one length.
    static func read(_ properties: [String: SurfaceProperty]) throws(LayoutError) -> [SurfaceComponent] {
        let fields: [(String, WritableKeyPath<SurfaceComponent, Int>)] = [
            ("Names", \.name), ("Types", \.type), ("Ranges", \.range), ("BitDepths", \.bitDepth), ("BitOffsets", \.bitOffset),
        ]
        var components: [SurfaceComponent]?
        for (field, path) in fields {
            let key = "IOSurfacePlaneComponent" + field
            guard let numbers = try properties.numbers(key) else { continue }
            var known = components ?? Array(repeating: SurfaceComponent(), count: numbers.count)
            guard known.count == numbers.count, numbers.count <= limit else { throw .badProperty(key) }
            for (index, number) in numbers.enumerated() { known[index][keyPath: path] = number }
            components = known
        }
        return components ?? []
    }
}

/// Rows of elements in the memory of a surface: one plane, or all of one that has no planes.
public struct SurfaceGrid: Equatable, Sendable {
    public var width = 0, height = 0
    public var bytesPerElement = 1, elementWidth = 1, elementHeight = 1
    public var bytesPerRow = 0
    /// Where it starts in the memory.
    public var offset = 0
    public var components: [SurfaceComponent] = []

    var elementRows: Int { (height + elementHeight - 1) / elementHeight }
    var rowLength: Int { (width + elementWidth - 1) / elementWidth * bytesPerElement }
    /// The bytes of all rows.
    var size: Int { elementRows * bytesPerRow }
    /// The bytes that are needed at least, as the last row may end with its last element. Nil if there are bytes but no rows.
    var leastSize: Int? {
        if elementRows == 0 { return bytesPerRow == 0 ? 0 : nil }
        return (elementRows - 1) * bytesPerRow + rowLength
    }

    /// The largest number that a size or a count may be, so that no product overflows.
    static let limit = 1 << 28

    init(_ properties: [String: SurfaceProperty], prefix: String) throws(LayoutError) {
        func read(_ name: String, _ standard: Int, least: Int = 0) throws(LayoutError) -> Int {
            let value = try properties.number(prefix + name, default: standard, least: least)
            guard value <= Self.limit else { throw .badProperty(prefix + name) }
            return value
        }
        width = try read("Width", 0)
        height = try read("Height", 0)
        bytesPerElement = try read("BytesPerElement", 1, least: 1)
        elementWidth = try read("ElementWidth", 1, least: 1)
        elementHeight = try read("ElementHeight", 1, least: 1)
        let (length, overflow) = ((width + elementWidth - 1) / elementWidth).multipliedReportingOverflow(by: bytesPerElement)
        guard !overflow, length <= Self.limit else { throw .badProperty(prefix + "BytesPerElement") }
        bytesPerRow = try read("BytesPerRow", SurfaceLimits.roundUp(length, to: SurfaceLimits.rowAlignment))
        guard bytesPerRow >= length else { throw .tooSmall }
        components = try SurfaceComponent.read(properties)
    }
}

/// How the memory of a surface is used.
public struct SurfaceLayout: Equatable, Sendable {
    /// The surface as a whole.
    public let whole: SurfaceGrid
    /// Its planes, if it has any.
    public let planes: [SurfaceGrid]
    public let allocationSize: Int
    public let pixelFormat: UInt32
    public let subsampling: Int
    public let allowsPixelSizeCasting: Bool

    /// Works out the layout. Whatever isn't said gets the usual value: rows of whole 128 bytes, and planes on pages of their own.
    public init(_ properties: [String: SurfaceProperty], pageSize: Int) throws(LayoutError) {
        var whole = try SurfaceGrid(properties, prefix: "IOSurface")
        whole.offset = try properties.number("IOSurfaceOffset", default: 0)
        guard whole.offset <= SurfaceGrid.limit else { throw .badProperty("IOSurfaceOffset") }
        var planes: [SurfaceGrid] = []
        var end = whole.offset + whole.size
        var leastEnd = whole.leastSize.map { whole.offset + $0 }
        if let records = properties["IOSurfacePlaneInfo"]?.records {
            guard whole.width > 0, whole.height > 0, !records.isEmpty else { throw .noSize }
            end = 0
            for record in records {
                guard let record else { throw .badProperty("IOSurfacePlaneInfo") }
                var plane = try SurfaceGrid(record, prefix: "IOSurfacePlane")
                guard plane.width > 0, plane.height > 0, let least = plane.leastSize else { throw .noSize }
                // An address of the caller's own can't be used.
                guard record["IOSurfacePlaneBase"] == nil else { throw .badProperty("IOSurfacePlaneBase") }
                plane.offset = try record.number("IOSurfacePlaneOffset", default: SurfaceLimits.roundUp(end, to: pageSize))
                let size = try record.number("IOSurfacePlaneSize", default: plane.size)
                guard size >= least, plane.offset >= end else { throw .tooSmall }
                let (planeEnd, overflow) = plane.offset.addingReportingOverflow(size)
                guard !overflow, planeEnd < 1 << 40 else { throw .badProperty("IOSurfacePlaneSize") }
                end = planeEnd
                planes.append(plane)
            }
            leastEnd = end
        }
        if properties["IOSurfaceAllocSize"] != nil {
            allocationSize = try properties.number("IOSurfaceAllocSize", default: 0, least: 1)
            guard let leastEnd, allocationSize >= leastEnd, allocationSize < 1 << 40 else { throw .tooSmall }
        } else {
            guard whole.width > 0, whole.height > 0 else { throw .noSize }
            allocationSize = SurfaceLimits.roundUp(end, to: pageSize)
        }
        self.whole = whole
        self.planes = planes
        pixelFormat = UInt32(truncatingIfNeeded: try properties.number("IOSurfacePixelFormat", default: 0, least: .min))
        subsampling = try properties.number("IOSurfaceSubsampling", default: 0, least: .min)
        allowsPixelSizeCasting = try properties.number("IOSurfacePixelSizeCastingAllowed", default: 1, least: .min) != 0
    }

    /// A plane. The first one of a surface without planes is the surface itself.
    public func grid(at index: Int) -> SurfaceGrid? {
        if planes.isEmpty { return index == 0 ? whole : nil }
        return planes.indices.contains(index) ? planes[index] : nil
    }
}
