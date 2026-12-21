import Foundation

@objc @implementation
extension NSBatchInsertRequest {
    @nonobjc final private var storedEntityName: String = ""
    @nonobjc final private var storedEntity: NSEntityDescription?
    @nonobjc final private var storedObjects: [[String : Any]]?
    @nonobjc final private var storedDictionaryHandler: ((NSMutableDictionary) -> Bool)?
    @nonobjc final private var storedManagedObjectHandler: ((NSManagedObject) -> Bool)?
    @nonobjc final private var storedResultType: NSBatchInsertRequestResultType = NSBatchInsertRequestResultType(rawValue: 0)!

    /// The name of the entity of the new objects.
    @objc(entityName)
    var entityName: String { storedEntityName }

    /// The entity of the new objects, when the request was made with one.
    @objc(entity)
    var entity: NSEntityDescription? { storedEntity }

    /// The values of the new objects, one dictionary each.
    @objc(objectsToInsert)
    var objectsToInsert: [[String : Any]]? {
        get { storedObjects }
        set { storedObjects = newValue }
    }

    /// The block filling in one new object's values per call.
    @objc(dictionaryHandler)
    var dictionaryHandler: ((NSMutableDictionary) -> Bool)? {
        get { storedDictionaryHandler }
        set { storedDictionaryHandler = newValue }
    }

    /// The block setting up one new managed object per call.
    @objc(managedObjectHandler)
    var managedObjectHandler: ((NSManagedObject) -> Bool)? {
        get { storedManagedObjectHandler }
        set { storedManagedObjectHandler = newValue }
    }

    /// What the request reports back; only a status by default.
    @objc(resultType)
    var resultType: NSBatchInsertRequestResultType {
        get { storedResultType }
        set { storedResultType = newValue }
    }

    /// Makes a request inserting the dictionaries as objects of the named entity.
    @objc(initWithEntityName:objects:)
    init(entityName: String, objects dictionaries: [[String : Any]]) {
        storedEntityName = entityName
        storedObjects = dictionaries
        super.init()
    }

    /// Makes a request inserting the dictionaries as objects of the entity.
    @objc(initWithEntity:objects:)
    init(entity: NSEntityDescription, objects dictionaries: [[String : Any]]) {
        storedEntity = entity
        storedEntityName = entity.name ?? ""
        storedObjects = dictionaries
        super.init()
    }

    /// Makes a request for the entity whose objects a dictionary handler supplies.
    @objc(initWithEntity:dictionaryHandler:)
    convenience init(entity: NSEntityDescription, dictionaryHandler handler: @escaping (NSMutableDictionary) -> Bool) {
        self.init(entity: entity, objects: [])
        storedObjects = nil
        storedDictionaryHandler = handler
    }

    /// Makes a request for the entity whose objects a managed object handler supplies.
    @objc(initWithEntity:managedObjectHandler:)
    convenience init(entity: NSEntityDescription, managedObjectHandler handler: @escaping (NSManagedObject) -> Bool) {
        self.init(entity: entity, objects: [])
        storedObjects = nil
        storedManagedObjectHandler = handler
    }

    /// Makes a request for the named entity whose objects a dictionary handler supplies.
    @objc(initWithEntityName:dictionaryHandler:)
    convenience init(entityName: String, dictionaryHandler handler: @escaping (NSMutableDictionary) -> Bool) {
        self.init(entityName: entityName, objects: [])
        storedObjects = nil
        storedDictionaryHandler = handler
    }

    /// Makes a request for the named entity whose objects a managed object handler supplies.
    @objc(initWithEntityName:managedObjectHandler:)
    convenience init(entityName: String, managedObjectHandler handler: @escaping (NSManagedObject) -> Bool) {
        self.init(entityName: entityName, objects: [])
        storedObjects = nil
        storedManagedObjectHandler = handler
    }

    /// A request with the same entity, objects, handlers and result type.
    public override func copy(with zone: NSZone? = nil) -> Any {
        let copy = storedEntity.map { NSBatchInsertRequest(entity: $0, objects: []) }
            ?? NSBatchInsertRequest(entityName: storedEntityName, objects: [])
        copy.storedObjects = storedObjects
        copy.storedDictionaryHandler = storedDictionaryHandler
        copy.storedManagedObjectHandler = storedManagedObjectHandler
        copy.storedResultType = storedResultType
        return copy
    }
}
