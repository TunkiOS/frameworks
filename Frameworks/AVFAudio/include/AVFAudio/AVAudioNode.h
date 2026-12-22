#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

#define AVAUDIONODE_HAVE_AUAUDIOUNIT 1

#import <AudioToolbox/AudioUnit.h>

@class AVAudioEngine;
@class AVAudioFormat;
@class AVAudioInputNode;
@class AVAudioMixerNode;
@class AVAudioOutputNode;
@class AVAudioPCMBuffer;
@class AVAudioTime;
@class AUAudioUnit;
/// Gets a buffer of what a node made, and the time of its first frame.
typedef void (^AVAudioNodeTapBlock)(AVAudioPCMBuffer * _Nonnull __strong, AVAudioTime * _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

/// A part of an engine, with inputs and outputs.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioNode : NSObject {
@protected
    void *_impl;
}
/// Forgets the sound before.
- (void)reset;
/// The format of an input.
- (nonnull AVAudioFormat *)inputFormatForBus:(AVAudioNodeBus)bus;
/// The format of an output.
- (nonnull AVAudioFormat *)outputFormatForBus:(AVAudioNodeBus)bus;
/// The name of an input; nil if it has none.
- (nullable NSString *)nameForInputBus:(AVAudioNodeBus)bus;
/// The name of an output; nil if it has none.
- (nullable NSString *)nameForOutputBus:(AVAudioNodeBus)bus;
/// Hands what comes out of a bus to a block as well, about so many frames at a time. A bus has one tap at most.
- (void)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)bufferSize format:(AVAudioFormat * _Nullable)format block:(nonnull AVAudioNodeTapBlock)tapBlock API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
/// The same, with an error instead of an exception.
- (BOOL)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)bufferSize format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)outError block:(nonnull AVAudioNodeTapBlock)tapBlock __attribute__((swift_private)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
/// Takes the tap of a bus away.
- (void)removeTapOnBus:(AVAudioNodeBus)bus;
/// The engine it is attached to.
@property (readonly, nonatomic, nullable) AVAudioEngine *engine;
/// How many inputs it has.
@property (readonly, nonatomic) NSUInteger numberOfInputs;
/// How many outputs it has.
@property (readonly, nonatomic) NSUInteger numberOfOutputs;
/// The time of what was rendered last; nil if the node takes no part.
@property (readonly, nonatomic, nullable) AVAudioTime *lastRenderTime;
/// The audio unit below. Nil, as there is none here.
@property (nonnull, readonly, nonatomic) AUAudioUnit *AUAudioUnit __attribute__((swift_private)) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The seconds it holds sound back.
@property (readonly, nonatomic) NSTimeInterval latency API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The seconds between its output and what is heard.
@property (readonly, nonatomic) NSTimeInterval outputPresentationLatency API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
