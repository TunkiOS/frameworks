import CoreGraphics
import CoreVideoPrivate
import Foundation
import os

// Each class or method here is declared in Internal.h for the Objective-C sources.

/// Pixel formats, and those a program has told of.
private struct FormatTable {
    var formats: [UInt32: Format] = [:]
    var codes: [UInt32] = []

    init() {
        for format in PixelFormat.standard { set(Format(format, details: Format.details(of: format))) }
    }

    mutating func set(_ format: Format) {
        if formats.updateValue(format, forKey: format.code) == nil { codes.append(format.code) }
    }
}

@objc(CVXFormat)
final class Format: NSObject {
    private static let table = OSAllocatedUnfairLock(uncheckedState: FormatTable())

    let format: PixelFormat
    @objc let details: NSDictionary
    @objc var code: UInt32 { format.code.number }

    init(_ format: PixelFormat, details: NSDictionary) { (self.format, self.details) = (format, details) }

    @objc(formatForCode:) static func format(for code: UInt32) -> Format? { table.withLockUnchecked { $0.formats[code] } }
    @objc static func allCodes() -> [NSNumber] { table.withLockUnchecked { $0.codes }.map { NSNumber(value: $0) } }
    static var all: [PixelFormat] { table.withLockUnchecked { table in table.codes.compactMap { table.formats[$0]?.format } } }
    @objc(textForCode:) static func text(for code: UInt32) -> String { PixelFormatCode(code).text }

    @objc(registerDescription:code:) static func register(_ description: NSDictionary, code: UInt32) {
        let format = Format(PixelFormat(description: description, code: code), details: description.copy() as! NSDictionary)
        table.withLockUnchecked { $0.set(format) }
    }

    /// The description of a format, as a dictionary.
    static func details(of format: PixelFormat) -> NSDictionary {
        var details: [String: Any] = ["PixelFormat": NSNumber(value: format.code.number)]
        for (name, part) in contents { details[name] = format.contents.contains(part) }
        for (name, part) in senselContents where format.contents.contains(part) { details[name] = true }
        details["BitsPerComponent"] = format.bitsPerComponent
        details["ComponentRange"] = format.range?.rawValue
        for use in format.refusals { details[use.rawValue] = false }
        for use in format.uses { details[use.rawValue] = true }
        details["CGBitmapInfo"] = format.bitmapInfo
        if let openGL = format.openGL {
            details["OpenGLFormat"] = openGL.format
            details["OpenGLInternalFormat"] = openGL.internalFormat
            details["OpenGLType"] = openGL.type
        }
        if format.isPlanar {
            details["Planes"] = format.planes.map(Self.details)
            if format.across > 1 { details["HorizontalSubsampling"] = format.across }
        } else {
            details.merge(Self.details(of: format.planes[0])) { old, _ in old }
        }
        return details as NSDictionary
    }

    static let contents: [(String, PixelFormat.Contents)] = [
        ("ContainsAlpha", .alpha), ("ContainsGrayscale", .gray), ("ContainsRGB", .rgb), ("ContainsYCbCr", .yCbCr),
    ]
    static let senselContents: [(String, PixelFormat.Contents)] = [
        ("ContainsSenselArray", .sensels), ("ContainsVersatileSenselArray", .versatileSensels),
    ]

    private static func details(of plane: PlaneFormat) -> [String: Any] {
        var details: [String: Any] = ["BitsPerBlock": plane.bits]
        if !plane.black.isEmpty { details["BlackBlock"] = Data(plane.black) }
        if plane.blockWidth > 1 { details["BlockWidth"] = plane.blockWidth }
        if plane.blockHeight > 1 { details["BlockHeight"] = plane.blockHeight }
        if plane.blocksInStep > 1 { details["BlockHorizontalAlignment"] = plane.blocksInStep }
        if plane.across > 1 || plane.down > 1 {
            details["HorizontalSubsampling"] = plane.across
            details["VerticalSubsampling"] = plane.down
        }
        return details
    }
}

