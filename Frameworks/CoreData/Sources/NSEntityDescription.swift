import Foundation
import CoreDataPrivate

@objc @implementation
extension NSEntityDescription {
    @nonobjc final fileprivate unowned(unsafe) var owningModel: NSManagedObjectModel?
    @nonobjc final fileprivate unowned(unsafe) var parentEntity: NSEntityDescription?
    @nonobjc final private var storedClassName: String?
    @nonobjc final private var storedName: String?
    @nonobjc final private var storedAbstract = false
    @nonobjc final private var storedSubentities: [NSEntityDescription] = []
    @nonobjc final private var storedProperties: [NSPropertyDescription] = []
    @nonobjc final private var storedUserInfo: [AnyHashable: Any]?
    @nonobjc final private var storedVersionHashModifier: String?
    @nonobjc final private var storedRenamingIdentifier: String?
    @nonobjc final private var storedIndexes: [NSFetchIndexDescription] = []
    @nonobjc final private var storedUniquenessConstraints: [[Any]] = []
    @nonobjc final private var storedCompoundIndexes: [[Any]] = []
    @nonobjc final private var storedSpotlightExpression = NSExpression(forConstantValue: nil)
    /// The properties as handed out to fast enumeration, kept alive while it runs.
    @nonobjc final private var enumeratedProperties: NSArray = []

    /// The entity of a name in the model of the context's coordinator.
    @objc(entityForName:inManagedObjectContext:)
    class func entity(forEntityName entityName: String, in context: NSManagedObjectContext) -> NSEntityDescription? {
        guard let coordinator = context.persistentStoreCoordinator else {
            raiseException(.internalInconsistencyException, "Looking up the entity '\(entityName)' needs a context with a coordinator.")
        }
        return coordinator.entityDescription(named: entityName)
    }

    /// Makes an object of the named entity, of the entity's class, and inserts it into the context.
    @objc(insertNewObjectForEntityForName:inManagedObjectContext:)
    class func insertNewObject(forEntityName entityName: String, into context: NSManagedObjectContext) -> NSManagedObject {
        guard let entity = entity(forEntityName: entityName, in: context) else {
            raiseException(.internalInconsistencyException, "The context's model has no entity named '\(entityName)'.")
        }
        let object = makeManagedObject(of: entity)
        context.insert(object)
        return object
    }

    /// The model the entity belongs to. It is not retained; an entity in no model reports nil to
    /// Objective-C callers.
    @objc(managedObjectModel)
    unowned(unsafe) var managedObjectModel: NSManagedObjectModel { unsafeBitCast(owningModel, to: NSManagedObjectModel.self) }

    // QUIRK: the class name of a new entity is NSManagedObject, and setting nil restores it.
    // Observed on macOS 27 by reading managedObjectClassName of a new NSEntityDescription, before
    // and after naming it; pinned by the "descriptions" block of Tests/main.swift.
    /// The name of the class of the entity's objects.
    @objc(managedObjectClassName)
    var managedObjectClassName: String! {
        get { storedClassName ?? "NSManagedObject" }
        set { storedClassName = newValue }
    }

    /// The entity's name, unique within its model.
    @objc(name)
    var name: String? {
        get { storedName }
        set { storedName = newValue }
    }

    /// Whether the entity has no objects of its own, only those of its subentities.
    @objc(abstract)
    var isAbstract: Bool {
        @objc(isAbstract) get { storedAbstract }
        set { storedAbstract = newValue }
    }

    /// The subentities keyed by name.
    @objc(subentitiesByName)
    var subentitiesByName: [String : NSEntityDescription] {
        NSEntityDescription.keyedByName(storedSubentities) { $0.storedName }
    }

    /// The entities that inherit from this one. Setting them makes this entity their superentity.
    @objc(subentities)
    var subentities: [NSEntityDescription] {
        get { storedSubentities }
        set {
            for entity in storedSubentities where entity.parentEntity === self { entity.parentEntity = nil }
            storedSubentities = newValue
            for entity in newValue { entity.parentEntity = self }
        }
    }

    // QUIRK: no header declares this. An entity that is there already isn't added twice. Observed on
    // macOS 27.0; pinned by the "descriptions" block of Tests/main.swift.
    /// Adds an entity that inherits from this one.
    @objc(_addSubentity:)
    private func addSubentity(_ entity: NSEntityDescription) {
        guard entity.parentEntity !== self else { return }
        subentities = storedSubentities + [entity]
    }

    /// The entity this one inherits from; not retained.
    @objc(superentity)
    unowned(unsafe) var superentity: NSEntityDescription? { parentEntity }

