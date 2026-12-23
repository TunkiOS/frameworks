import Foundation

/// The bytes in which the elements of a gamepad were archived: a version and a size of two bytes each, then a float for
/// each value, all in the machine's order, and for some a byte for each switch.
public struct SnapshotFormat: Sendable {
    public var version: UInt16
    /// The elements whose values follow. A pad has two, x and y.
    public var elements: [String]
    /// The buttons that have a byte each, after one that says that there are such.
    public var switches: [String] = []

    public static let standard = SnapshotFormat(version: 0x100, elements: letters + shoulders)
    public static let micro = SnapshotFormat(version: 0x100, elements: ["Direction Pad", "Button A", "Button X"])
    public static let extended = SnapshotFormat(
        version: 0x101, elements: letters + shoulders + ["Left Thumbstick", "Right Thumbstick", "Left Trigger", "Right Trigger"],
        switches: ["Left Thumbstick Button", "Right Thumbstick Button"])
    private static let letters = ["Direction Pad", "Button A", "Button B", "Button X", "Button Y"]
    private static let shoulders = ["Left Shoulder", "Right Shoulder"]

    private func count(_ element: String) -> Int { ["Direction Pad", "Left Thumbstick", "Right Thumbstick"].contains(element) ? 2 : 1 }
    /// How many bytes there are.
    public var size: Int { 4 + 4 * elements.map(count).reduce(0, +) + (switches.isEmpty ? 0 : 1 + switches.count) }

    /// Archives the values of a controller. Elements it doesn't have are at rest.
    public func data(of model: InputModel) -> Data {
        var data = Data()
        func append<Value>(_ value: Value) { withUnsafeBytes(of: value) { data.append(contentsOf: $0) } }
        append(version)
        append(UInt16(size))
        for element in elements {
            let index = model.layout.index(of: element)
            if count(element) == 2 {
                append(index.map { model.values[$0 + 1] } ?? 0)
                append(index.map { model.values[$0 + 2] } ?? 0)
            } else {
                append(index.map { model.values[$0] } ?? 0)
            }
        }
        guard !switches.isEmpty else { return data }
        data.append(1)
        for name in switches { data.append(model.layout.index(of: name).map { model.isPressed($0) } == true ? 1 : 0) }
        return data
    }

    /// Gives a controller the archived values. What the data doesn't reach stays at rest.
    public func apply(_ data: Data, to model: inout InputModel) {
        let bytes = [UInt8](data)
        var offset = 4
        func float() -> Float {
            defer { offset += 4 }
            guard offset + 4 <= bytes.count else { return 0 }
            return bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: Float.self) }
        }
        for element in elements {
            let isPad = count(element) == 2, x = float(), y = isPad ? float() : 0
            guard let index = model.layout.index(of: element) else { continue }
            _ = isPad ? model.setPad(index, x: x, y: y) : model.set(index, to: x)
        }
        for (place, name) in switches.enumerated() {
            guard offset + 1 + place < bytes.count, bytes[offset] != 0, let index = model.layout.index(of: name) else { continue }
            _ = model.set(index, to: bytes[offset + 1 + place] != 0 ? 1 : 0)
        }
    }

    /// Reads data into a structure of `size` bytes: what the structure holds afterwards, or nil if the data isn't of the
    /// version that is asked for. Empty data gives zeros, and shorter data leaves the end of the structure as it was.
    public static func read(_ data: Data, into structure: Data, requiring version: UInt16?) -> Data? {
        guard !data.isEmpty else { return Data(count: structure.count) }
        if let version {
            let bytes = [UInt8](data.prefix(2))
            guard bytes.count == 2, bytes.withUnsafeBytes({ $0.loadUnaligned(as: UInt16.self) }) == version else { return nil }
        }
        let known = data.prefix(structure.count)
        return Data(known) + Data(structure.dropFirst(known.count))
    }
}
