/* The one object that stands for no value in a collection. See NSNull in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_NULL_H
#define _SYSROOT_NS_NULL_H

#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSNull : NSObject <NSCopying, NSSecureCoding>
+ (NSNull *)null;
@end

NS_ASSUME_NONNULL_END

#endif
