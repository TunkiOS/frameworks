/* The insertions and removals between two ordered collections. See
 * NSOrderedCollectionDifference in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_ORDEREDCOLLECTIONDIFFERENCE_H
#define _SYSROOT_NS_ORDEREDCOLLECTIONDIFFERENCE_H

#include <Foundation/NSEnumerator.h>
#include <Foundation/NSIndexSet.h>
#include <Foundation/NSOrderedCollectionChange.h>

@class NSArray<ObjectType>;

NS_ASSUME_NONNULL_BEGIN

typedef NS_OPTIONS(NSUInteger, NSOrderedCollectionDifferenceCalculationOptions) {
    NSOrderedCollectionDifferenceCalculationOmitInsertedObjects = 1UL << 0,
    NSOrderedCollectionDifferenceCalculationOmitRemovedObjects = 1UL << 1,
    NSOrderedCollectionDifferenceCalculationInferMoves = 1UL << 2
};

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("Swift.CollectionDifference")
@interface NSOrderedCollectionDifference<ObjectType> : NSObject <NSFastEnumeration>

@property (strong, readonly) NSArray<NSOrderedCollectionChange<ObjectType> *> *insertions;
@property (strong, readonly) NSArray<NSOrderedCollectionChange<ObjectType> *> *removals;
@property (assign, readonly) BOOL hasChanges;

- (instancetype)initWithChanges:(NSArray<NSOrderedCollectionChange<ObjectType> *> *)changes;
- (instancetype)initWithInsertIndexes:(NSIndexSet *)inserts
                      insertedObjects:(nullable NSArray<ObjectType> *)insertedObjects
                        removeIndexes:(NSIndexSet *)removes
                       removedObjects:(nullable NSArray<ObjectType> *)removedObjects
                    additionalChanges:(NSArray<NSOrderedCollectionChange<ObjectType> *> *)changes NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithInsertIndexes:(NSIndexSet *)inserts
                      insertedObjects:(nullable NSArray<ObjectType> *)insertedObjects
                        removeIndexes:(NSIndexSet *)removes
                       removedObjects:(nullable NSArray<ObjectType> *)removedObjects;

/* The same with each change replaced, and the changes that undo these. */
- (NSOrderedCollectionDifference<id> *)differenceByTransformingChangesWithBlock:
    (NSOrderedCollectionChange<id> *(NS_NOESCAPE ^)(NSOrderedCollectionChange<ObjectType> *change))block;
- (instancetype)inverseDifference;

@end

NS_ASSUME_NONNULL_END

#endif
