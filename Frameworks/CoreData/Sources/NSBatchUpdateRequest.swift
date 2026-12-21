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

    // QUIRK: a request made with an entity name has no entity until a context runs it, and asking
    // for it raises NSObjectInaccessibleException. Observed on macOS 27 by reading entity of a request
    // made with initWithEntityName:; pinned by Tests/Remaining.swift.
    /// The entity whose objects are updated, once known.
    @objc(entity)
    var entity: NSEntityDescription {
        guard let entity = storedEntity else {
            raiseException(.objectInaccessibleException,
                           "The batch update request was made with the entity name \(storedEntityName); its entity is known once a context runs it.")
        }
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

    /// A request with the same entity, predicate, values and settings.
    public override func copy(with zone: NSZone? = nil) -> Any {
        let copy = storedEntity.map { NSBatchUpdateRequest(entity: $0) } ?? NSBatchUpdateRequest(entityName: storedEntityName)
        copy.storedPredicate = storedPredicate
        copy.storedIncludesSubentities = storedIncludesSubentities
        copy.storedResultType = storedResultType
        copy.storedPropertiesToUpdate = storedPropertiesToUpdate
        return copy
    }
}
