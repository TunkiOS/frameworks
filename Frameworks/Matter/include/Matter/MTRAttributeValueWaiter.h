#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3))
@interface MTRAttributeValueWaiter : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)cancel;
@property (readonly, nonatomic) NSUUID * _Nonnull UUID API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

#ifdef __cplusplus
}
#endif
