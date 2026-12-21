import Foundation

@objc @implementation
extension NSMergeConflict {
    @nonobjc final private var storedSource: NSManagedObject?
    @nonobjc final private var storedNewVersion: UInt = 0
    @nonobjc final private var storedOldVersion: UInt = 0
    @nonobjc final private var storedCached: [String : Any]?
    @nonobjc final private var storedPersisted: [String : Any]?
    /// The object whose save conflicted.
    @objc(sourceObject)
    var sourceObject: NSManagedObject { storedSource! }

    /// The object's current attribute values.
    @objc(objectSnapshot)
    var objectSnapshot: [String : Any]? {
        guard let source = storedSource else { return nil }
        let keys = source.entity.allProperties.compactMap { ($0 as? NSAttributeDescription)?.name }
        return source.dictionaryWithValues(forKeys: keys)
    }

    /// The values the coordinator had cached for the object.
    @objc(cachedSnapshot)
    var cachedSnapshot: [String : Any]? { storedCached }

    /// The values the store holds for the object.
    @objc(persistedSnapshot)
    var persistedSnapshot: [String : Any]? { storedPersisted }

    /// The version the save would have written.
    @objc(newVersionNumber)
    var newVersionNumber: UInt { storedNewVersion }

    /// The version the object had when it was read.
    @objc(oldVersionNumber)
    var oldVersionNumber: UInt { storedOldVersion }

    /// Makes a record of a version conflict for the object.
    @objc(initWithSource:newVersion:oldVersion:cachedSnapshot:persistedSnapshot:)
    init(source srcObject: NSManagedObject, newVersion newvers: UInt, oldVersion oldvers: UInt, cachedSnapshot cachesnap: [String : Any]?, persistedSnapshot persnap: [String : Any]?) {
        storedSource = srcObject
        storedNewVersion = newvers
        storedOldVersion = oldvers
        storedCached = cachesnap
        storedPersisted = persnap
        super.init()
    }
}

@objc @implementation
extension NSConstraintConflict {
    @nonobjc final private var storedConstraint: [String] = []
    @nonobjc final private var storedDatabaseObject: NSManagedObject?
    @nonobjc final private var storedDatabaseSnapshot: [String: Any]?
    @nonobjc final private var storedConflictingObjects: [NSManagedObject] = []
    @nonobjc final private var storedConflictingSnapshots: [[AnyHashable: Any]] = []

    /// The property names of the uniqueness constraint that was broken.
    @objc(constraint)
    var constraint: [String] { storedConstraint }

    /// The values the conflicting objects share for the constraint's properties.
    @objc(constraintValues)
    var constraintValues: [String : Any] {
        guard let object = storedConflictingObjects.first ?? storedDatabaseObject else { return [:] }
        return object.dictionaryWithValues(forKeys: storedConstraint)
    }

    /// The stored object the new ones conflict with, if any.
    @objc(databaseObject)
    var databaseObject: NSManagedObject? { storedDatabaseObject }

    /// The stored object's values.
    @objc(databaseSnapshot)
    var databaseSnapshot: [String : Any]? { storedDatabaseSnapshot }

    /// The objects being saved that break the constraint.
    @objc(conflictingObjects)
    var conflictingObjects: [NSManagedObject] { storedConflictingObjects }

    /// The values of those objects, in the same order.
    @objc(conflictingSnapshots)
    var conflictingSnapshots: [[AnyHashable : Any]] { storedConflictingSnapshots }

    /// Makes a record of a broken uniqueness constraint.
    @objc(initWithConstraint:databaseObject:databaseSnapshot:conflictingObjects:conflictingSnapshots:)
    init(constraint contraint: [String], database databaseObject: NSManagedObject?, databaseSnapshot: [AnyHashable : Any]?, conflicting conflictingObjects: [NSManagedObject], conflictingSnapshots: [Any]) {
        storedConstraint = contraint
        storedDatabaseObject = databaseObject
        storedDatabaseSnapshot = databaseSnapshot.map { snapshot in
            Dictionary(uniqueKeysWithValues: snapshot.compactMap { key, value in (key.base as? String).map { ($0, value) } })
        }
        storedConflictingObjects = conflictingObjects
        storedConflictingSnapshots = conflictingSnapshots.compactMap { $0 as? [AnyHashable: Any] }
        super.init()
    }
}

