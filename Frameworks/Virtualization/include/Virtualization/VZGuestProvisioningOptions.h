#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZGuestProvisioningOptions : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)validateWithError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
