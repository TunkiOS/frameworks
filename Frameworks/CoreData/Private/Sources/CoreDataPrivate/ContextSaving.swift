#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import CoreModel

// Saving, and the other ways a context's changes end: rollback, reset,
// refreshing objects, and taking in changes another context saved.

extension ObjectContext {
    /// Saves the unsaved changes: to the primary store for a root context,
    /// into the parent for a child. Objects are validated first; a root
    /// context also checks the rows it changes for conflicts, which its
    /// merge policy resolves. Returns what was written.
    @discardableResult
    public func save() throws -> SavedChanges {
        processPendingChanges()
        guard hasChanges else { return SavedChanges() }
        for object in inserted + updated + deleted { lifecycleHandler?(object, .willSave) }
        processPendingChanges()
        try validate()
        let changes = parent == nil ? try writeToStore() : try writeToParent()
        for object in changes.inserted + changes.updated + changes.deleted { lifecycleHandler?(object, .didSave) }
        didSave?(changes)
        announce(changes)
        return changes
    }

    // MARK: Validation

    /// Required properties must have values, to-many relationships must hold
    /// between their minimum and maximum, and a deleted object must not
    /// leave objects in a relationship whose rule is deny.
    func validate() throws {
        var errors: [CoreDataError] = []
        for object in inserted + updated {
            for property in model.properties(of: object.entityName) where !property.isTransient {
                switch property {
                case .attribute(let attribute) where attribute.kind.isStored:
                    if !attribute.isOptional, (object.attributes[attribute.name] ?? .null) == .null {
                        errors.append(failure(CoreDataError.missingMandatoryProperty, "\(attribute.name) is a required value.",
                                              attribute.name, object))
                    }
                case .relationship(let relationship):
                    let count = RelationshipLinks.keys(object.relationships[relationship.name] ?? .null).count
                    if !relationship.isToMany {
                        if !relationship.isOptional, count == 0 {
                            errors.append(failure(CoreDataError.missingMandatoryProperty, "\(relationship.name) is a required value.",
                                                  relationship.name, object))
                        }
                    } else if count > 0 || !relationship.isOptional {
                        if count < relationship.minCount || (!relationship.isOptional && count == 0) {
                            errors.append(failure(CoreDataError.relationshipLacksMinimumCount,
                                                  "\(relationship.name) has too few objects.", relationship.name, object))
                        } else if relationship.maxCount > 1, count > relationship.maxCount {
                            errors.append(failure(CoreDataError.relationshipExceedsMaximumCount,
                                                  "\(relationship.name) has too many objects.", relationship.name, object))
                        }
                    }
                default:
                    break
                }
            }
        }
        for object in deleted {
            for relationship in model.relationships(of: object.entityName) where relationship.deleteRule == .deny {
                let remaining = objects(forKeys: RelationshipLinks.keys(object.relationships[relationship.name] ?? .null))
                    .filter { !$0.isDeleted }
                if !remaining.isEmpty {
                    errors.append(failure(CoreDataError.relationshipDeniedDelete,
                                          "\(relationship.name) still holds objects, so \(object.entityName) cannot be deleted.",
                                          relationship.name, object))
                }
            }
        }
        if errors.count == 1 { throw errors[0] }
        if errors.count > 1 {
            throw CoreDataError(code: CoreDataError.multipleValidationErrors, message: "Multiple validation errors occurred.", details: errors)
        }
    }

    private func failure(_ code: Int, _ message: String, _ key: String, _ object: ManagedObject) -> CoreDataError {
        CoreDataError(code: code, message: message, key: key, object: object)
    }

    // MARK: Writing

