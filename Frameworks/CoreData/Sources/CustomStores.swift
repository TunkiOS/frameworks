import Foundation
import CoreDataPrivate
import CoreModel

// Stores a program writes itself, as subclasses of NSAtomicStore or NSIncrementalStore registered
// for a store type. The engine keeps their rows in memory, read from the store when it is added;
// after each save the store is told what changed, through the methods its class overrides.

/// The reference objects of a program's store and the rows the engine keeps them under.
final class ReferenceTable {
    private struct Key: Hashable {
        var entity: String
        var reference: AnyHashable
    }

    private var rowByReference: [Key: ObjectID] = [:]
    private var referenceByRow: [ObjectID: Any] = [:]

    /// The permanent ID in the store of the entity's object with the reference.
    func objectID(for entity: NSEntityDescription, reference: Any, in store: NSPersistentStore) -> NSManagedObjectID {
        let name = entity.name ?? ""
        let key = Key(entity: name, reference: AnyHashable(reference as AnyObject as! NSObject))
        let identifier = store.identifier ?? ""
        let row: ObjectID
        if let known = rowByReference[key] {
            row = known
        } else {
            var made = ManagedObjectID.external(entityName: name, storeIdentifier: identifier, row: Self.text(reference))
            if referenceByRow[made.rowKey] != nil {
                made = ManagedObjectID.external(entityName: name, storeIdentifier: identifier, row: Self.text(reference), alternate: true)
            }
            row = made.rowKey
            bind(row, entity: name, to: reference)
        }
        let id = ManagedObjectID(entityName: name, storeIdentifier: identifier, rowKey: row)
        return store.persistentStoreCoordinator?.objectID(for: id) ?? NSManagedObjectID.make(id, entity: entity, store: store)
    }

    /// Records the reference of the entity's row.
    func bind(_ row: ObjectID, entity: String, to reference: Any) {
        rowByReference[Key(entity: entity, reference: AnyHashable(reference as AnyObject as! NSObject))] = row
        referenceByRow[row] = reference
    }

    /// The reference recorded for a row, if any.
    func reference(for row: ObjectID) -> Any? {
        referenceByRow[row]
    }

    /// Text naming a reference in object ID URIs.
    private static func text(_ reference: Any) -> String {
        switch reference {
        case let string as String: return string
        case let number as NSNumber: return number.stringValue
        default: return String(describing: reference)
        }
    }
}

enum CustomStores {
    /// The class registered for a type, when it is a subclass of NSAtomicStore or NSIncrementalStore.
    static func storeClass(for type: String) -> AnyClass? {
        guard let value = NSPersistentStoreCoordinator.registeredStoreTypes[type],
              let cls = value.nonretainedObjectValue as? AnyClass,
              cls.isSubclass(of: NSAtomicStore.self) || cls.isSubclass(of: NSIncrementalStore.self) else { return nil }
        return cls
    }

    @_silgen_name("CDMakeStore")
    private static func makeStore(_ cls: AnyClass, _ coordinator: NSPersistentStoreCoordinator, _ configuration: NSString?, _ url: NSURL,
                                  _ options: NSDictionary?) -> NSPersistentStore

