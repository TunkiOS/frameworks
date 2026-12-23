/// Who wants to hear of changes to properties.
public struct ListenerList<Listener> {
    private struct Entry { var object: UInt32, address: PropertyAddress, key: [UInt], listener: Listener }
    private var entries: [Entry] = []
    public init() {}

    /// Adds a listener. The key tells it from others of the same property.
    ///
    /// QUIRK: adding one that is there already is an illegal operation, and one for a property that the object doesn't have is taken. Seen with
    /// the system's library on macOS 27.0; `Tests/main.m` does both.
    public mutating func add(_ listener: Listener, key: [UInt], to object: UInt32, _ address: PropertyAddress) throws {
        guard !entries.contains(where: { $0.object == object && $0.address == address && $0.key == key }) else { throw HardwareError.illegalOperation }
        entries.append(Entry(object: object, address: address, key: key, listener: listener))
    }
    /// Removes a listener. It is no error if there is none.
    public mutating func remove(key: [UInt], from object: UInt32, _ address: PropertyAddress) {
        entries.removeAll { $0.object == object && $0.address == address && $0.key == key }
    }
    /// Who hears of some changes, and of which: each listener is told once of all that happened to its object.
    public func hearing(_ changes: [PropertyChange]) -> [(listener: Listener, object: UInt32, addresses: [PropertyAddress])] {
        entries.compactMap { entry in
            let heard = changes.filter { $0.object == entry.object && entry.address.covers($0.selector) }
            return heard.isEmpty ? nil : (entry.listener, entry.object, heard.map {
                PropertyAddress($0.selector, scope: entry.address.scope == "****" ? "glob" : entry.address.scope,
                                element: entry.address.element == .max ? 0 : entry.address.element)
            })
        }
    }
}