    private func writeToStore() throws -> SavedChanges {
        guard let store = coordinator.primaryStore else {
            throw CoreDataError(code: CoreDataError.general, message: "The coordinator has no persistent stores.")
        }
        guard !store.isReadOnly else {
            throw CoreDataError(code: CoreDataError.storeSave, message: "The store is read-only.")
        }
        // Conflicts: rows changed in the store since the objects read them.
        var conflicts: [MergeConflict] = []
        for object in updated + deleted {
            guard let snapshot = object.snapshot else { continue }
            let persisted: ModelData?
            do {
                persisted = try store.backend.fetch(EntityName(rawValue: object.entityName), object.rowKey)
            } catch {
                throw CoreDataError(code: CoreDataError.storeSave, message: "The store could not be read: \(error)")
            }
            if let persisted, ChangeComparison.changedKeys(MergePolicy.restrict(persisted, like: snapshot), snapshot).isEmpty { continue }
            if persisted == nil, object.isDeleted { continue }
            conflicts.append(MergeConflict(object: object, snapshot: snapshot, persisted: persisted))
        }
        if !conflicts.isEmpty, mergePolicy == .error {
            throw CoreDataError(code: CoreDataError.merge, message: "The save could not merge changes saved elsewhere.",
                                conflicts: conflicts)
        }
        for conflict in conflicts { _ = mergePolicy.resolve(conflict, in: self) }

        let saved = SavedChanges(inserted: inserted, updated: updated, deleted: deleted)
        let updatedKeys = saved.updated.map { object in
            (object.objectID, ChangeComparison.changedKeys(object.storedData, object.snapshot).map(StoredName.propertyName))
        }
        let tombstones = saved.deleted.map { object in (object.objectID, object.tombstone()) }
        do {
            try store.backend.write((saved.inserted + saved.updated).map(\.storedData),
                                    deleting: saved.deleted.map { (EntityName(rawValue: $0.entityName), $0.rowKey) })
        } catch {
            throw CoreDataError(code: CoreDataError.storeSave, message: "The store could not be saved: \(error)")
        }
        for object in saved.inserted {
            object.store = store
            object.objectID = ManagedObjectID(entityName: object.entityName, storeIdentifier: store.identifier, rowKey: object.rowKey)
        }
        if store.tracksHistory {
            let saver = HistoryAuthor(author: transactionAuthor, contextName: name,
                                      bundleID: historySaver.bundleID, processID: historySaver.processID)
            do {
                try store.recordHistory(inserted: saved.inserted.map(\.objectID), updated: updatedKeys, deleted: tombstones,
                                        by: saver, at: Date().timeIntervalSinceReferenceDate)
            } catch {
                throw CoreDataError(code: CoreDataError.storeSave, message: "The store's history could not be saved: \(error)")
            }
        }
        settle(saved)
        return saved
    }

    private func writeToParent() throws -> SavedChanges {
        guard let parent else { return SavedChanges() }
        let saved = SavedChanges(inserted: inserted, updated: updated, deleted: deleted)
        for object in saved.inserted {
            let copy = parent.registered[object.rowKey]
                ?? ManagedObject(entity: object.entity, objectID: object.objectID, context: parent, store: object.store)
            copy.attributes = object.attributes
            copy.relationships = object.relationships
            copy.opaque = object.opaque
            copy.isFault = false
            if parent.registered[object.rowKey] == nil {
                copy.isInserted = true
                parent.registered[object.rowKey] = copy
                parent.inserted.append(copy)
            } else {
                parent.markUpdated(copy)
            }
        }
        for object in saved.updated {
            guard let target = parent.object(forRowKey: object.rowKey), !target.isDeleted else { continue }
            try parent.fireFault(target)
            let current = object.storedData
            for key in ChangeComparison.changedKeys(current, object.snapshot) {
                let name = StoredName.propertyName(key)
                if let value = current.attributes[key] { target.attributes[name] = value }
                if let value = current.relationships[key] { target.relationships[name] = value }
            }
            for (key, value) in object.attributes where model.property(named: key, in: object.entityName)?.isTransient == true {
                target.attributes[key] = value
            }
            target.opaque = object.opaque
            parent.markUpdated(target)
        }
        for object in saved.deleted {
            guard let target = parent.object(forRowKey: object.rowKey) else { continue }
            try? parent.delete(target)
        }
        settle(saved)
        return saved
    }