    // QUIRK: the metadata a program's store gives in -loadMetadata: must name the store's type, or
    // adding it fails with NSPersistentStoreIncompatibleSchemaError (134010), whose user info holds
    // the metadata and a reason; the store's identifier is the metadata's NSStoreUUID. Observed on
    // macOS 27 by adding NSAtomicStore and NSIncrementalStore subclasses with and without
    // -loadMetadata:; pinned by Tests/CustomStores.swift.
    /// Adds a store of a program's class: reads its metadata, then, for an atomic store, its cache
    /// nodes, and for an incremental store, every object it fetches.
    static func add(_ cls: AnyClass, type: String, to coordinator: NSPersistentStoreCoordinator, configuration: String?,
                    url: URL?, options: [AnyHashable: Any]?) throws -> NSPersistentStore {
        let store = makeStore(cls, coordinator, configuration as NSString?, (url ?? URL(fileURLWithPath: "/dev/null")) as NSURL,
                              options as NSDictionary?)
        store.keepsOwnMetadata = true
        try store.loadMetadata()
        let metadata = store.metadata ?? [:]
        guard metadata[NSStoreTypeKey] as? String == type else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSPersistentStoreIncompatibleSchemaError, userInfo: [
                "metadata": metadata, "reason": "The store type in the metadata does not match the specified store type."])
        }
        var values = metadata
        for (key, value) in StoreMetadata.modelValues(coordinator.managedObjectModel) where values[key] == nil { values[key] = value }
        store.metadata = values
        let identifier = metadata[NSStoreUUIDKey] as? String ?? store.storedIdentifier ?? UUID().uuidString
        let readOnly = (options?[NSReadOnlyPersistentStoreOption] as? NSNumber)?.boolValue ?? false
        let engineStore = try translatingErrors {
            try coordinator.engineCoordinator.addStore(type: StoreType(rawValue: type), url: url, configuration: configuration,
                                                       options: [:], isReadOnly: readOnly, identifier: identifier)
        }
        store.engineStore = engineStore
        store.reportedType = type
        store.storedIdentifier = identifier
        return store
    }

    /// Reads a program's store into the engine: an atomic store's cache nodes, which it adds as it
    /// loads, or every object an incremental store fetches for each entity, with its values.
    static func load(_ store: NSPersistentStore, coordinator: NSPersistentStoreCoordinator) throws {
        if let atomic = store as? NSAtomicStore {
            try atomic.load()
            return
        }
        guard let incremental = store as? NSIncrementalStore, let engineStore = store.engineStore else { return }
        let context = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        context.persistentStoreCoordinator = coordinator
        var rows: [ExternalRow] = []
        for entity in coordinator.managedObjectModel.entities where !entity.isAbstract {
            let request = makeFetchRequest((entity.name ?? "") as NSString)
            request.entity = entity
            request.includesSubentities = false
            request.resultType = .managedObjectIDResultType
            let found = try incremental.execute(request, with: context) as? [Any] ?? []
            for item in found {
                guard let id = (item as? NSManagedObjectID) ?? (item as? NSManagedObject)?.objectID else { continue }
                let node = try incremental.newValuesForObject(with: id, with: context)
                rows.append(try row(for: id, entity: id.entity, coordinator: coordinator) { property in
                    if let value = node.value(for: property) { return value }
                    guard let relationship = property as? NSRelationshipDescription else { return nil }
                    return try incremental.newValue(forRelationship: relationship, forObjectWith: id, with: context)
                })
            }
        }
        try translatingErrors { try coordinator.engineCoordinator.importRows(rows, into: engineStore) }
    }

    /// The engine row for an object of a program's store, from its property values: attributes as
    /// objects, relationships as object IDs or cache nodes, or collections of them.
    static func row(for id: NSManagedObjectID, entity: NSEntityDescription, coordinator: NSPersistentStoreCoordinator,
                    value: (NSPropertyDescription) throws -> Any?) rethrows -> ExternalRow {
        var row = ExternalRow(id: id.engineID)
        let engineModel = coordinator.engineCoordinator.model
        for (name, attribute) in entity.attributesByName where !attribute.isTransient {
            guard let object = try value(attribute), !(object is NSNull),
                  let described = engineModel.attributes(of: entity.name ?? "").first(where: { $0.name == name }) else { continue }
            row.attributes[name] = AttributeObjects.value(object, attribute: described)
        }
        for (name, relationship) in entity.relationshipsByName where !relationship.isTransient {
            guard let object = try value(relationship) else { continue }
            row.relationships[name] = linkedIDs(object)
        }
        return row
    }

    /// The engine IDs a relationship value names.
    private static func linkedIDs(_ object: Any) -> [ManagedObjectID] {
        switch object {
        case let id as NSManagedObjectID: return [id.engineID]
        case let node as NSAtomicStoreCacheNode: return [node.objectID.engineID]
        case let managed as NSManagedObject: return [managed.objectID.engineID]
        case let set as NSSet: return set.allObjects.flatMap(linkedIDs)
        case let array as NSArray: return array.flatMap(linkedIDs)
        case let ordered as NSOrderedSet: return ordered.array.flatMap(linkedIDs)
        default: return []
        }
    }

    /// Tells the program's stores among those the objects belong to what a context saved.
    static func didSave(inserted: [NSManagedObject], updated: [NSManagedObject], deleted: [NSManagedObject],
                        in context: NSManagedObjectContext) throws {
        var stores: [ObjectIdentifier: NSPersistentStore] = [:]
        for object in inserted + updated + deleted {
            guard let store = object.objectID.persistentStore, store is NSAtomicStore || store is NSIncrementalStore else { continue }
            stores[ObjectIdentifier(store)] = store
        }
        for store in stores.values {
            func mine(_ objects: [NSManagedObject]) -> [NSManagedObject] {
                objects.filter { $0.objectID.persistentStore === store }
            }
            if let atomic = store as? NSAtomicStore {
                try atomic.commit(inserted: mine(inserted), updated: mine(updated), deleted: mine(deleted))
            } else if let incremental = store as? NSIncrementalStore {
                try incremental.commit(inserted: mine(inserted), updated: mine(updated), deleted: mine(deleted), in: context)
            }
        }
    }
}
