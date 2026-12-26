/* A set that can hold its objects weakly. See NSHashTable in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_HASHTABLE_H
#define _SYSROOT_NS_HASHTABLE_H

#include <Foundation/NSEnumerator.h>
#include <Foundation/NSPointerFunctions.h>
#include <Foundation/NSString.h>

@class NSArray<ObjectType>, NSSet<ObjectType>;

NS_ASSUME_NONNULL_BEGIN

typedef NSUInteger NSHashTableOptions;
static const NSPointerFunctionsOptions NSHashTableStrongMemory = NSPointerFunctionsStrongMemory;
static const NSPointerFunctionsOptions NSHashTableWeakMemory = NSPointerFunctionsWeakMemory;
static const NSPointerFunctionsOptions NSHashTableCopyIn = NSPointerFunctionsCopyIn;
static const NSPointerFunctionsOptions NSHashTableObjectPointerPersonality = NSPointerFunctionsObjectPointerPersonality;

FOUNDATION_EXPORT
@interface NSHashTable<ObjectType> : NSObject <NSCopying, NSSecureCoding, NSFastEnumeration>

- (instancetype)initWithOptions:(NSPointerFunctionsOptions)options capacity:(NSUInteger)capacity NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithPointerFunctions:(NSPointerFunctions *)functions capacity:(NSUInteger)capacity NS_DESIGNATED_INITIALIZER;
+ (NSHashTable<ObjectType> *)hashTableWithOptions:(NSPointerFunctionsOptions)options;
+ (NSHashTable<ObjectType> *)weakObjectsHashTable;
@property (readonly, copy) NSPointerFunctions *pointerFunctions;

/* Weak objects that are gone are counted until they are cleared out. */
@property (readonly) NSUInteger count;
@property (readonly, copy) NSArray<ObjectType> *allObjects;
@property (readonly, copy) NSSet<ObjectType> *setRepresentation;
@property (nullable, nonatomic, readonly) ObjectType anyObject;
- (NSEnumerator<ObjectType> *)objectEnumerator;
- (nullable ObjectType)member:(nullable ObjectType)object;
- (BOOL)containsObject:(nullable ObjectType)object;

- (void)addObject:(nullable ObjectType)object;
- (void)removeObject:(nullable ObjectType)object;
- (void)removeAllObjects;

- (BOOL)isEqualToHashTable:(NSHashTable<ObjectType> *)other;
- (BOOL)intersectsHashTable:(NSHashTable<ObjectType> *)other;
- (BOOL)isSubsetOfHashTable:(NSHashTable<ObjectType> *)other;
- (void)intersectHashTable:(NSHashTable<ObjectType> *)other;
- (void)unionHashTable:(NSHashTable<ObjectType> *)other;
- (void)minusHashTable:(NSHashTable<ObjectType> *)other;

@end

NS_ASSUME_NONNULL_END

#endif
