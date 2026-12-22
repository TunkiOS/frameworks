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
typedef void (^AVAudioNodeTapBlock)(AVAudioPCMBuffer * _Nonnull __strong, AVAudioTime * _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioNode : NSObject {
@protected
    void *_impl;
}
- (void)reset;
- (nonnull AVAudioFormat *)inputFormatForBus:(AVAudioNodeBus)bus;
- (nonnull AVAudioFormat *)outputFormatForBus:(AVAudioNodeBus)bus;
- (nullable NSString *)nameForInputBus:(AVAudioNodeBus)bus;
- (nullable NSString *)nameForOutputBus:(AVAudioNodeBus)bus;
- (void)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)bufferSize format:(AVAudioFormat * _Nullable)format block:(nonnull AVAudioNodeTapBlock)tapBlock API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
- (BOOL)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)bufferSize format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)outError block:(nonnull AVAudioNodeTapBlock)tapBlock __attribute__((swift_private)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
- (void)removeTapOnBus:(AVAudioNodeBus)bus;
@property (readonly, nonatomic, nullable) AVAudioEngine *engine;
@property (readonly, nonatomic) NSUInteger numberOfInputs;
@property (readonly, nonatomic) NSUInteger numberOfOutputs;
@property (readonly, nonatomic, nullable) AVAudioTime *lastRenderTime;
@property (readonly, nonatomic) AUAudioUnit *AUAudioUnit __attribute__((swift_private)) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) NSTimeInterval latency API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) NSTimeInterval outputPresentationLatency API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
