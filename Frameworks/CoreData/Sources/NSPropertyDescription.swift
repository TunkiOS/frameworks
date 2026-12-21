import Foundation

@objc @implementation
extension NSPropertyDescription {
    @nonobjc final fileprivate unowned(unsafe) var owningEntity: NSEntityDescription?
    @nonobjc final private var storedName: String = ""
    @nonobjc final private var storedOptional = true
    @nonobjc final private var storedTransient = false
    @nonobjc final private var storedPredicates: [NSPredicate] = []
    @nonobjc final private var storedWarnings: [Any] = []
    @nonobjc final private var storedUserInfo: [AnyHashable: Any]?
    @nonobjc final private var storedIndexed = false
    @nonobjc final private var storedVersionHashModifier: String?
    @nonobjc final private var storedIndexedBySpotlight = false
    @nonobjc final private var storedInExternalRecord = false
    @nonobjc final private var storedRenamingIdentifier: String?

    /// Creates a property description with no name, optional and not transient.
    // Required so that copies can be made with `type(of: self).init()`; kept out of the public
    // Swift API by the SPI group, where NSObject's initializer already serves.
    @_spi(CoreDataCopying) @objc(init) public required override init() {
        super.init()
    }

    /// The entity whose properties include this one. It is not retained; a property that belongs
    /// to no entity reports nil to Objective-C callers.
    @objc(entity)
    unowned(unsafe) var entity: NSEntityDescription { unsafeBitCast(owningEntity, to: NSEntityDescription.self) }

    /// The property's name, unique within its entity.
    @objc(name)
    var name: String {
        get { storedName }
        set { storedName = newValue }
    }

    /// Whether the property may be left without a value; new properties are optional.
    @objc(optional)
    var isOptional: Bool {
        @objc(isOptional) get { storedOptional }
        set { storedOptional = newValue }
    }

    /// Whether the property's value is kept in memory only and never saved.
    @objc(transient)
    var isTransient: Bool {
        @objc(isTransient) get { storedTransient }
        set { storedTransient = newValue }
    }

    /// The predicates a value must satisfy to be valid.
    @objc(validationPredicates)
    var validationPredicates: [NSPredicate] { storedPredicates }

    /// The messages reported when the matching validation predicate fails.
    @objc(validationWarnings)
    var validationWarnings: [Any] { storedWarnings }

    /// Replaces the validation predicates and their warnings together.
    @objc(setValidationPredicates:withValidationWarnings:)
    func setValidationPredicates(_ validationPredicates: [NSPredicate]?, withValidationWarnings validationWarnings: [String]?) {
        storedPredicates = validationPredicates ?? []
        storedWarnings = validationWarnings ?? []
    }

    /// Application-defined information kept with the property.
    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { storedUserInfo }
        set { storedUserInfo = newValue }
    }

    /// Whether the store should index the property.
    @objc(indexed)
    var isIndexed: Bool {
        @objc(isIndexed) get { storedIndexed }
        set { storedIndexed = newValue }
    }

    /// A digest of what decides how the property is stored; equal for versions that store alike.
    @objc(versionHash)
    var versionHash: Data { VersionHashes.property(self) }

    /// A string mixed into the version hash, to tell apart versions with the same structure.
    @objc(versionHashModifier)
    var versionHashModifier: String? {
        get { storedVersionHashModifier }
        set { storedVersionHashModifier = newValue }
    }

    /// Whether Spotlight should index the property.
    @objc(indexedBySpotlight)
    var isIndexedBySpotlight: Bool {
        @objc(isIndexedBySpotlight) get { storedIndexedBySpotlight }
        set { storedIndexedBySpotlight = newValue }
    }

    /// Whether the property's value is written to external records.
    @objc(storedInExternalRecord)
    var isStoredInExternalRecord: Bool {
        @objc(isStoredInExternalRecord) get { storedInExternalRecord }
        set { storedInExternalRecord = newValue }
    }

    /// The property's name in the previous model version, for migration.
    @objc(renamingIdentifier)
    var renamingIdentifier: String? {
        get { storedRenamingIdentifier }
        set { storedRenamingIdentifier = newValue }
    }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        fatalError("not implemented")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        fatalError("not implemented")
    }

    /// A description of the same class with the same settings, belonging to no entity.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = type(of: self).init()
        copy.storedName = storedName
        copy.storedOptional = storedOptional
        copy.storedTransient = storedTransient
        copy.storedPredicates = storedPredicates
        copy.storedWarnings = storedWarnings
        copy.storedUserInfo = storedUserInfo
        copy.storedIndexed = storedIndexed
        copy.storedVersionHashModifier = storedVersionHashModifier
        copy.storedIndexedBySpotlight = storedIndexedBySpotlight
        copy.storedInExternalRecord = storedInExternalRecord
        copy.storedRenamingIdentifier = storedRenamingIdentifier
        if let attribute = self as? NSAttributeDescription, let target = copy as? NSAttributeDescription {
            attribute.copyAttributeSettings(to: target)
        }
        if let relationship = self as? NSRelationshipDescription, let target = copy as? NSRelationshipDescription {
            relationship.copyRelationshipSettings(to: target)
        }
        if let expression = self as? NSExpressionDescription, let target = copy as? NSExpressionDescription {
            expression.copyExpressionSettings(to: target)
        }
        return copy
    }
}

extension NSPropertyDescription {
    /// The entity the property belongs to, or nil.
    @nonobjc final var ownerEntity: NSEntityDescription? {
        get { owningEntity }
        set { owningEntity = newValue }
    }
}