@objc @implementation
extension NSMergePolicy {
    @nonobjc final private var storedMergeType: NSMergePolicyType = NSMergePolicyType(rawValue: 0)!

    /// The shared policy of this merge type, the same object as the matching global.
    @objc(errorMergePolicy)
    class var error: NSMergePolicy { NSErrorMergePolicy as! NSMergePolicy }

    /// The shared policy of this merge type, the same object as the matching global.
    @objc(rollbackMergePolicy)
    class var rollback: NSMergePolicy { NSRollbackMergePolicy as! NSMergePolicy }

    /// The shared policy of this merge type, the same object as the matching global.
    @objc(overwriteMergePolicy)
    class var overwrite: NSMergePolicy { NSOverwriteMergePolicy as! NSMergePolicy }

    /// The shared policy of this merge type, the same object as the matching global.
    @objc(mergeByPropertyObjectTrumpMergePolicy)
    class var mergeByPropertyObjectTrump: NSMergePolicy { NSMergeByPropertyObjectTrumpMergePolicy as! NSMergePolicy }

    /// The shared policy of this merge type, the same object as the matching global.
    @objc(mergeByPropertyStoreTrumpMergePolicy)
    class var mergeByPropertyStoreTrump: NSMergePolicy { NSMergeByPropertyStoreTrumpMergePolicy as! NSMergePolicy }

    /// How the policy settles conflicts.
    @objc(mergeType)
    var mergeType: NSMergePolicyType { storedMergeType }

    /// Makes a policy of the merge type.
    @objc(initWithMergeType:)
    init(merge ty: NSMergePolicyType) {
        storedMergeType = ty
        super.init()
    }

    /// Settles conflicts of either kind as the merge type says.
    @objc(resolveConflicts:error:)
    func resolve(mergeConflicts list: [Any]) throws {
        try resolve(optimisticLockingConflicts: list.compactMap { $0 as? NSMergeConflict })
        try resolve(constraintConflicts: list.compactMap { $0 as? NSConstraintConflict })
    }

    /// Settles version conflicts: the error policy fails; the others keep the object's values, the
    /// store's, or a mix by property, on the object.
    @objc(resolveOptimisticLockingVersionConflicts:error:)
    func resolve(optimisticLockingConflicts list: [NSMergeConflict]) throws {
        guard !list.isEmpty else { return }
        switch storedMergeType {
        case .errorMergePolicyType:
            throw NSError(domain: NSCocoaErrorDomain, code: NSManagedObjectMergeError,
                          userInfo: [NSPersistentStoreSaveConflictsErrorKey: list])
        case .rollbackMergePolicyType:
            for conflict in list {
                conflict.sourceObject.managedObjectContext?.refresh(conflict.sourceObject, mergeChanges: false)
            }
        case .mergeByPropertyStoreTrumpMergePolicyType, .mergeByPropertyObjectTrumpMergePolicyType:
            let storeWins = storedMergeType == .mergeByPropertyStoreTrumpMergePolicyType
            for conflict in list {
                let object = conflict.sourceObject
                let changed = object.changedValues()
                for (key, value) in conflict.persistedSnapshot ?? [:] where storeWins || changed[key] == nil {
                    object.setPrimitiveValue(value is NSNull ? nil : value, forKey: key)
                }
            }
        default:
            break
        }
    }

    /// Settles broken uniqueness constraints: the error policy fails; the others leave the
    /// objects as they are.
    @objc(resolveConstraintConflicts:error:)
    func resolve(constraintConflicts list: [NSConstraintConflict]) throws {
        guard !list.isEmpty, storedMergeType == .errorMergePolicyType else { return }
        throw NSError(domain: NSCocoaErrorDomain, code: NSManagedObjectConstraintMergeError,
                      userInfo: [NSPersistentStoreSaveConflictsErrorKey: list])
    }
}
