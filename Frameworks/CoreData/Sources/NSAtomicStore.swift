import Foundation
import CoreDataPrivate
import CoreModel

@objc @implementation
extension NSAtomicStore {
    @nonobjc final var nodes: [ObjectID: NSAtomicStoreCacheNode] = [:]
    @nonobjc final let references = ReferenceTable()

    /// Reads the store's contents; subclasses override it and add a cache node for each object.
    @objc(load:)
    func load() throws {
    }

    /// Writes the cache nodes to the store; subclasses override it.
    @objc(save:)
    func save() throws {
    }

    // QUIRK: the base class makes no cache node itself: a subclass that saves new objects must
    // override -newCacheNodeForManagedObject:, or the save raises NSInternalInconsistencyException.
    // Observed on macOS 27 by saving a new object to a subclass that calls super; pinned by
    // Tests/CustomStores.swift.
    /// The node for an object being saved for the first time; subclasses override it.
    @objc(newCacheNodeForManagedObject:)
    func newCacheNode(for managedObject: NSManagedObject) -> NSAtomicStoreCacheNode {
        raiseException(.internalInconsistencyException,
                       "\(Swift.type(of: self)) must override newCacheNodeForManagedObject: to make a cache node for a new object.")
    }

    /// Copies a saved object's values into its node; subclasses override it.
    @objc(updateCacheNode:fromManagedObject:)
    func updateCacheNode(_ node: NSAtomicStoreCacheNode, from managedObject: NSManagedObject) {
        raiseException(.internalInconsistencyException,
                       "\(Swift.type(of: self)) must override updateCacheNode:fromManagedObject: to copy a saved object's values.")
    }

    /// Every cache node the store holds.
    @objc(cacheNodes)
    func cacheNodes() -> Set<NSAtomicStoreCacheNode> {
        Set(nodes.values)
    }

    /// Adds nodes to the store, making their objects available to fetches.
    @objc(addCacheNodes:)
    func addCacheNodes(_ cacheNodes: Set<NSAtomicStoreCacheNode>) {
        guard let coordinator = persistentStoreCoordinator, let engineStore else { return }
        var rows: [ExternalRow] = []
        for node in cacheNodes {
            let id = node.objectID
            nodes[id.engineID.rowKey] = node
            rows.append(CustomStores.row(for: id, entity: id.entity, coordinator: coordinator) { property in
                node.value(forKey: property.name)
            })
        }
        raisingErrors { try coordinator.engineCoordinator.importRows(rows, into: engineStore) }
    }

    /// Called before nodes of deleted objects leave the store; subclasses override it.
    @objc(willRemoveCacheNodes:)
    func willRemoveCacheNodes(_ cacheNodes: Set<NSAtomicStoreCacheNode>) {
    }

    /// The node of an object, if the store has one.
    @objc(cacheNodeForObjectID:)
    func cacheNode(for objectID: NSManagedObjectID) -> NSAtomicStoreCacheNode? {
        nodes[objectID.engineID.rowKey]
    }

    // QUIRK: an object ID made from a reference object names it after "p" in its URI, and the same
    // reference gives the same ID. Observed on macOS 27 by making IDs from string references in
    // -load:; pinned by Tests/CustomStores.swift.
    /// The ID of the entity's object with the reference object, which the store chose.
    @objc(objectIDForEntity:referenceObject:)
    func objectID(for entity: NSEntityDescription, withReferenceObject data: Any) -> NSManagedObjectID {
        references.objectID(for: entity, reference: data, in: self)
    }

    /// The reference object for an object being saved for the first time; subclasses override it.
    @objc(newReferenceObjectForManagedObject:)
    func newReferenceObject(for managedObject: NSManagedObject) -> Any {
        raiseException(.internalInconsistencyException,
                       "\(Swift.type(of: self)) must override newReferenceObjectForManagedObject: to name new objects.")
    }

    /// The reference object an ID of the store was made from.
    @objc(referenceObjectForObjectID:)
    func referenceObject(for objectID: NSManagedObjectID) -> Any {
        references.reference(for: objectID.engineID.rowKey) as Any
    }
}

extension NSAtomicStore {
    // QUIRK: after a save the store is asked for a reference object and a node for each new object,
    // told which nodes go (even when none do), asked to update the nodes of changed objects, and
    // then to save. Observed on macOS 27 by logging the overridden methods of a subclass across
    // saves that insert, change and delete objects; pinned by Tests/CustomStores.swift.
    /// Brings the nodes up to date with a save, then saves the store.
    @nonobjc final func commit(inserted: [NSManagedObject], updated: [NSManagedObject], deleted: [NSManagedObject]) throws {
        for object in inserted {
            let id = object.objectID.engineID
            references.bind(id.rowKey, entity: id.entityName, to: newReferenceObject(for: object))
            nodes[id.rowKey] = newCacheNode(for: object)
        }
        let leaving = deleted.compactMap { nodes[$0.objectID.engineID.rowKey] }
        willRemoveCacheNodes(Set(leaving))
        for object in deleted { nodes[object.objectID.engineID.rowKey] = nil }
        for object in updated {
            guard let node = nodes[object.objectID.engineID.rowKey] else { continue }
            updateCacheNode(node, from: object)
        }
        try save()
    }
}
