#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioFile.h>
#import <AVFAudio/AVAudioMixing.h>

@class AVAudioTime;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioPlayerNodeBufferOptions : NSUInteger;
typedef enum AVAudioPlayerNodeBufferOptions AVAudioPlayerNodeBufferOptions;

/// How a buffer follows those before it.
enum AVAudioPlayerNodeBufferOptions : NSUInteger {
    /// It is repeated until something else is to be played or the player stops.
    AVAudioPlayerNodeBufferLoops = 1UL << 0,
    /// It starts at once, and what was planned is dropped.
    AVAudioPlayerNodeBufferInterrupts = 1UL << 1,
    /// It starts when the buffer that is repeated gets to its end.
    AVAudioPlayerNodeBufferInterruptsAtLoop = 1UL << 2
};
enum __attribute__((enum_extensibility(open))) AVAudioPlayerNodeCompletionCallbackType : NSInteger;
typedef enum AVAudioPlayerNodeCompletionCallbackType AVAudioPlayerNodeCompletionCallbackType;

/// When a block is called for something that was played.
enum AVAudioPlayerNodeCompletionCallbackType : NSInteger {
    /// When the player no longer needs it.
    AVAudioPlayerNodeCompletionDataConsumed = 0,
    /// When the engine rendered it.
    AVAudioPlayerNodeCompletionDataRendered = 1,
    /// When it was heard.
    AVAudioPlayerNodeCompletionDataPlayedBack = 2
};
/// Called when something was played that far.
typedef void (^AVAudioPlayerNodeCompletionHandler)(AVAudioPlayerNodeCompletionCallbackType) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

/// Plays buffers and parts of files, one after the other or at a time.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioPlayerNode : AVAudioNode <AVAudioMixing>
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Plays a buffer after what is planned.
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
/// The same, with a choice of when the block is called.
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Plays a buffer at a time of the player, or after what is planned.
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(AVAudioTime * _Nullable)when options:(AVAudioPlayerNodeBufferOptions)options completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
/// The same, with a choice of when the block is called.
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(AVAudioTime * _Nullable)when options:(AVAudioPlayerNodeBufferOptions)options completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Plays a file as a whole.
- (void)scheduleFile:(nonnull AVAudioFile *)file atTime:(AVAudioTime * _Nullable)when completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
/// The same, with a choice of when the block is called.
- (void)scheduleFile:(nonnull AVAudioFile *)file atTime:(AVAudioTime * _Nullable)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Plays a part of a file.
- (void)scheduleSegment:(nonnull AVAudioFile *)file startingFrame:(AVAudioFramePosition)startFrame frameCount:(AVAudioFrameCount)numberFrames atTime:(AVAudioTime * _Nullable)when completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
/// The same, with a choice of when the block is called.
- (void)scheduleSegment:(nonnull AVAudioFile *)file startingFrame:(AVAudioFramePosition)startFrame frameCount:(AVAudioFrameCount)numberFrames atTime:(AVAudioTime * _Nullable)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Stops, drops what is planned, and sets the player's time back to 0.
- (void)stop;
/// Reads some frames ahead. Here that is done when they are planned.
- (void)prepareWithFrameCount:(AVAudioFrameCount)frameCount;
/// Starts, or goes on.
- (void)play API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
/// The same, with an error instead of an exception.
- (BOOL)playAndReturnError:(NSError * _Nullable * _Nullable)outError __attribute__((swift_name("playAudio()"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
/// Starts at a time of the engine or the device.
- (void)playAtTime:(AVAudioTime * _Nullable)when API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
/// The same, with an error instead of an exception.
- (BOOL)playAtTime:(AVAudioTime * _Nullable)when error:(NSError * _Nullable * _Nullable)outError __attribute__((swift_name("playAudio(at:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
/// Stops, and leaves what is planned.
- (void)pause;
/// The engine's time for one of the player; nil if it doesn't play.
- (AVAudioTime * _Nullable)nodeTimeForPlayerTime:(nonnull AVAudioTime *)playerTime;
/// The player's time for one of the engine; nil if it doesn't play.
- (AVAudioTime * _Nullable)playerTimeForNodeTime:(nonnull AVAudioTime *)nodeTime;
/// Whether it plays.
@property (readonly, getter=isPlaying, nonatomic) BOOL playing;
@end

#ifdef __cplusplus
}
#endif
