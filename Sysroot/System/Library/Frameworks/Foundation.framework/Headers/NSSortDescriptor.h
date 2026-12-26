/* What to sort by: a key, a direction and a comparison. See
 * NSSortDescriptor in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_SORTDESCRIPTOR_H
#define _SYSROOT_NS_SORTDESCRIPTOR_H

#include <Foundation/NSArray.h>
#include <Foundation/NSOrderedSet.h>
#include <Foundation/NSSet.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSSortDescriptor : NSObject <NSSecureCoding, NSCopying>

+ (instancetype)sortDescriptorWithKey:(nullable NSString *)key ascending:(BOOL)ascending;
+ (instancetype)sortDescriptorWithKey:(nullable NSString *)key ascending:(BOOL)ascending selector:(nullable SEL)selector;
+ (instancetype)sortDescriptorWithKey:(nullable NSString *)key ascending:(BOOL)ascending comparator:(NSComparator)comparator;
- (instancetype)initWithKey:(nullable NSString *)key ascending:(BOOL)ascending;
- (instancetype)initWithKey:(nullable NSString *)key ascending:(BOOL)ascending selector:(nullable SEL)selector;
- (instancetype)initWithKey:(nullable NSString *)key ascending:(BOOL)ascending comparator:(NSComparator)comparator;
- (nullable instancetype)initWithCoder:(NSCoder *)coder;

@property (nullable, readonly, copy) NSString *key;
@property (readonly) BOOL ascending;
@property (nullable, readonly) SEL selector;
@property (readonly) NSComparator comparator;

/* One that was read from an archive compares nothing until this. */
- (void)allowEvaluation;

- (NSComparisonResult)compareObject:(id)left toObject:(id)right;
@property (readonly, retain) id reversedSortDescriptor;

@end

/* The first descriptor decides, the next where it finds no difference. */
@interface NSArray<ObjectType> (NSSortDescriptorSorting)
- (NSArray<ObjectType> *)sortedArrayUsingDescriptors:(NSArray<NSSortDescriptor *> *)descriptors;
@end

@interface NSMutableArray<ObjectType> (NSSortDescriptorSorting)
- (void)sortUsingDescriptors:(NSArray<NSSortDescriptor *> *)descriptors;
@end

@interface NSSet<ObjectType> (NSSortDescriptorSorting)
- (NSArray<ObjectType> *)sortedArrayUsingDescriptors:(NSArray<NSSortDescriptor *> *)descriptors;
@end

@interface NSOrderedSet<ObjectType> (NSKeyValueSorting)
- (NSArray<ObjectType> *)sortedArrayUsingDescriptors:(NSArray<NSSortDescriptor *> *)descriptors;
@end

@interface NSMutableOrderedSet<ObjectType> (NSKeyValueSorting)
- (void)sortUsingDescriptors:(NSArray<NSSortDescriptor *> *)descriptors;
@end

NS_ASSUME_NONNULL_END

#endif
