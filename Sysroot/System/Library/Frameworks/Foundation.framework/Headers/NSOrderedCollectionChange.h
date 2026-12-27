/* One object inserted into or removed from an ordered collection. See
 * NSOrderedCollectionChange in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_ORDEREDCOLLECTIONCHANGE_H
#define _SYSROOT_NS_ORDEREDCOLLECTIONCHANGE_H

#include <Foundation/NSObject.h>

typedef NS_ENUM(NSInteger, NSCollectionChangeType) {
    NSCollectionChangeInsert,
    NSCollectionChangeRemove
};

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("Swift.CollectionDifference.Change")
@interface NSOrderedCollectionChange<ObjectType> : NSObject

@property (readonly, strong, nullable) ObjectType object;
@property (readonly) NSCollectionChangeType changeType;
@property (readonly) NSUInteger index;
/* For an object that moved: the index of the other change, or
 * NSNotFound. */
@property (readonly) NSUInteger associatedIndex;

- (id)init NS_UNAVAILABLE;
- (instancetype)initWithObject:(nullable ObjectType)object type:(NSCollectionChangeType)type index:(NSUInteger)index;
- (instancetype)initWithObject:(nullable ObjectType)object
                          type:(NSCollectionChangeType)type
                         index:(NSUInteger)index
               associatedIndex:(NSUInteger)associatedIndex NS_DESIGNATED_INITIALIZER;
+ (NSOrderedCollectionChange<ObjectType> *)changeWithObject:(nullable ObjectType)object
                                                       type:(NSCollectionChangeType)type
                                                      index:(NSUInteger)index;
+ (NSOrderedCollectionChange<ObjectType> *)changeWithObject:(nullable ObjectType)object
                                                       type:(NSCollectionChangeType)type
                                                      index:(NSUInteger)index
                                            associatedIndex:(NSUInteger)associatedIndex;

@end

NS_ASSUME_NONNULL_END

#endif
