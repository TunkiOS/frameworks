#pragma once
#include <os/availability.h>
#import <Virtualization/VZGraphicsDeviceConfiguration.h>

@class VZVirtioGraphicsScanoutConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZVirtioGraphicsDeviceConfiguration : VZGraphicsDeviceConfiguration
- (nonnull instancetype)init;
@property (copy) NSArray<VZVirtioGraphicsScanoutConfiguration *> * _Nonnull scanouts;
@end

#ifdef __cplusplus
}
#endif
