#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>

@class AVAudioFormat;
/// Gets what came in: its time, how many frames, and where they are.
typedef OSStatus (^AVAudioSinkNodeReceiverBlock)(const AudioTimeStamp * _Nonnull, AVAudioFrameCount, const AudioBufferList * _Nonnull) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// The same, for a thread that can't wait.
typedef OSStatus (^AVAudioSinkNodeReceiverBlockRealtimeSafe)(const AudioTimeStamp * _Nonnull, AVAudioFrameCount, const AudioBufferList * _Nonnull) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
extern "C" {
#endif

/// Hands the sound that comes in to a block.
API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0))
@interface AVAudioSinkNode : AVAudioNode
/// Not for use: it needs a block.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes a node for a block.
- (nonnull instancetype)initWithReceiverBlock:(nonnull AVAudioSinkNodeReceiverBlock)block __attribute__((objc_designated_initializer));
/// The same, for a block that doesn't wait for anything.
- (nonnull instancetype)initWithRealtimeSafeReceiverBlock:(nonnull AVAudioSinkNodeReceiverBlockRealtimeSafe)block __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
