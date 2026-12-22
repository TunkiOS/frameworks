#pragma once
#include <os/availability.h>
#import <Virtualization/VZAudioDeviceConfiguration.h>

@class VZVirtioSoundDeviceStreamConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZVirtioSoundDeviceConfiguration : VZAudioDeviceConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (copy) NSArray<VZVirtioSoundDeviceStreamConfiguration *> * _Nonnull streams;
@end

#ifdef __cplusplus
}
#endif
