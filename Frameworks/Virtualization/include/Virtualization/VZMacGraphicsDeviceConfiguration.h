#pragma once
#include <os/availability.h>
#import <Virtualization/VZGraphicsDeviceConfiguration.h>

@class VZMacGraphicsDisplayConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacGraphicsDeviceConfiguration : VZGraphicsDeviceConfiguration
- (nonnull instancetype)init;
@property (copy) NSArray<VZMacGraphicsDisplayConfiguration *> * _Nonnull displays;
@end

#ifdef __cplusplus
}
#endif
