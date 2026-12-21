import Foundation

@objc @implementation
extension NSManagedObjectID {
    @objc(entity)
    var entity: NSEntityDescription { fatalError("not implemented") }

    @objc(persistentStore)
    weak var persistentStore: NSPersistentStore? { fatalError("not implemented") }

    @objc(temporaryID)
    var isTemporaryID: Bool { @objc(isTemporaryID) get { fatalError("not implemented") } }

    @objc(URIRepresentation)
    func uriRepresentation() -> URL {
        fatalError("not implemented")
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        fatalError("not implemented")
    }
}
