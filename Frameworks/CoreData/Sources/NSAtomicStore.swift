import Foundation

@objc @implementation
extension NSAtomicStore {
    @objc(load:)
    func load() throws {
        fatalError("not implemented")
    }

    @objc(save:)
    func save() throws {
        fatalError("not implemented")
    }

    @objc(newCacheNodeForManagedObject:)
    func newCacheNode(for managedObject: NSManagedObject) -> NSAtomicStoreCacheNode {
        fatalError("not implemented")
    }

    @objc(updateCacheNode:fromManagedObject:)
    func updateCacheNode(_ node: NSAtomicStoreCacheNode, from managedObject: NSManagedObject) {
        fatalError("not implemented")
    }

    @objc(cacheNodes)
    func cacheNodes() -> Set<NSAtomicStoreCacheNode> {
        fatalError("not implemented")
    }

    @objc(addCacheNodes:)
    func addCacheNodes(_ cacheNodes: Set<NSAtomicStoreCacheNode>) {
        fatalError("not implemented")
    }

    @objc(willRemoveCacheNodes:)
    func willRemoveCacheNodes(_ cacheNodes: Set<NSAtomicStoreCacheNode>) {
        fatalError("not implemented")
    }

    @objc(cacheNodeForObjectID:)
    func cacheNode(for objectID: NSManagedObjectID) -> NSAtomicStoreCacheNode? {
        fatalError("not implemented")
    }

    @objc(objectIDForEntity:referenceObject:)
    func objectID(for entity: NSEntityDescription, withReferenceObject data: Any) -> NSManagedObjectID {
        fatalError("not implemented")
    }

    @objc(newReferenceObjectForManagedObject:)
    func newReferenceObject(for managedObject: NSManagedObject) -> Any {
        fatalError("not implemented")
    }

    @objc(referenceObjectForObjectID:)
    func referenceObject(for objectID: NSManagedObjectID) -> Any {
        fatalError("not implemented")
    }
}
