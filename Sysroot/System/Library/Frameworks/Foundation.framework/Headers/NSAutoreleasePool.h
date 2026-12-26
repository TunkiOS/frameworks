/* A pool of objects to release later, for code without ARC. @autoreleasepool
 * does the same. See NSAutoreleasePool in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_AUTORELEASEPOOL_H
#define _SYSROOT_NS_AUTORELEASEPOOL_H

#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

NS_AUTOMATED_REFCOUNT_UNAVAILABLE FOUNDATION_EXPORT
@interface NSAutoreleasePool : NSObject
+ (void)addObject:(id)object;
- (void)addObject:(id)object;
- (void)drain;
@end

NS_ASSUME_NONNULL_END

#endif
