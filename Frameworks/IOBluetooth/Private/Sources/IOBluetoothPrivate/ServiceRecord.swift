/// What a device says about one of its services: elements by the number of their attribute.
public struct ServiceRecord: Sendable {
    /// The attributes used here, by their numbers in the Bluetooth specification.
    private enum Attribute {
        static let handle: UInt16 = 0, protocols: UInt16 = 4, name: UInt16 = 0x100, handsFreeFeatures: UInt16 = 0x311
    }

    public var attributes: [UInt16: DataElement]
    public init(attributes: [UInt16: DataElement]) { self.attributes = attributes }

    public var name: String? {
        guard case .text(let name)? = attributes[Attribute.name]?.value else { return nil }
        return name
    }

    public var handle: UInt64? { number(attributes[Attribute.handle]) }
    public var handsFreeFeatures: UInt64 { number(attributes[Attribute.handsFreeFeatures]) ?? 0 }

    private func number(_ element: DataElement?) -> UInt64? {
        guard case .unsigned(let number)? = element?.value else { return nil }
        return number
    }

    /// The channel of the RFCOMM protocol the service is on, or the port of L2CAP: what follows the protocol's
    /// identifier in the list of protocols. A service with lists of other ways to reach it has none.
    public func parameter(ofProtocol uuid: UInt16) -> UInt64? {
        guard case .list(let protocols)? = attributes[Attribute.protocols]?.value else { return nil }
        for case .list(let parts) in protocols.map(\.value) where parts.count > 1 {
            if case .uuid(ServiceUUID(uuid)) = parts[0].value { return number(parts[1]) }
        }
        return nil
    }

    /// Whether the identifier is anywhere in the record.
    public func contains(_ uuid: ServiceUUID) -> Bool { attributes.values.contains { $0.contains(uuid) } }

    /// Whether the record has all of the identifiers. None at all are not a match.
    public func containsAll(_ uuids: [ServiceUUID]) -> Bool { !uuids.isEmpty && uuids.allSatisfy(contains) }
}
