import Foundation
import CoreDataPrivate

@objc @implementation
extension NSEntityMapping {
    @nonobjc final private var storedName: String?
    @nonobjc final private var storedType: NSEntityMappingType = .undefinedEntityMappingType
    @nonobjc final private var storedSourceName: String?
    @nonobjc final private var storedSourceHash: Data?
    @nonobjc final private var storedDestinationName: String?
    @nonobjc final private var storedDestinationHash: Data?
    @nonobjc final private var storedAttributeMappings: [NSPropertyMapping]? = []
    @nonobjc final private var storedRelationshipMappings: [NSPropertyMapping]? = []
    @nonobjc final private var storedSourceExpression: NSExpression?
    @nonobjc final private var storedUserInfo: [AnyHashable: Any]?
    @nonobjc final private var storedPolicyClassName: String?

    // QUIRK: a mapping with no name set is named after its entities, "source->destination", with
    // "(null)" for a missing one. Observed on macOS 27 by reading the name of a new NSEntityMapping;
    // pinned by Tests/Migration.swift.
    /// The mapping's name, unique in its mapping model.
    @objc(name)
    var name: String! {
        get { storedName ?? "\(storedSourceName ?? "(null)")->\(storedDestinationName ?? "(null)")" }
        set { storedName = newValue }
    }

    /// What the mapping does: add, remove, copy or transform instances, or what its policy decides.
    @objc(mappingType)
    var mappingType: NSEntityMappingType {
        get { storedType }
        set { storedType = newValue }
    }

    /// The name of the entity instances are migrated from.
    @objc(sourceEntityName)
    var sourceEntityName: String? {
        get { storedSourceName }
        set { storedSourceName = newValue }
    }

    /// The version hash of the source entity.
    @objc(sourceEntityVersionHash)
    var sourceEntityVersionHash: Data? {
        get { storedSourceHash }
        set { storedSourceHash = newValue }
    }

    /// The name of the entity instances are migrated to.
    @objc(destinationEntityName)
    var destinationEntityName: String? {
        get { storedDestinationName }
        set { storedDestinationName = newValue }
    }

    /// The version hash of the destination entity.
    @objc(destinationEntityVersionHash)
    var destinationEntityVersionHash: Data? {
        get { storedDestinationHash }
        set { storedDestinationHash = newValue }
    }

    /// How the destination's attributes are set.
    @objc(attributeMappings)
    var attributeMappings: [NSPropertyMapping]? {
        get { storedAttributeMappings }
        set { storedAttributeMappings = newValue }
    }

    /// How the destination's relationships are set.
    @objc(relationshipMappings)
    var relationshipMappings: [NSPropertyMapping]? {
        get { storedRelationshipMappings }
        set { storedRelationshipMappings = newValue }
    }

    /// The expression that gives the source instances; every instance of the source entity when nil.
    @objc(sourceExpression)
    var sourceExpression: NSExpression? {
        get { storedSourceExpression }
        set { storedSourceExpression = newValue }
    }

    /// Information a program keeps with the mapping.
    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { storedUserInfo }
        set { storedUserInfo = newValue }
    }

    /// The name of the NSEntityMigrationPolicy subclass that migrates the instances; the base class
    /// when nil.
    @objc(entityMigrationPolicyClassName)
    var entityMigrationPolicyClassName: String? {
        get { storedPolicyClassName }
        set { storedPolicyClassName = newValue }
    }
}

extension NSEntityMapping {
    /// Archives the mapping under the keys the system framework's mapping models use.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedName, forKey: .mappingName)
        coder.encodeInteger(Int(storedType.rawValue), forKey: .mappingType)
        coder.encodeObject(storedSourceName, forKey: .mappingSourceName)
        coder.encodeObject(storedSourceHash, forKey: .sourceEntityVersionHash)
        coder.encodeObject(storedDestinationName, forKey: .mappingDestinationName)
        coder.encodeObject(storedDestinationHash, forKey: .destinationEntityVersionHash)
        coder.encodeObject(storedAttributeMappings.map { $0 as NSArray }, forKey: .attributeMappings)
        coder.encodeObject(storedRelationshipMappings.map { $0 as NSArray }, forKey: .relationshipMappings)
        coder.encodeObject(storedSourceExpression, forKey: .sourceExpression)
        coder.encodeObject(storedUserInfo.map { $0 as NSDictionary }, forKey: .userInfo)
        coder.encodeObject(storedPolicyClassName, forKey: .migrationPolicyClassName)
    }

    /// Reads a mapping archived by -encodeWithCoder: or found in a compiled mapping model.
    @objc(initWithCoder:)
    convenience init?(coder: NSCoder) {
        self.init()
        storedName = coder.decodeString(.mappingName)
        storedType = NSEntityMappingType(rawValue: UInt(clamping: coder.decodeInteger(.mappingType))) ?? .undefinedEntityMappingType
        storedSourceName = coder.decodeString(.mappingSourceName)
        storedSourceHash = coder.decodePropertyList(.sourceEntityVersionHash) as? Data
        storedDestinationName = coder.decodeString(.mappingDestinationName)
        storedDestinationHash = coder.decodePropertyList(.destinationEntityVersionHash) as? Data
        storedAttributeMappings = coder.decodeDescriptionArray(.attributeMappings, of: NSPropertyMapping.self) ?? []
        storedRelationshipMappings = coder.decodeDescriptionArray(.relationshipMappings, of: NSPropertyMapping.self) ?? []
        storedSourceExpression = coder.decodeExpression(.sourceExpression)
        storedUserInfo = coder.decodePropertyList(.userInfo) as? [AnyHashable: Any]
        storedPolicyClassName = coder.decodeString(.migrationPolicyClassName)
    }
}