    /// Marks a written save done: new and changed objects take their
    /// current values as saved, deleted ones are forgotten.
    private func settle(_ saved: SavedChanges) {
        for object in saved.inserted + saved.updated {
            object.isInserted = false
            object.isUpdated = false
            object.snapshot = object.storedData
        }
        for object in saved.deleted { forget(object) }
        inserted = []
        updated = []
        deleted = []
        pendingDeletions = []
    }

    /// Hands a save to the contexts that take in changes automatically: the
    /// children, and for a root context, the coordinator's other root contexts.
    private func announce(_ changes: SavedChanges) {
        var receivers = children.compactMap(\.context)
        if parent == nil { receivers += coordinator.rootContexts(besides: self) }
        for receiver in receivers where receiver.automaticallyMergesChangesFromParent {
            receiver.merge(changes)
        }
    }

    // MARK: Discarding

    /// Drops every unsaved change: new objects go, changed and deleted ones
    /// return to their last saved values.
    public func rollback() {
        for object in inserted { forget(object) }
        for object in updated + deleted {
            if let snapshot = object.snapshot { object.load(snapshot, model: model) }
            object.isUpdated = false
            object.isDeleted = false
        }
        inserted = []
        updated = []
        deleted = []
        pendingDeletions = []
    }

    /// Forgets every registered object and change.
    public func reset() {
        for object in registered.values {
            object.context = nil
            object.owner = nil
        }
        registered = [:]
        inserted = []
        updated = []
        deleted = []
        pendingDeletions = []
    }

    /// Reads an object's values again. Merging keeps its unsaved changes over
    /// the new values; otherwise its changes are dropped and it becomes a
    /// fault, read again when next used. New and deleted objects stay as they are.
    public func refresh(_ object: ManagedObject, mergeChanges: Bool) {
        guard object.context === self, !object.isInserted, !object.isDeleted else { return }
        if !mergeChanges {
            guard !object.isFault else { return }
            lifecycleHandler?(object, .willTurnIntoFault)
            object.attributes = [:]
            object.relationships = [:]
            object.opaque = [:]
            object.snapshot = nil
            object.isFault = true
            object.isUpdated = false
            updated.removeAll { $0 === object }
            lifecycleHandler?(object, .didTurnIntoFault)
            return
        }
        guard !object.isFault, let fresh = try? sourceRow(forKey: object.rowKey) else { return }
        let local = object.storedData
        let changed = ChangeComparison.changedKeys(local, object.snapshot)
        object.load(fresh, model: model)
        let merged = object.storedData
        var values = merged
        for key in changed {
            if let value = local.attributes[key] { values.attributes[key] = value }
            if let value = local.relationships[key] { values.relationships[key] = value }
        }
        object.load(values, model: model, asSnapshot: false)
        if ChangeComparison.changedKeys(object.storedData, object.snapshot).isEmpty {
            object.isUpdated = false
            updated.removeAll { $0 === object }
        }
    }

    /// Refreshes every registered object, keeping unsaved changes.
    public func refreshAllObjects() {
        for object in Array(registered.values) { refresh(object, mergeChanges: true) }
    }

    /// Takes in another context's saved changes: objects it deleted are
    /// forgotten here, objects it updated are read again, unsaved changes
    /// made here kept over them.
    public func merge(_ changes: SavedChanges) {
        merge(updatedIDs: changes.updated.map(\.objectID), deletedIDs: changes.deleted.map(\.objectID))
    }

    /// Takes in changes another context saved, given by object ID.
    public func merge(updatedIDs: [ManagedObjectID], deletedIDs: [ManagedObjectID]) {
        for id in deletedIDs {
            if let object = registered[id.rowKey] { forget(object) }
        }
        for id in updatedIDs {
            if let object = registered[id.rowKey] { refresh(object, mergeChanges: true) }
        }
    }
}
