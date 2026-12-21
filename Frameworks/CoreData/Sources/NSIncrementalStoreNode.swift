import Foundation

@objc @implementation
extension NSIncrementalStoreNode {
    @nonobjc final private let storedObjectID: NSManagedObjectID
    @nonobjc final private var storedValues: [String: Any]
    @nonobjc final private var storedVersion: UInt64

    /// Makes a node holding an object's values, by property name, at a version.
    @objc(initWithObjectID:withValues:version:)
    init(objectID: NSManagedObjectID, withValues values: [String : Any], version: UInt64) {
        storedObjectID = objectID
        storedValues = values
        storedVersion = version
        super.init()
    }

    /// Replaces the node's values and version.
    @objc(updateWithValues:version:)
    func update(withValues values: [String : Any], version: UInt64) {
        storedValues = values
        storedVersion = version
    }

    /// The object the node holds values of.
    @objc(objectID)
    var objectID: NSManagedObjectID { storedObjectID }

    /// The version of the values.
    @objc(version)
    var version: UInt64 { storedVersion }

    /// The value the node holds for a property, if any.
    @objc(valueForPropertyDescription:)
    func value(for prop: NSPropertyDescription) -> Any? {
        storedValues[prop.name]
    }
}
