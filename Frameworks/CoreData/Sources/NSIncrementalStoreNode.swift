import Foundation

@objc @implementation
extension NSIncrementalStoreNode {
    @objc(initWithObjectID:withValues:version:)
    init(objectID: NSManagedObjectID, withValues values: [String : Any], version: UInt64) {
        fatalError("not implemented")
    }

    @objc(updateWithValues:version:)
    func update(withValues values: [String : Any], version: UInt64) {
        fatalError("not implemented")
    }

    @objc(objectID)
    var objectID: NSManagedObjectID { fatalError("not implemented") }

    @objc(version)
    var version: UInt64 { fatalError("not implemented") }

    @objc(valueForPropertyDescription:)
    func value(for prop: NSPropertyDescription) -> Any? {
        fatalError("not implemented")
    }
}
