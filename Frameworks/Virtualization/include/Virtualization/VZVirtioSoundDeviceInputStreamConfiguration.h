#pragma once
#include <os/availability.h>
#import <Virtualization/VZVirtioSoundDeviceStreamConfiguration.h>

@class VZAudioInputStreamSource;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZVirtioSoundDeviceInputStreamConfiguration : VZVirtioSoundDeviceStreamConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (strong, nullable) VZAudioInputStreamSource *source;
@end

#ifdef __cplusplus
}
#endif
