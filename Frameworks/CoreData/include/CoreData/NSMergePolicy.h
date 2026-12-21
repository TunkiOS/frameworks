#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSError.h>
#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSMergePolicy;
@class NSManagedObject;

/// A merge policy that fails a save when it finds a conflict.
COREDATA_EXTERN id NSErrorMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that keeps the store's value for each conflicting property.
COREDATA_EXTERN id NSMergeByPropertyStoreTrumpMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that keeps the in-memory value for each conflicting property.
COREDATA_EXTERN id NSMergeByPropertyObjectTrumpMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that writes the in-memory objects over the store's whole.
COREDATA_EXTERN id NSOverwriteMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// A merge policy that drops the in-memory changes of conflicting objects.
COREDATA_EXTERN id NSRollbackMergePolicy API_AVAILABLE(macosx(10.4),ios(3.0));

/// The built-in ways of resolving save conflicts.
typedef NS_ENUM(NSUInteger, NSMergePolicyType) {
    /// Fail the save and report the conflicts.
    NSErrorMergePolicyType                      = 0x00,
    /// Keep the store's value of each conflicting property.
    NSMergeByPropertyStoreTrumpMergePolicyType	= 0x01,
    /// Keep the in-memory value of each conflicting property.
    NSMergeByPropertyObjectTrumpMergePolicyType = 0x02,
    /// Write the whole in-memory object over the store's.
    NSOverwriteMergePolicyType                  = 0x03,
    /// Discard the in-memory changes in favor of the store's.
    NSRollbackMergePolicyType                   = 0x04
};

/// One optimistic-locking conflict found at save: an object changed both in memory and in the store.
API_AVAILABLE(macosx(10.7),ios(5.0))
@interface NSMergeConflict : NSObject {
}

/// The object in conflict.
@property (readonly, retain) NSManagedObject* sourceObject;
/// The object's in-memory values.
@property (nullable, readonly, retain) NSDictionary<NSString *, id> * objectSnapshot;
/// The values the coordinator had cached for the object.
@property (nullable, readonly, retain) NSDictionary<NSString *, id> * cachedSnapshot;
/// The values currently in the store.
@property (nullable, readonly, retain) NSDictionary<NSString *, id> * persistedSnapshot;
/// The object's version in the store.
@property (readonly) NSUInteger newVersionNumber;
/// The object's version when it was last read.
@property (readonly) NSUInteger oldVersionNumber;

/// Makes a conflict record for an object with its versions and snapshots.
- (instancetype)initWithSource:(NSManagedObject*)srcObject newVersion:(NSUInteger)newvers oldVersion:(NSUInteger)oldvers cachedSnapshot:(nullable NSDictionary<NSString *, id> *)cachesnap persistedSnapshot:(nullable NSDictionary<NSString *, id>  *)persnap NS_DESIGNATED_INITIALIZER;
/// Unavailable; a conflict needs its source and versions.
- (instancetype)init NS_UNAVAILABLE;

@end

/// One uniqueness-constraint conflict found at save: objects that share values of a constrained set of properties.
API_AVAILABLE(macosx(10.11),ios(9.0))
@interface NSConstraintConflict : NSObject {
}

/// The names of the constrained properties.
@property (readonly, copy) NSArray <NSString *> *constraint;
/// The shared values of the constrained properties.
@property (readonly, copy) NSDictionary <NSString *, id> *constraintValues;
/// The object already in the store with those values, if any.
@property (nullable, readonly, retain) NSManagedObject *databaseObject;
/// The stored values of that object.
@property (nullable, readonly, retain) NSDictionary<NSString *, id> *databaseSnapshot;
/// The in-memory objects that clash.
@property (readonly, copy) NSArray <NSManagedObject *> *conflictingObjects;
/// The values of the clashing objects, in the same order.
@property (readonly, copy) NSArray <NSDictionary *> *conflictingSnapshots;

/// Makes a constraint conflict record.
- (instancetype)initWithConstraint:(NSArray<NSString *> *)contraint databaseObject:(nullable NSManagedObject*)databaseObject databaseSnapshot:(nullable NSDictionary *)databaseSnapshot conflictingObjects:(NSArray<NSManagedObject *> *)conflictingObjects conflictingSnapshots:(NSArray  *)conflictingSnapshots NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(constraint:database:databaseSnapshot:conflicting:conflictingSnapshots:));

@end

/// A strategy for resolving conflicts between in-memory changes and the store when a context saves.
API_AVAILABLE(macosx(10.7),ios(5.0))
@interface NSMergePolicy : NSObject {
}

/// The shared policy that fails on conflict.
@property (class, readonly, strong) NSMergePolicy *errorMergePolicy API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));
/// The shared policy that discards in-memory changes.
@property (class, readonly, strong) NSMergePolicy *rollbackMergePolicy API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));
/// The shared policy that writes in-memory objects over the store.
@property (class, readonly, strong) NSMergePolicy *overwriteMergePolicy API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));
/// The shared policy that prefers in-memory property values.
@property (class, readonly, strong) NSMergePolicy *mergeByPropertyObjectTrumpMergePolicy API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));
/// The shared policy that prefers stored property values.
@property (class, readonly, strong) NSMergePolicy *mergeByPropertyStoreTrumpMergePolicy API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// Which built-in strategy the policy applies.
@property (readonly) NSMergePolicyType mergeType;

/// Makes a policy applying the given strategy.
- (id)initWithMergeType:(NSMergePolicyType)ty NS_DESIGNATED_INITIALIZER;
/// Unavailable; a policy needs a merge type.
- (instancetype)init NS_UNAVAILABLE;

/// Resolves a list of merge and constraint conflicts; returns NO with an error when they cannot be resolved.
- (BOOL)resolveConflicts:(NSArray *)list error:(NSError **)error NS_SWIFT_NAME(resolve(mergeConflicts:));

/// Resolves optimistic-locking conflicts.
- (BOOL)resolveOptimisticLockingVersionConflicts:(NSArray<NSMergeConflict *> *)list error:(NSError **)error NS_SWIFT_NAME(resolve(optimisticLockingConflicts:)) API_AVAILABLE(macosx(10.11),ios(9.0));

/// Resolves uniqueness-constraint conflicts.
- (BOOL)resolveConstraintConflicts:(NSArray<NSConstraintConflict *> *)list error:(NSError **)error NS_SWIFT_NAME(resolve(constraintConflicts:)) API_AVAILABLE(macosx(10.11),ios(9.0));

@end

NS_ASSUME_NONNULL_END
