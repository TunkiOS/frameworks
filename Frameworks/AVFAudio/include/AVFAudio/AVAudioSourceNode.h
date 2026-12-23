#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioMixing.h>

@class AVAudioFormat;
/// Makes so many frames for a time, or says that they are silent.
typedef OSStatus (^AVAudioSourceNodeRenderBlock)(BOOL * _Nonnull, const AudioTimeStamp * _Nonnull, AVAudioFrameCount, AudioBufferList * _Nonnull) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// The same, for a thread that can't wait.
typedef OSStatus (^AVAudioSourceNodeRenderBlockRealtimeSafe)(BOOL * _Nonnull, const AudioTimeStamp * _Nonnull, AVAudioFrameCount, AudioBufferList * _Nonnull) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
extern "C" {
#endif

/// Gets its sound from a block.
API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0))
@interface AVAudioSourceNode : AVAudioNode <AVAudioMixing>
/// Not for use: it needs a block.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes a node for a block that uses the format of the connection.
- (nonnull instancetype)initWithRenderBlock:(nonnull AVAudioSourceNodeRenderBlock)block __attribute__((objc_designated_initializer));
/// The same, for a block that doesn't wait for anything.
- (nonnull instancetype)initWithRealtimeSafeRenderBlock:(nonnull AVAudioSourceNodeRenderBlockRealtimeSafe)block __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// Makes a node for a block with a format of its own.
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format renderBlock:(nonnull AVAudioSourceNodeRenderBlock)block __attribute__((objc_designated_initializer));
/// The same, for a block that doesn't wait for anything.
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format realtimeSafeRenderBlock:(nonnull AVAudioSourceNodeRenderBlockRealtimeSafe)block __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
