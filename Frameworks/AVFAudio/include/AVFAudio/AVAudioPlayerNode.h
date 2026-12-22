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

enum AVAudioPlayerNodeBufferOptions : NSUInteger {
    AVAudioPlayerNodeBufferLoops = 1UL << 0,
    AVAudioPlayerNodeBufferInterrupts = 1UL << 1,
    AVAudioPlayerNodeBufferInterruptsAtLoop = 1UL << 2
};
enum __attribute__((enum_extensibility(open))) AVAudioPlayerNodeCompletionCallbackType : NSInteger;
typedef enum AVAudioPlayerNodeCompletionCallbackType AVAudioPlayerNodeCompletionCallbackType;

enum AVAudioPlayerNodeCompletionCallbackType : NSInteger {
    AVAudioPlayerNodeCompletionDataConsumed = 0,
    AVAudioPlayerNodeCompletionDataRendered = 1,
    AVAudioPlayerNodeCompletionDataPlayedBack = 2
};
typedef void (^AVAudioPlayerNodeCompletionHandler)(AVAudioPlayerNodeCompletionCallbackType) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioPlayerNode : AVAudioNode <AVAudioMixing>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(AVAudioTime * _Nullable)when options:(AVAudioPlayerNodeBufferOptions)options completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(AVAudioTime * _Nullable)when options:(AVAudioPlayerNodeBufferOptions)options completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
- (void)scheduleFile:(nonnull AVAudioFile *)file atTime:(AVAudioTime * _Nullable)when completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
- (void)scheduleFile:(nonnull AVAudioFile *)file atTime:(AVAudioTime * _Nullable)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
- (void)scheduleSegment:(nonnull AVAudioFile *)file startingFrame:(AVAudioFramePosition)startFrame frameCount:(AVAudioFrameCount)numberFrames atTime:(AVAudioTime * _Nullable)when completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler;
- (void)scheduleSegment:(nonnull AVAudioFile *)file startingFrame:(AVAudioFramePosition)startFrame frameCount:(AVAudioFrameCount)numberFrames atTime:(AVAudioTime * _Nullable)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
- (void)stop;
- (void)prepareWithFrameCount:(AVAudioFrameCount)frameCount;
- (void)play API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
- (BOOL)playAndReturnError:(NSError * _Nullable * _Nullable)outError __attribute__((swift_name("playAudio()"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
- (void)playAtTime:(AVAudioTime * _Nullable)when API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
- (BOOL)playAtTime:(AVAudioTime * _Nullable)when error:(NSError * _Nullable * _Nullable)outError __attribute__((swift_name("playAudio(at:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
- (void)pause;
- (AVAudioTime * _Nullable)nodeTimeForPlayerTime:(nonnull AVAudioTime *)playerTime;
- (AVAudioTime * _Nullable)playerTimeForNodeTime:(nonnull AVAudioTime *)nodeTime;
@property (readonly, getter=isPlaying, nonatomic) BOOL playing;
@end

#ifdef __cplusplus
}
#endif
