import Foundation
import CoreDataPrivate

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

    /// Archives the property's settings, and those of its kind of property, under the keys and in
    /// the shapes the model compiler writes.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedName, forKey: .propertyName)
        coder.encodeObject(owningEntity, forKey: .entity)
        coder.encodeFlag(storedOptional, forKey: .isOptional)
        coder.encodeFlag(storedTransient, forKey: .isTransient)
        coder.encodeObject(ArchiveLayout.archivedRenamingIdentifier(storedRenamingIdentifier, name: storedName), forKey: .renamingIdentifier)
        coder.encodeObject(storedUserInfo.map { $0 as NSDictionary }, forKey: .userInfo)
        coder.encodeObject(storedVersionHashModifier, forKey: .versionHashModifier)
        coder.encodeFlag(storedIndexedBySpotlight, forKey: .indexedBySpotlight)
        coder.encodeFlag(storedIndexed, forKey: .isIndexed)
        coder.encodeFlag(storedInExternalRecord, forKey: .storedInExternalRecord)
        if !storedPredicates.isEmpty {
            coder.encodeObject(storedPredicates as NSArray, forKey: .validationPredicates)
            coder.encodeObject(storedWarnings as NSArray, forKey: .validationWarnings)
        }
        if let attribute = self as? NSAttributeDescription { attribute.encodeAttributeSettings(with: coder) }
        if let relationship = self as? NSRelationshipDescription { relationship.encodeRelationshipSettings(with: coder) }
        if let fetched = self as? NSFetchedPropertyDescription { fetched.encodeFetchedSettings(with: coder) }
        if let expression = self as? NSExpressionDescription { expression.encodeExpressionSettings(with: coder) }
    }

    /// Reads a property archived by -encodeWithCoder: or by the model compiler. The entity that
    /// holds it becomes its owner when it reads its properties.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        storedName = coder.decodeString(.propertyName) ?? ""
        storedOptional = coder.decodeFlag(.isOptional)
        storedTransient = coder.decodeFlag(.isTransient)
        storedRenamingIdentifier = ArchiveLayout.renamingIdentifier(archived: coder.decodeString(.renamingIdentifier), name: storedName)
        storedUserInfo = coder.decodePropertyList(.userInfo) as? [AnyHashable: Any]
        storedVersionHashModifier = coder.decodeString(.versionHashModifier)
        storedIndexedBySpotlight = coder.decodeFlag(.indexedBySpotlight)
        storedIndexed = coder.decodeFlag(.isIndexed)
        storedInExternalRecord = coder.decodeFlag(.storedInExternalRecord)
        storedPredicates = coder.decodeDescriptionArray(.validationPredicates, of: NSPredicate.self) ?? []
        storedWarnings = coder.decodePropertyList(.validationWarnings) as? [Any] ?? []
        if let attribute = self as? NSAttributeDescription { attribute.decodeAttributeSettings(from: coder) }
        if let relationship = self as? NSRelationshipDescription { relationship.decodeRelationshipSettings(from: coder) }
        if let fetched = self as? NSFetchedPropertyDescription { fetched.decodeFetchedSettings(from: coder) }
        if let expression = self as? NSExpressionDescription { expression.decodeExpressionSettings(from: coder) }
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
        if let fetched = self as? NSFetchedPropertyDescription, let target = copy as? NSFetchedPropertyDescription {
            target.fetchRequest = fetched.fetchRequest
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
