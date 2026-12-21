import Foundation

@objc @implementation
extension NSEntityMigrationPolicy {
    /// Called before an entity mapping is run; does nothing here.
    @objc(beginEntityMapping:manager:error:)
    func begin(_ mapping: NSEntityMapping, with manager: NSMigrationManager) throws {
    }

    /// Makes the destination instance for a source instance: one of the mapping's destination
    /// entity, its attributes set from the mapping's value expressions, and associates the two. Add
    /// and remove mappings make none.
    @objc(createDestinationInstancesForSourceInstance:entityMapping:manager:error:)
    func createDestinationInstances(forSource sInstance: NSManagedObject, in mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        guard mapping.mappingType != .addEntityMappingType, mapping.mappingType != .removeEntityMappingType,
              let name = mapping.destinationEntityName,
              let entity = manager.destinationModel.entitiesByName[name] else { return }
        let destination = makeManagedObject(of: entity)
        manager.destinationContext.insert(destination)
        for propertyMapping in mapping.attributeMappings ?? [] {
            guard let key = propertyMapping.name, let expression = propertyMapping.valueExpression else { continue }
            let value = MigrationValues.evaluate(expression, source: sInstance, destination: destination, mapping: mapping,
                                                 propertyMapping: propertyMapping, policy: self, manager: manager)
            if let value, !(value is NSNull) { destination.setValue(value, forKey: key) }
        }
        manager.associate(sourceInstance: sInstance, withDestinationInstance: destination, for: mapping)
    }

    /// Called once every instance of a mapping is made; does nothing here.
    @objc(endInstanceCreationForEntityMapping:manager:error:)
    func endInstanceCreation(forMapping mapping: NSEntityMapping, manager: NSMigrationManager) throws {
    }

    /// Sets a destination instance's relationships from the mapping's value expressions, evaluated
    /// for its source instance: the first object for a to-one relationship, a set (or ordered set)
    /// for a to-many one.
    @objc(createRelationshipsForDestinationInstance:entityMapping:manager:error:)
    func createRelationships(forDestination dInstance: NSManagedObject, in mapping: NSEntityMapping, manager: NSMigrationManager) throws {
        guard let source = manager.sourceInstances(forEntityMappingName: mapping.name, destinationInstances: [dInstance]).first else { return }
        let relationships = dInstance.entity.relationshipsByName
        for propertyMapping in mapping.relationshipMappings ?? [] {
            guard let key = propertyMapping.name, let expression = propertyMapping.valueExpression,
                  let relationship = relationships[key] else { continue }
            let value = MigrationValues.evaluate(expression, source: source, destination: dInstance, mapping: mapping,
                                                 propertyMapping: propertyMapping, policy: self, manager: manager)
            let objects = MigrationValues.objects(value)
            if relationship.isToMany {
                dInstance.setValue(relationship.isOrdered ? NSOrderedSet(array: objects) : NSSet(array: objects), forKey: key)
            } else {
                dInstance.setValue(objects.first, forKey: key)
            }
        }
    }

    /// Called once every relationship of a mapping is set; does nothing here.
    @objc(endRelationshipCreationForEntityMapping:manager:error:)
    func endRelationshipCreation(forMapping mapping: NSEntityMapping, manager: NSMigrationManager) throws {
    }

    /// Called before the destination is saved, for checks of a policy's own; does nothing here.
    @objc(performCustomValidationForEntityMapping:manager:error:)
    func performCustomValidation(forMapping mapping: NSEntityMapping, manager: NSMigrationManager) throws {
    }

    /// Called when an entity mapping is done; does nothing here.
    @objc(endEntityMapping:manager:error:)
    func end(_ mapping: NSEntityMapping, manager: NSMigrationManager) throws {
    }
}

/// Evaluating a mapping's expressions.
enum MigrationValues {
    /// An expression's value for a source instance, with the migration's variables bound.
    static func evaluate(_ expression: NSExpression, source: NSManagedObject, destination: NSManagedObject?, mapping: NSEntityMapping,
                         propertyMapping: NSPropertyMapping?, policy: NSEntityMigrationPolicy, manager: NSMigrationManager) -> Any? {
        let variables = NSMutableDictionary()
        variables[NSMigrationManagerKey] = manager
        variables[NSMigrationSourceObjectKey] = source
        variables[NSMigrationEntityMappingKey] = mapping
        variables[NSMigrationEntityPolicyKey] = policy
        if let destination { variables[NSMigrationDestinationObjectKey] = destination }
        if let propertyMapping { variables[NSMigrationPropertyMappingKey] = propertyMapping }
        return expression.expressionValue(with: source, context: variables)
    }

    /// The objects a value holds: those of a collection, the value itself, or none.
    static func objects(_ value: Any?) -> [AnyObject] {
        switch value {
        case nil, is NSNull: return []
        case let array as NSArray: return array.map { $0 as AnyObject }
        case let set as NSOrderedSet: return set.array.map { $0 as AnyObject }
        case let set as NSSet: return set.allObjects.map { $0 as AnyObject }
        case let object?: return [object as AnyObject]
        }
    }
}