extension PixelFormat {
    /// The format that a program's dictionary describes.
    init(description: NSDictionary, code: UInt32) {
        func plane(_ values: NSDictionary) -> PlaneFormat {
            func number(_ name: String, _ standard: Int) -> Int { (values[name] as? NSNumber)?.intValue ?? standard }
            return PlaneFormat(bits: number("BitsPerBlock", 0), blockWidth: number("BlockWidth", 1), blockHeight: number("BlockHeight", 1),
                               blocksInStep: number("BlockHorizontalAlignment", 1), across: number("HorizontalSubsampling", 1),
                               down: number("VerticalSubsampling", 1), black: (values["BlackBlock"] as? Data).map(Array.init) ?? [])
        }
        func isSet(_ name: String) -> Bool { (description[name] as? NSNumber)?.boolValue ?? false }
        func number(_ name: String) -> UInt32? { (description[name] as? NSNumber)?.uint32Value }
        var contents: Contents = []
        for (name, part) in Format.contents + Format.senselContents where isSet(name) { contents.insert(part) }
        let component = number("BitsPerComponent").map(Int.init), range = (description["ComponentRange"] as? String).flatMap(Range.init)
        let uses = Set(Use.allCases.filter { isSet($0.rawValue) })
        var openGL: OpenGL?
        if let format = number("OpenGLFormat"), let internalFormat = number("OpenGLInternalFormat"), let type = number("OpenGLType") {
            openGL = OpenGL(format: format, internalFormat: internalFormat, type: type)
        }
        if let planes = description["Planes"] as? [NSDictionary], !planes.isEmpty {
            self.init(PixelFormatCode(code), contents, component: component, range: range, planes: planes.map(plane), works: uses,
                      bitmapInfo: number("CGBitmapInfo"), openGL: openGL)
        } else {
            self.init(PixelFormatCode(code), contents, component: component, range: range, pixel: plane(description), works: uses,
                      bitmapInfo: number("CGBitmapInfo"), openGL: openGL)
        }
    }
}

extension AttributeValue {
    init(_ value: Any) {
        switch value {
        case let number as NSNumber: self = .number(number.doubleValue)
        case let list as NSArray: self = .list(list.map { AttributeValue($0) })
        case let record as [String: Any]: self = .record(record.mapValues { AttributeValue($0) })
        default: self = .other(value as? AnyHashable ?? AnyHashable(ObjectIdentifier(value as AnyObject)))
        }
    }

    var object: Any {
        switch self {
        case .number(let number): Int64(exactly: number).map { NSNumber(value: $0) } ?? NSNumber(value: number)
        case .list(let list): list.map(\.object)
        case .record(let record): record.mapValues(\.object)
        case .other(let other): other.base
        }
    }
}

extension BufferAttributes {
    init(_ attributes: NSDictionary?) {
        var values: [String: AttributeValue] = [:]
        for (key, value) in attributes ?? [:] { if let key = key as? String { values[key] = AttributeValue(value) } }
        self.init(values)
    }
}

@objc(CVXLayout)
final class Layout: NSObject {
    private let layout: BufferLayout
    private let edges: Edges

    private init(_ layout: BufferLayout, _ edges: Edges) {
        self.layout = layout
        self.edges = edges
    }

    @objc(layoutForFormat:width:height:attributes:result:)
    static func layout(_ format: Format, width: Int, height: Int, attributes: NSDictionary?, result: UnsafeMutablePointer<Int32>) -> Layout? {
        let attributes = BufferAttributes(attributes), edges = attributes.edges
        do {
            result.pointee = 0
            return Layout(try BufferLayout(format.format, width: width, height: height, edges: edges,
                                           rowAlignment: attributes.integer("BytesPerRowAlignment", default: 1),
                                           planeAlignment: attributes.integer("PlaneAlignment", default: 1)), edges)
        } catch {
            // kCVReturnInvalidArgument, kCVReturnAllocationFailed
            result.pointee = error == .badSize ? -6661 : -6662
            return nil
        }
    }

