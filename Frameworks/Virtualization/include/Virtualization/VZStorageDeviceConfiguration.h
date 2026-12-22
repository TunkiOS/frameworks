#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZStorageDeviceAttachment;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZStorageDeviceConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, strong) VZStorageDeviceAttachment * _Nonnull attachment;
@end

#ifdef __cplusplus
}
#endif
