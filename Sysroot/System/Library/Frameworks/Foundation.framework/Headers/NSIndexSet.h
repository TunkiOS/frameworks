/* A set of positions, kept as ranges. See NSIndexSet and NSMutableIndexSet
 * in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_INDEXSET_H
#define _SYSROOT_NS_INDEXSET_H

#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("IndexSet")
@interface NSIndexSet : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

+ (instancetype)indexSet;
+ (instancetype)indexSetWithIndex:(NSUInteger)index;
+ (instancetype)indexSetWithIndexesInRange:(NSRange)range;
- (instancetype)initWithIndexesInRange:(NSRange)range NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithIndexSet:(NSIndexSet *)indexes NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithIndex:(NSUInteger)index;

/* How many, and whether some are there. */
@property (readonly) NSUInteger count;
- (NSUInteger)countOfIndexesInRange:(NSRange)range;
- (BOOL)isEqualToIndexSet:(NSIndexSet *)other;
- (BOOL)containsIndex:(NSUInteger)index;
- (BOOL)containsIndexesInRange:(NSRange)range;
- (BOOL)containsIndexes:(NSIndexSet *)other;
- (BOOL)intersectsIndexesInRange:(NSRange)range;

/* One after another; NSNotFound when there is no such index. */
@property (readonly) NSUInteger firstIndex;
@property (readonly) NSUInteger lastIndex;
- (NSUInteger)indexGreaterThanIndex:(NSUInteger)index;
- (NSUInteger)indexLessThanIndex:(NSUInteger)index;
- (NSUInteger)indexGreaterThanOrEqualToIndex:(NSUInteger)index;
- (NSUInteger)indexLessThanOrEqualToIndex:(NSUInteger)index;
- (NSUInteger)getIndexes:(NSUInteger *)buffer
                maxCount:(NSUInteger)count
            inIndexRange:(nullable NSRangePointer)range;

/* By a block, index by index or range by range. */
- (void)enumerateIndexesUsingBlock:(void(NS_NOESCAPE ^)(NSUInteger index, BOOL *stop))block;
- (void)enumerateIndexesWithOptions:(NSEnumerationOptions)options
                         usingBlock:(void(NS_NOESCAPE ^)(NSUInteger index, BOOL *stop))block;
- (void)enumerateIndexesInRange:(NSRange)range
                        options:(NSEnumerationOptions)options
                     usingBlock:(void(NS_NOESCAPE ^)(NSUInteger index, BOOL *stop))block;
- (void)enumerateRangesUsingBlock:(void(NS_NOESCAPE ^)(NSRange range, BOOL *stop))block;
- (void)enumerateRangesWithOptions:(NSEnumerationOptions)options
                        usingBlock:(void(NS_NOESCAPE ^)(NSRange range, BOOL *stop))block;
- (void)enumerateRangesInRange:(NSRange)range
                       options:(NSEnumerationOptions)options
                    usingBlock:(void(NS_NOESCAPE ^)(NSRange range, BOOL *stop))block;
- (NSUInteger)indexPassingTest:(BOOL(NS_NOESCAPE ^)(NSUInteger index, BOOL *stop))test;
- (NSIndexSet *)indexesPassingTest:(BOOL(NS_NOESCAPE ^)(NSUInteger index, BOOL *stop))test;

@end

FOUNDATION_EXPORT
@interface NSMutableIndexSet : NSIndexSet
- (void)addIndex:(NSUInteger)index;
- (void)addIndexes:(NSIndexSet *)indexes;
- (void)addIndexesInRange:(NSRange)range;
- (void)removeIndex:(NSUInteger)index;
- (void)removeIndexes:(NSIndexSet *)indexes;
- (void)removeIndexesInRange:(NSRange)range;
- (void)removeAllIndexes;
/* Moves the indexes from one on, up or down. */
- (void)shiftIndexesStartingAtIndex:(NSUInteger)index by:(NSInteger)distance;
@end

NS_ASSUME_NONNULL_END

#endif
