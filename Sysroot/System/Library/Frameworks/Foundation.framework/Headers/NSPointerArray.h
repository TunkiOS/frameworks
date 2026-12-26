/* An array that can hold null, and objects weakly. See NSPointerArray in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_POINTERARRAY_H
#define _SYSROOT_NS_POINTERARRAY_H

#include <Foundation/NSArray.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSPointerFunctions.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSPointerArray : NSObject <NSFastEnumeration, NSCopying, NSSecureCoding>

- (instancetype)initWithOptions:(NSPointerFunctionsOptions)options NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithPointerFunctions:(NSPointerFunctions *)functions NS_DESIGNATED_INITIALIZER;
+ (NSPointerArray *)pointerArrayWithOptions:(NSPointerFunctionsOptions)options;
+ (NSPointerArray *)pointerArrayWithPointerFunctions:(NSPointerFunctions *)functions;
@property (readonly, copy) NSPointerFunctions *pointerFunctions;

/* Nulls count. A larger count adds nulls at the end. */
@property NSUInteger count;
- (nullable void *)pointerAtIndex:(NSUInteger)index;
- (void)addPointer:(nullable void *)pointer;
- (void)insertPointer:(nullable void *)pointer atIndex:(NSUInteger)index;
- (void)replacePointerAtIndex:(NSUInteger)index withPointer:(nullable void *)pointer;
- (void)removePointerAtIndex:(NSUInteger)index;
/* Takes the nulls out. */
- (void)compact;

@end

/* For objects. */
@interface NSPointerArray (NSPointerArrayConveniences)
+ (NSPointerArray *)strongObjectsPointerArray;
+ (NSPointerArray *)weakObjectsPointerArray;
@property (readonly, copy) NSArray *allObjects;
@end

NS_ASSUME_NONNULL_END

#endif
