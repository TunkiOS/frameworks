/// How the value of an element becomes another number. Each pair of limits counts only when its members differ.
public struct HIDCalibration: Equatable, Sendable {
    public var minimum = 0, maximum = 0
    public var saturationMinimum = 0, saturationMaximum = 0
    public var deadZoneMinimum = 0, deadZoneMaximum = 0
    public var granularity = 0.0
    public init() {}
}

/// A control of an input device, or a collection of them.
public final class HIDElement {
    public enum Kind: UInt32, Sendable { case miscellaneous = 1, button = 2, axis = 3, scanCodes = 4, output = 129, feature = 257, collection = 513 }

    public let cookie: UInt32
    /// Nil for an element that no device has, whose attributes are all zero.
    public let kind: Kind?
    public let usagePage: UInt32, usage: UInt32
    public let minimum: Int, maximum: Int
    /// The bits of the value in a report.
    public let size: UInt32
    public private(set) weak var parent: HIDElement?
    public private(set) var children: [HIDElement] = []
    public var calibration = HIDCalibration()

    public init(cookie: UInt32, kind: Kind?, usagePage: UInt32, usage: UInt32, minimum: Int = 0, maximum: Int = 0, size: UInt32 = 0) {
        (self.cookie, self.kind, self.usagePage, self.usage) = (cookie, kind, usagePage, usage)
        (self.minimum, self.maximum, self.size) = (minimum, maximum, size)
    }

    public static var empty: HIDElement { HIDElement(cookie: 0, kind: nil, usagePage: 0, usage: 0) }

    func add(_ child: HIDElement) {
        child.parent = self
        children.append(child)
    }

    /// The element and all those below it, by their cookies.
    public var family: [HIDElement] { [self] + children.flatMap(\.family) }

    /// The bytes a value of this element has.
    public var byteCount: Int { Int(size + 7) / 8 }

    /// The element as the registry and the older device interface describe it. A collection has those below it with it.
    public var description: [String: RegistryValue] {
        var description: [String: RegistryValue] = [
            "ElementCookie": .integer(Int64(cookie)), "Type": .integer(Int64(kind?.rawValue ?? 0)),
            "UsagePage": .integer(Int64(usagePage)), "Usage": .integer(Int64(usage)), "ReportID": .integer(0),
        ]
        if kind == .collection {
            description["CollectionType"] = .integer(1)
            description["Elements"] = .array(children.map { .dictionary($0.description) })
        } else {
            for key in ["Min", "ScaledMin"] { description[key] = .integer(Int64(minimum)) }
            for key in ["Max", "ScaledMax"] { description[key] = .integer(Int64(maximum)) }
            for key in ["Size", "ReportSize"] { description[key] = .integer(Int64(size)) }
            for key in ["IsArray", "IsRelative", "IsWrapping", "IsNonLinear", "HasNullState"] { description[key] = .boolean(false) }
            description["ReportCount"] = .integer(1)
            description["HasPreferredState"] = .boolean(true)
        }
        return description
    }

    /// Whether a matching dictionary describes the element. Keys it doesn't know don't count.
    public func matches(_ query: [String: RegistryValue]) -> Bool {
        query.allSatisfy { key, wanted in
            func holds(_ test: (Int64) -> Bool) -> Bool { wanted.integer.map(test) ?? false }
            return switch key {
            case "ElementCookie": holds { $0 == Int64(cookie) }
            case "Type": holds { $0 == Int64(kind?.rawValue ?? 0) }
            case "UsagePage": holds { $0 == Int64(usagePage) }
            case "Usage": holds { $0 == Int64(usage) }
            case "UsageMin": holds { $0 <= Int64(usage) }
            case "UsageMax": holds { $0 >= Int64(usage) }
            case "ReportID": holds { $0 == 0 }
            default: true
            }
        }
    }
}

/// What an element was at some moment, as the bytes of a report.
public struct HIDReading: Equatable, Sendable {
    /// The lowest byte first.
    public let bytes: [UInt8]
    public let timeStamp: UInt64
    public let integer: Int

    /// A number, of which the element keeps as many bytes as it has.
    public init(_ value: Int, of element: HIDElement, at timeStamp: UInt64) {
        let source = withUnsafeBytes(of: value.littleEndian) { Array($0) }
        self.init(filling: source, of: element, at: timeStamp)
    }

    /// Bytes, cut or filled with zeros to the size of the element. There has to be one at least.
    public init?(_ bytes: [UInt8], of element: HIDElement, at timeStamp: UInt64) {
        guard !bytes.isEmpty else { return nil }
        self.init(filling: bytes, of: element, at: timeStamp)
    }

    private init(filling source: [UInt8], of element: HIDElement, at timeStamp: UInt64) {
        let count = element.byteCount
        bytes = Array(source.prefix(count)) + Array(repeating: 0, count: max(0, count - source.count))
        self.timeStamp = timeStamp
        let used = bytes.prefix(8)
        var number: UInt64 = 0
        for byte in used.reversed() { number = number << 8 | UInt64(byte) }
        let unused = 64 - used.count * 8
        // Only an element that goes below zero has a sign.
        integer = used.isEmpty ? 0 : element.minimum < 0 ? Int(Int64(bitPattern: number << UInt64(unused)) >> Int64(unused)) : Int(truncatingIfNeeded: number)
    }

    /// The value in the units of the element. An element without a range has none.
    public func physical(of element: HIDElement) -> Double {
        let range = Double(element.maximum - element.minimum)
        // Both of an element's ranges are the same here.
        return range == 0 ? .nan : Double(integer - element.minimum) / range * range + Double(element.minimum)
    }

    /// The value after the calibration that a program has set.
    ///
    /// Outside the saturation it is one of the limits, inside the dead zone the middle, and in between it goes in a straight line.
    public func calibrated(of element: HIDElement) -> Double {
        let calibration = element.calibration
        let isSet = calibration.minimum != calibration.maximum
        let low = Double(isSet ? calibration.minimum : element.minimum), high = Double(isSet ? calibration.maximum : element.maximum)
        let isSaturated = calibration.saturationMinimum != calibration.saturationMaximum
        let first = Double(isSaturated ? calibration.saturationMinimum : element.minimum)
        let last = Double(isSaturated ? calibration.saturationMaximum : element.maximum)
        guard last != first else { return .nan }
        let value = Double(integer)
        var result: Double
        if isSaturated, value <= first { result = low }
        else if isSaturated, value >= last { result = high }
        else if calibration.deadZoneMinimum != calibration.deadZoneMaximum {
            let (start, end, middle) = (Double(calibration.deadZoneMinimum), Double(calibration.deadZoneMaximum), (low + high) / 2)
            if value < start { result = low + (value - first) / (start - first) * (middle - low) }
            else if value > end { result = middle + (value - end) / (last - end) * (high - middle) }
            else { result = middle }
        } else { result = low + (value - first) / (last - first) * (high - low) }
        if calibration.granularity != 0 { result = (result / calibration.granularity).rounded() * calibration.granularity }
        return result
    }
}