    @objc var isPlanar: Bool { layout.isPlanar }
    @objc var planeCount: Int { layout.planes.count }
    @objc var bytesPerRow: Int { layout.bytesPerRow }
    @objc var dataSize: Int { layout.dataSize }
    @objc var allocationSize: Int { layout.allocationSize }
    @objc var baseOffset: Int { layout.baseOffset }
    /// Left, right, top and bottom.
    @objc var edgeNumbers: [Int] { [edges.left, edges.right, edges.top, edges.bottom] }
    @objc var header: Data { Data(layout.header) }
    @objc(widthOfPlane:) func width(_ plane: Int) -> Int { layout.planes[plane].width }
    @objc(heightOfPlane:) func height(_ plane: Int) -> Int { layout.planes[plane].height }
    @objc(bytesPerRowOfPlane:) func bytesPerRow(_ plane: Int) -> Int { layout.planes[plane].bytesPerRow }
    @objc(offsetOfPlane:) func offset(_ plane: Int) -> Int { layout.planes[plane].offset }
    @objc(bytesPerBlockOfPlane:) func bytesPerBlock(_ plane: Int) -> Int { layout.planes[plane].bytesPerBlock }
    @objc(blockWidthOfPlane:) func blockWidth(_ plane: Int) -> Int { layout.planes[plane].blockWidth }
    @objc(fillEdgesOfPlane:around:) func fill(_ plane: Int, _ first: UnsafeMutableRawPointer) { layout.planes[plane].fillEdges(around: first) }
}

@objc(CVXRules)
final class Rules: NSObject {
    @objc(resolveAttributes:result:)
    static func resolve(_ attributes: [NSDictionary], result: UnsafeMutablePointer<Int32>) -> NSDictionary? {
        do {
            result.pointee = 0
            let resolved = try BufferAttributes.resolve(attributes.map { BufferAttributes($0) }, known: Format.all)
            return resolved.values.mapValues(\.object) as NSDictionary
        } catch {
            // kCVReturnInvalidArgument, kCVReturnError
            if case .badValue? = error as? AttributeError { result.pointee = -6661 } else { result.pointee = -6660 }
            return nil
        }
    }

    @objc(attributesNeedSurface:) static func needSurface(_ attributes: NSDictionary?) -> Bool { BufferAttributes(attributes).needSurface }

    @objc(formatInAttributes:) static func format(_ attributes: NSDictionary?) -> NSNumber? {
        BufferAttributes(attributes).formats?.first.map { NSNumber(value: $0.number) }
    }

    @objc(attributes:allowWidth:height:code:rows:offsets:isPlanar:edges:surface:)
    static func allow(_ attributes: NSDictionary, width: Int, height: Int, code: UInt32, rows: [Int], offsets: [Int], isPlanar: Bool,
                      edges: [Int], surface: Bool) -> Bool {
        BufferAttributes(attributes).allow(
            width: width, height: height, code: PixelFormatCode(code), format: Format.format(for: code)?.format,
            layout: BufferShape(rows: rows, offsets: offsets, isPlanar: isPlanar, 
                                edges: Edges(left: edges[0], right: edges[1], top: edges[2], bottom: edges[3])), surface: surface)
    }

    private static func points(_ kind: Int) -> ColorCodePoints { kind == 0 ? .primaries : kind == 1 ? .transferFunction : .matrix }
    @objc(nameOfCodePoint:kind:) static func name(_ number: Int, _ kind: Int) -> String? { points(kind).name(of: number) }
    @objc(codePointOfName:kind:) static func number(_ name: String?, _ kind: Int) -> Int { points(kind).number(of: name) }

