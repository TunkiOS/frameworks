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

    @objc(objectSnapshot)
    var objectSnapshot: [String : Any]? { fatalError("not implemented") }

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
    @objc(constraint)
    var constraint: [String] { fatalError("not implemented") }

    @objc(constraintValues)
    var constraintValues: [String : Any] { fatalError("not implemented") }

    @objc(databaseObject)
    var databaseObject: NSManagedObject? { fatalError("not implemented") }

    @objc(databaseSnapshot)
    var databaseSnapshot: [String : Any]? { fatalError("not implemented") }

    @objc(conflictingObjects)
    var conflictingObjects: [NSManagedObject] { fatalError("not implemented") }

    @objc(conflictingSnapshots)
    var conflictingSnapshots: [[AnyHashable : Any]] { fatalError("not implemented") }

    @objc(initWithConstraint:databaseObject:databaseSnapshot:conflictingObjects:conflictingSnapshots:)
    init(constraint contraint: [String], database databaseObject: NSManagedObject?, databaseSnapshot: [AnyHashable : Any]?, conflicting conflictingObjects: [NSManagedObject], conflictingSnapshots: [Any]) {
        fatalError("not implemented")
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

    @objc(resolveConflicts:error:)
    func resolve(mergeConflicts list: [Any]) throws {
        fatalError("not implemented")
    }

    @objc(resolveOptimisticLockingVersionConflicts:error:)
    func resolve(optimisticLockingConflicts list: [NSMergeConflict]) throws {
        fatalError("not implemented")
    }

    @objc(resolveConstraintConflicts:error:)
    func resolve(constraintConflicts list: [NSConstraintConflict]) throws {
        fatalError("not implemented")
    }
}
