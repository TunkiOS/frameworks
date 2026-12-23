#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>

@class AVCaptureAudioPreviewOutputInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// An output of a session, for this: audio preview output. Nothing comes to it here.
API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos)
@interface AVCaptureAudioPreviewOutput : AVCaptureOutput {
@private
    AVCaptureAudioPreviewOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// The device it is heard on, or nil.
@property (copy, nonatomic, nullable) NSString *outputDeviceUniqueID;
/// How loud it is, from 0 to 1.
@property (nonatomic) float volume;
@end

#ifdef __cplusplus
}
#endif