    /// The properties keyed by name.
    @objc(propertiesByName)
    var propertiesByName: [String : NSPropertyDescription] {
        NSEntityDescription.keyedByName(storedProperties) { $0.name }
    }

    /// The entity's properties. Setting them makes this entity their owner.
    @objc(properties)
    var properties: [NSPropertyDescription] {
        get { storedProperties }
        set {
            for property in storedProperties where property.ownerEntity === self { property.ownerEntity = nil }
            storedProperties = newValue
            for property in newValue { property.ownerEntity = self }
        }
    }

    /// Application-defined information kept with the entity.
    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { storedUserInfo }
        set { storedUserInfo = newValue }
    }

    /// The attributes keyed by name.
    @objc(attributesByName)
    var attributesByName: [String : NSAttributeDescription] {
        NSEntityDescription.keyedByName(storedProperties.compactMap { $0 as? NSAttributeDescription }) { $0.name }
    }

    /// The relationships keyed by name.
    @objc(relationshipsByName)
    var relationshipsByName: [String : NSRelationshipDescription] {
        NSEntityDescription.keyedByName(storedProperties.compactMap { $0 as? NSRelationshipDescription }) { $0.name }
    }

    /// The relationships whose destination is the given entity.
    @objc(relationshipsWithDestinationEntity:)
    func relationships(forDestination entity: NSEntityDescription) -> [NSRelationshipDescription] {
        storedProperties.compactMap { $0 as? NSRelationshipDescription }.filter { $0.destinationEntity === entity }
    }

    /// Whether this entity is the given one or inherits from it.
    @objc(isKindOfEntity:)
    func isKindOf(entity: NSEntityDescription) -> Bool {
        var current: NSEntityDescription? = self
        while let candidate = current {
            if candidate === entity { return true }
            current = candidate.parentEntity
        }
        return false
    }

    /// A digest of what decides how the entity is stored; equal for versions that store alike.
    @objc(versionHash)
    var versionHash: Data { VersionHashes.entity(self) }

    /// A string mixed into the version hash, to tell apart versions with the same structure.
    @objc(versionHashModifier)
    var versionHashModifier: String? {
        get { storedVersionHashModifier }
        set { storedVersionHashModifier = newValue }
    }

    /// The entity's name in the previous model version, for migration.
    @objc(renamingIdentifier)
    var renamingIdentifier: String? {
        get { storedRenamingIdentifier }
        set { storedRenamingIdentifier = newValue }
    }

    /// The fetch indexes of the entity. Setting them makes this entity their owner.
    @objc(indexes)
    var indexes: [NSFetchIndexDescription] {
        get { storedIndexes }
        set {
            for index in storedIndexes where index.ownerEntity === self { index.ownerEntity = nil }
            storedIndexes = newValue
            for index in newValue { index.ownerEntity = self }
        }
    }

    /// Sets of property names whose values together must be unique among the entity's objects.
    @objc(uniquenessConstraints)
    var uniquenessConstraints: [[Any]] {
        get { storedUniquenessConstraints }
        set { storedUniquenessConstraints = newValue }
    }

    /// Sets of properties indexed together, the older form of indexes.
    @objc(compoundIndexes)
    var compoundIndexes: [[Any]] {
        get { storedCompoundIndexes }
        set { storedCompoundIndexes = newValue }
    }

    /// The expression that gives an object's display name in Spotlight.
    @objc(coreSpotlightDisplayNameExpression)
    var coreSpotlightDisplayNameExpression: NSExpression {
        get { storedSpotlightExpression }
        set { storedSpotlightExpression = newValue }
    }

    /// Archives the entity under the keys and in the shapes the model compiler writes: its
    /// properties and subentities keyed by name, plus the order of its properties.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedName, forKey: .entityName)
        coder.encodeObject(managedObjectClassName, forKey: .className)
        coder.encodeFlag(storedAbstract, forKey: .isAbstract)
        coder.encodeObject(owningModel, forKey: .managedObjectModel)
        coder.encodeObject(NSDictionary(dictionary: propertiesByName), forKey: .properties)
        coder.encodeObject(storedProperties.map(\.name) as NSArray, forKey: .propertyOrder)
        coder.encodeObject(NSDictionary(dictionary: subentitiesByName), forKey: .subentities)
        coder.encodeObject(parentEntity, forKey: .superentity)
        coder.encodeObject(storedUserInfo.map { $0 as NSDictionary } ?? NSDictionary(), forKey: .userInfo)
        coder.encodeObject(storedVersionHashModifier, forKey: .versionHashModifier)
        coder.encodeObject(storedRenamingIdentifier ?? storedName, forKey: .renamingIdentifier)
        coder.encodeObject(storedIndexes as NSArray, forKey: .fetchIndexes)
        coder.encodeObject(storedUniquenessConstraints as NSArray, forKey: .uniquenessConstraints)
        coder.encodeObject(storedCompoundIndexes as NSArray, forKey: .compoundIndexes)
        coder.encodeObject(storedSpotlightExpression, forKey: .spotlightDisplayName)
    }

    /// Reads an entity archived by -encodeWithCoder: or by the model compiler. Properties come back
    /// in their archived order, or by name when the archive does not record it.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        storedName = coder.decodeString(.entityName)
        let className = coder.decodeString(.className)
        storedClassName = className == "NSManagedObject" ? nil : className
        storedAbstract = coder.decodeFlag(.isAbstract)
        let byName = coder.decodeDescriptionDictionary(.properties, of: NSPropertyDescription.self) ?? [:]
        let order = coder.decodePropertyList(.propertyOrder) as? [String] ?? byName.keys.sorted()
        properties = order.compactMap { byName[$0] } + byName.filter { !order.contains($0.key) }.sorted { $0.key < $1.key }.map(\.value)
        subentities = (coder.decodeDescriptionDictionary(.subentities, of: NSEntityDescription.self) ?? [:])
            .sorted { $0.key < $1.key }.map(\.value)
        if let parent = coder.decodeDescriptions(.superentity, as: NSEntityDescription.self) { parentEntity = parent }
        let userInfo = coder.decodePropertyList(.userInfo) as? [AnyHashable: Any]
        storedUserInfo = userInfo?.isEmpty == true ? nil : userInfo
        storedVersionHashModifier = coder.decodeString(.versionHashModifier)
        let renaming = coder.decodeString(.renamingIdentifier)
        storedRenamingIdentifier = renaming == storedName ? nil : renaming
        indexes = coder.decodeDescriptionArray(.fetchIndexes, of: NSFetchIndexDescription.self) ?? []
        for index in storedIndexes {
            for element in index.elements { element.resolveProperty(in: self) }
        }
        storedUniquenessConstraints = coder.decodePropertyList(.uniquenessConstraints) as? [[Any]] ?? []
        storedCompoundIndexes = coder.decodeDescriptionArray(.compoundIndexes, of: NSArray.self)?.map { $0 as [AnyObject] } ?? []
        if let expression = coder.decodeExpression(.spotlightDisplayName) { storedSpotlightExpression = expression }
    }

    /// Creates an unnamed entity with no properties.
    // Required so that copies can be made with `type(of: self).init()`; kept out of the public
    // Swift API by the SPI group, where NSObject's initializer already serves.
    @_spi(CoreDataCopying) @objc(init) public required override init() {
        super.init()
    }

    /// An entity with the same settings and copies of the properties, in no model and with no
    /// sub- or superentities.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = type(of: self).init()
        copy.storedClassName = storedClassName
        copy.storedName = storedName
        copy.storedAbstract = storedAbstract
        copy.properties = storedProperties.map { $0.copy() as! NSPropertyDescription }
        copy.storedUserInfo = storedUserInfo
        copy.storedVersionHashModifier = storedVersionHashModifier
        copy.storedRenamingIdentifier = storedRenamingIdentifier
        copy.indexes = storedIndexes.map { $0.copy() as! NSFetchIndexDescription }
        copy.storedUniquenessConstraints = storedUniquenessConstraints
        copy.storedCompoundIndexes = storedCompoundIndexes
        copy.storedSpotlightExpression = storedSpotlightExpression
        return copy
    }

    /// Enumerates the entity's properties.
    @objc(countByEnumeratingWithState:objects:count:)
    func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>, objects buffer: AutoreleasingUnsafeMutablePointer<AnyObject?>, count len: UInt) -> UInt {
        if state.pointee.state == 0 { enumeratedProperties = storedProperties as NSArray }
        return UInt(enumeratedProperties.countByEnumerating(with: state, objects: buffer, count: Int(len)))
    }
}

extension NSEntityDescription {
    /// The model the entity belongs to, or nil.
    @nonobjc final var ownerModel: NSManagedObjectModel? {
        get { owningModel }
        set { owningModel = newValue }
    }

    /// Items keyed by their names, leaving out unnamed ones.
    @nonobjc static func keyedByName<Item>(_ items: [Item], name: (Item) -> String?) -> [String: Item] {
        var result: [String: Item] = [:]
        for item in items {
            if let key = name(item) { result[key] = item }
        }
        return result
    }
}
