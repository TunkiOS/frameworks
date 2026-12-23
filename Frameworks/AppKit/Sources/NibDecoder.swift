#if os(macOS)
import AppKitPrivate
import Foundation

/// The coder a nib's objects are initialized with: NSCoder's keyed
/// messages, answered from the values of the object being made. Numbers
/// convert between kinds; geometry is read from the strings or packed
/// doubles nibs keep it in; unkeyed values are read in order under "$0",
/// "$1" and on, as an object's unkeyed fields are numbered in a keyed archive.
final class NibDecoder: NSCoder {
    unowned let instantiation: NibInstantiation

    init(_ instantiation: NibInstantiation) {
        self.instantiation = instantiation
        super.init()
    }

    /// The directory the nib came from, for objects that load more nibs from it.
    var directory: String? { instantiation.directory }
    /// The bundle the nib came from.
    var bundle: Bundle? { instantiation.bundle }

    override var allowsKeyedCoding: Bool { true }
    override var requiresSecureCoding: Bool { false }
    override var systemVersion: UInt32 { 2000 }
    override var decodingFailurePolicy: NSCoder.DecodingFailurePolicy { .raiseException }

    /// A nib keeps no class versions; a class is at the version it sets.
    override func version(forClassName className: String) -> Int {
        (NibClasses.named(className) as? NSObject.Type)?.version() ?? Int.max
    }

    override func containsValue(forKey key: String) -> Bool {
        guard let value = instantiation.value(key) else { return false }
        if case .null = value { return false }
        return true
    }

    override func decodeObject(forKey key: String) -> Any? {
        instantiation.object(instantiation.value(key))
    }

    override func __decodeObject(ofClasses classes: Set<AnyHashable>?, forKey key: String) -> Any? {
        decodeObject(forKey: key)
    }

    private func number(_ key: String) -> (integer: Int64, real: Double)? {
        instantiation.archive.number(instantiation.value(key))
    }

    override func decodeBool(forKey key: String) -> Bool { (number(key)?.integer ?? 0) != 0 }
    override func decodeInteger(forKey key: String) -> Int { Int(truncatingIfNeeded: number(key)?.integer ?? 0) }
    /// An int, stored as the other integers are.
    override func decodeCInt(forKey key: String) -> Int32 { decodeInt32(forKey: key) }
    override func decodeInt32(forKey key: String) -> Int32 { Int32(truncatingIfNeeded: number(key)?.integer ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { number(key)?.integer ?? 0 }
    override func decodeFloat(forKey key: String) -> Float { Float(number(key)?.real ?? 0) }
    override func decodeDouble(forKey key: String) -> Double { number(key)?.real ?? 0 }

    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        var found: [UInt8]?
        switch instantiation.value(key) {
        case .data(let raw)?: found = raw
        case .string(let text)?: found = Array(text.utf8)
        case .object(let index)?:
            let entry = instantiation.archive.objects[index]
            if case .data(let raw)? = entry.value("NS.bytes") ?? entry.value("NS.data") { found = raw }
        default: break
        }
        guard let bytes = found else {
            lengthp?.pointee = 0
            return nil
        }
        lengthp?.pointee = bytes.count
        // Valid for the instantiation's life.
        let data = Data(bytes)
        instantiation.keptBytes.append(data)
        return (instantiation.keptBytes.last! as NSData).bytes.assumingMemoryBound(to: UInt8.self)
    }

    private func doubles(_ key: String) -> [Double] { instantiation.archive.doubles(instantiation.value(key)) }

    override func decodePoint(forKey key: String) -> NSPoint {
        let v = doubles(key)
        return v.count >= 2 ? NSPoint(x: v[0], y: v[1]) : .zero
    }

    override func decodeSize(forKey key: String) -> NSSize {
        let v = doubles(key)
        return v.count >= 2 ? NSSize(width: v[0], height: v[1]) : .zero
    }

    override func decodeRect(forKey key: String) -> NSRect {
        let v = doubles(key)
        return v.count >= 4 ? NSRect(x: v[0], y: v[1], width: v[2], height: v[3]) : .zero
    }

    /// An unkeyed value, the next of the current object's, stored as the
    /// type encoding says.
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer, size: Int) {
        guard let key = instantiation.nextUnkeyedKey() else { return }
        let encoding = String(cString: type).drop { "rnNoORV".contains($0) }
        let (integer, real) = number(key) ?? (0, 0)
        switch encoding {
        case "c", "C", "B": data.storeBytes(of: UInt8(truncatingIfNeeded: encoding == "B" ? (integer == 0 ? 0 : 1) : integer), as: UInt8.self)
        case "s", "S": data.storeBytes(of: UInt16(truncatingIfNeeded: integer), as: UInt16.self)
        case "i", "I": data.storeBytes(of: UInt32(truncatingIfNeeded: integer), as: UInt32.self)
        case "l", "L", "q", "Q": data.storeBytes(of: integer, as: Int64.self)
        case "f": data.storeBytes(of: Float(real), as: Float.self)
        case "d": data.storeBytes(of: real, as: Double.self)
        case "@":
            let object = instantiation.object(instantiation.value(key))
            data.storeBytes(of: object.map { Unmanaged.passRetained($0).toOpaque() }, as: UnsafeMutableRawPointer?.self)
        default: break
        }
    }

    override func decodeObject() -> Any? {
        guard let key = instantiation.nextUnkeyedKey() else { return nil }
        return instantiation.object(instantiation.value(key))
    }
}
#endif
