import Foundation

@objc @implementation
extension NSBatchUpdateRequest {
    @nonobjc final private var storedEntityName: String = ""
    @nonobjc final private var storedEntity: NSEntityDescription?
    @nonobjc final private var storedPredicate: NSPredicate?
    @nonobjc final private var storedIncludesSubentities: Bool = true
    @nonobjc final private var storedResultType: NSBatchUpdateRequestResultType = NSBatchUpdateRequestResultType(rawValue: 0)!
    @nonobjc final private var storedPropertiesToUpdate: [AnyHashable : Any]?

    /// Makes a request updating objects of the named entity.
    @objc(initWithEntityName:)
    init(entityName: String) {
        storedEntityName = entityName
        super.init()
    }

    /// Makes a request updating objects of the entity.
    @objc(initWithEntity:)
    init(entity: NSEntityDescription) {
        storedEntity = entity
        storedEntityName = entity.name ?? ""
        super.init()
    }

    /// The name of the entity whose objects are updated.
    @objc(entityName)
    var entityName: String { storedEntityName }

    @objc(entity)
    var entity: NSEntityDescription {
        guard let entity = storedEntity else { fatalError("not implemented") }
        return entity
    }

    /// Which objects are updated; nil means all of them.
    @objc(predicate)
    var predicate: NSPredicate? {
        get { storedPredicate }
        set { storedPredicate = newValue }
    }

    /// Whether objects of subentities are updated too; true by default.
    @objc(includesSubentities)
    var includesSubentities: Bool {
        get { storedIncludesSubentities }
        set { storedIncludesSubentities = newValue }
    }

    /// What the request reports back; only a status by default.
    @objc(resultType)
    var resultType: NSBatchUpdateRequestResultType {
        get { storedResultType }
        set { storedResultType = newValue }
    }

    /// The new values, by property name or description.
    @objc(propertiesToUpdate)
    var propertiesToUpdate: [AnyHashable : Any]? {
        get { storedPropertiesToUpdate }
        set { storedPropertiesToUpdate = newValue }
    }
}
