#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>

@class AVAudioFormat;
typedef OSStatus (^AVAudioSinkNodeReceiverBlock)(const AudioTimeStamp * _Nonnull, AVAudioFrameCount, const AudioBufferList * _Nonnull) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
typedef OSStatus (^AVAudioSinkNodeReceiverBlockRealtimeSafe)(const AudioTimeStamp * _Nonnull, AVAudioFrameCount, const AudioBufferList * _Nonnull) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0))
@interface AVAudioSinkNode : AVAudioNode
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithReceiverBlock:(nonnull AVAudioSinkNodeReceiverBlock)block __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRealtimeSafeReceiverBlock:(nonnull AVAudioSinkNodeReceiverBlockRealtimeSafe)block __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
