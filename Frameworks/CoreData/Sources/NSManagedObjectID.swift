import Foundation
import CoreDataPrivate
import CoreModel

@objc @implementation
extension NSManagedObjectID {
    /// The engine's identity of the object.
    @nonobjc final var engineID: ManagedObjectID = ManagedObjectID(entityName: "", storeIdentifier: nil, rowKey: .init(rawValue: ""))
    @nonobjc final var describedEntity: NSEntityDescription?
    @nonobjc final weak var describedStore: NSPersistentStore?

    /// The entity of the object the ID names.
    @objc(entity)
    var entity: NSEntityDescription { unsafeBitCast(describedEntity, to: NSEntityDescription.self) }

    /// The store the object is saved in; nil while the ID is temporary.
    @objc(persistentStore)
    weak var persistentStore: NSPersistentStore? { describedStore }

    /// Whether the object has not been saved yet, so the ID will change when it is.
    @objc(temporaryID)
    var isTemporaryID: Bool { @objc(isTemporaryID) get { engineID.isTemporary } }

    /// The ID as an x-coredata URI, which the coordinator can turn back into the ID.
    @objc(URIRepresentation)
    func uriRepresentation() -> URL {
        URL(string: engineID.uri) ?? URL(string: "x-coredata:///")!
    }

    /// The ID itself: IDs do not change.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    /// Whether the other object is an ID of the same object.
    @objc(isEqual:)
    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSManagedObjectID else { return false }
        return other.engineID == engineID
    }

    /// A hash of the identity, equal for equal IDs.
    @objc(hash)
    public override var hash: Int { engineID.hashValue }

    /// The address and URI, for logs.
    @objc(description)
    public override var description: String {
        "0x\(String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)) <\(engineID.uri)>"
    }
}

extension NSManagedObjectID {
    /// An ID for an engine identity, with its entity and store descriptions.
    @nonobjc static func make(_ id: ManagedObjectID, entity: NSEntityDescription?, store: NSPersistentStore?) -> NSManagedObjectID {
        let made = NSManagedObjectID()
        made.engineID = id
        made.describedEntity = entity
        made.describedStore = store
        return made
    }
}
