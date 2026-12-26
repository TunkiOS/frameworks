/* A place in nested arrays: an index at each level. See NSIndexPath in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_INDEXPATH_H
#define _SYSROOT_NS_INDEXPATH_H

#include <Foundation/NSObject.h>
#include <Foundation/NSRange.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("IndexPath")
@interface NSIndexPath : NSObject <NSCopying, NSSecureCoding>

+ (instancetype)indexPathWithIndex:(NSUInteger)index;
+ (instancetype)indexPathWithIndexes:(const NSUInteger[_Nullable])indexes length:(NSUInteger)length;
- (instancetype)initWithIndexes:(const NSUInteger[_Nullable])indexes length:(NSUInteger)length NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithIndex:(NSUInteger)index;

/* How many levels, and the index at one. */
@property (readonly) NSUInteger length;
- (NSUInteger)indexAtPosition:(NSUInteger)position;
- (void)getIndexes:(NSUInteger *)buffer range:(NSRange)positions;

- (NSIndexPath *)indexPathByAddingIndex:(NSUInteger)index;
- (NSIndexPath *)indexPathByRemovingLastIndex;

- (NSComparisonResult)compare:(NSIndexPath *)other;

@end

NS_ASSUME_NONNULL_END

#endif
