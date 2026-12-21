import Foundation

@objc @implementation
extension NSAtomicStoreCacheNode {
    @nonobjc final private var storedObjectID: NSManagedObjectID?
    @nonobjc final private var storedCache: NSMutableDictionary?

    /// Makes a node for the object with the identifier.
    @objc(initWithObjectID:)
    init(objectID moid: NSManagedObjectID) {
        storedObjectID = moid
        super.init()
    }

    /// The identifier of the object the node holds.
    @objc(objectID)
    var objectID: NSManagedObjectID { storedObjectID! }

    /// The node's property values by name; made empty on first write if unset.
    @objc(propertyCache)
    var propertyCache: NSMutableDictionary? {
        get { storedCache }
        set { storedCache = newValue }
    }

    /// The value cached for the property name.
    @objc(valueForKey:)
    public override func value(forKey key: String) -> Any? {
        storedCache?[key]
    }

    /// Caches the value for the property name, or removes it when the value is nil.
    @objc(setValue:forKey:)
    public override func setValue(_ value: Any?, forKey key: String) {
        if storedCache == nil { storedCache = NSMutableDictionary() }
        if let value { storedCache?[key] = value } else { storedCache?.removeObject(forKey: key) }
    }
}
