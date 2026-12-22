#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRProductIdentity : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithVendorID:(nonnull NSNumber *)vendorID productID:(nonnull NSNumber *)productID;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull vendorID;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull productID;
@end

API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4))
@interface MTRProductIdentity() <NSCopying, NSSecureCoding>
@end

#ifdef __cplusplus
}
#endif