    private static func number(_ values: Any?, _ name: String) -> Double? { ((values as? NSDictionary)?[name] as? NSNumber)?.doubleValue }

    // QUIRK: an aperture counts only if all of its four numbers are there, and a display size with one of its two is an empty one.
    // Observed on macOS 27.0; testGeometry pins it.
    private static func geometry(_ size: CGSize, _ aperture: Any?) -> ImageGeometry {
        var geometry = ImageGeometry(width: size.width, height: size.height)
        if let width = number(aperture, "Width"), let height = number(aperture, "Height"),
           let right = number(aperture, "HorizontalOffset"), let down = number(aperture, "VerticalOffset") {
            geometry.aperture = CleanAperture(width: width, height: height, right: right, down: down)
        }
        return geometry
    }

    @objc(cleanRectOfSize:aperture:) static func cleanRect(_ size: CGSize, aperture: Any?) -> CGRect {
        let rect = geometry(size, aperture).cleanRect
        return CGRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
    }

    @objc(displaySizeOfSize:aperture:pixelAspect:dimensions:)
    static func displaySize(_ size: CGSize, aperture: Any?, pixelAspect: Any?, dimensions: Any?) -> CGSize {
        var geometry = geometry(size, aperture)
        if let across = number(pixelAspect, "HorizontalSpacing"), let down = number(pixelAspect, "VerticalSpacing") {
            geometry.pixelAspect = (across, down)
        }
        if dimensions is NSDictionary {
            if let width = number(dimensions, "Width"), let height = number(dimensions, "Height") {
                geometry.display = (width, height)
            } else {
                geometry.display = (0, 0)
            }
        }
        let shown = geometry.displaySize
        return CGSize(width: shown.width, height: shown.height)
    }

    @objc(profileForPrimaries:transferFunction:gamma:)
    static func profile(_ primaries: Int, _ function: Int, gamma: NSNumber?) -> Data {
        Data(ColorProfile(primaries: primaries, transferFunction: function, gamma: gamma?.doubleValue).file(named: "Video (\(primaries),\(function))"))
    }

    @objc(bytesPerPixelOfMetalFormat:) static func bytesPerPixel(_ format: UInt) -> Int { MetalFormats.bytesPerPixel(format) ?? 0 }
}


@objc(CVXShelf)
final class Shelf: NSObject {
    private var shelf: BufferShelf<AnyObject>
    private var now: Double { ProcessInfo.processInfo.systemUptime }

    @objc(initWithAttributes:) init(attributes: NSDictionary?) {
        func number(_ name: String) -> NSNumber? { attributes?[name] as? NSNumber }
        shelf = BufferShelf(minimumCount: number("MinimumBufferCount")?.intValue ?? 0,
                            maximumAge: number("MaximumBufferAge")?.doubleValue ?? BufferShelf<AnyObject>.standardAge)
    }

    @objc var inUse: Int { shelf.inUse }
    @objc var freeCount: Int { shelf.freeCount }
    @objc(takeWithThreshold:) func take(threshold: Int) -> Bool { shelf.count(threshold: threshold < 0 ? nil : threshold) }
    @objc(memoryPassing:) func memory(passing test: (AnyObject) -> Bool) -> AnyObject? { shelf.memory(where: test) }
    @objc(giveBack:) func giveBack(_ memory: AnyObject?) { shelf.giveBack(memory, now: now) }
    @objc func removeAged() { shelf.removeAged(now: now) }
    @objc func removeAll() { shelf.removeAll() }
}

@objc(CVXClock)
final class Clock: NSObject {
    private let clock: RefreshClock
    @objc(initWithRate:frequency:) init(rate: Double, frequency: Double) {
        clock = RefreshClock(rate: rate, frequency: frequency, origin: mach_absolute_time())
    }
    @objc var period: Int64 { clock.period }
    @objc(refreshAfter:) func refresh(after time: UInt64) -> UInt64 { clock.refresh(after: time) }
}
