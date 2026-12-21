import Foundation
internal import CLibimobiledevice

/// A libplist node that this object owns and frees. Values cross between
/// Foundation and libplist as XML.
public final class PropertyListNode: @unchecked Sendable {
    let node: plist_t

    /// Takes ownership of a node.
    init(owning node: plist_t) { self.node = node }

    deinit { plist_free(node) }

    /// A node for a property list value (a dictionary, array, string, number, date, data or Boolean); nil if it is not one.
    public convenience init?(_ value: Any) {
        guard let xml = try? PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0),
              let node = Self.node(fromXML: Array(xml)) else { return nil }
        self.init(owning: node)
    }

    /// The node's value as Foundation objects; nil if libplist cannot write it or Foundation cannot read it.
    public var value: Any? { Self.value(of: node) }

    /// The node written by libplist as XML.
    public var xml: [UInt8]? { Self.xml(of: node) }

    static func xml(of node: plist_t) -> [UInt8]? {
        var text: UnsafeMutablePointer<CChar>?
        var length: UInt32 = 0
        _ = plist_to_xml(node, &text, &length)
        guard let text else { return nil }
        defer { plist_mem_free(text) }
        return Array(UnsafeRawBufferPointer(start: text, count: Int(length)))
    }

    static func node(fromXML xml: [UInt8]) -> plist_t? {
        guard !xml.isEmpty else { return nil }
        var node: plist_t?
        let status = xml.withUnsafeBufferPointer { buffer in
            buffer.baseAddress!.withMemoryRebound(to: CChar.self, capacity: buffer.count) { plist_from_xml($0, UInt32(buffer.count), &node) }
        }
        return status == PLIST_ERR_SUCCESS ? node : nil
    }

    /// The Foundation value of a node that the caller still owns.
    static func value(of node: plist_t) -> Any? {
        guard let xml = xml(of: node) else { return nil }
        return try? PropertyListSerialization.propertyList(from: Data(xml), options: [], format: nil)
    }
}
