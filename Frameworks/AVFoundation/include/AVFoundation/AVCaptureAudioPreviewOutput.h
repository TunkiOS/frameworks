#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>

@class AVCaptureAudioPreviewOutputInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos)
@interface AVCaptureAudioPreviewOutput : AVCaptureOutput {
@private
    AVCaptureAudioPreviewOutputInternal *_internal;
}
- (nonnull instancetype)init;
+ (nonnull instancetype)new;
@property (copy, nonatomic, nullable) NSString *outputDeviceUniqueID;
@property (nonatomic) float volume;
@end

#ifdef __cplusplus
}
#endif
