#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioMixing.h>

@class AVAudioFormat;
typedef OSStatus (^AVAudioSourceNodeRenderBlock)(BOOL * _Nonnull, const AudioTimeStamp * _Nonnull, AVAudioFrameCount, AudioBufferList * _Nonnull) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
typedef OSStatus (^AVAudioSourceNodeRenderBlockRealtimeSafe)(BOOL * _Nonnull, const AudioTimeStamp * _Nonnull, AVAudioFrameCount, AudioBufferList * _Nonnull) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0))
@interface AVAudioSourceNode : AVAudioNode <AVAudioMixing>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRenderBlock:(nonnull AVAudioSourceNodeRenderBlock)block __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRealtimeSafeRenderBlock:(nonnull AVAudioSourceNodeRenderBlockRealtimeSafe)block __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format renderBlock:(nonnull AVAudioSourceNodeRenderBlock)block __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format realtimeSafeRenderBlock:(nonnull AVAudioSourceNodeRenderBlockRealtimeSafe)block __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
