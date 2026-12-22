#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioBuffer.h>
#import <AVFAudio/AVAudioConnectionPoint.h>
#import <AVFAudio/AVAudioIONode.h>
#import <AVFAudio/AVAudioTime.h>

#define AVAUDIOENGINE_HAVE_MUSICPLAYER 1

#import <AudioToolbox/MusicPlayer.h>

#define AVAUDIOENGINE_HAVE_AUAUDIOUNIT 1

#import <AudioToolbox/AUAudioUnit.h>

@class AVAudioFormat;
@class AVAudioNode;
@class AVAudioInputNode;
@class AVAudioOutputNode;
@class AVAudioMixerNode;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioEngineManualRenderingError : OSStatus;
typedef enum AVAudioEngineManualRenderingError AVAudioEngineManualRenderingError;

enum API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) AVAudioEngineManualRenderingError : OSStatus {
    AVAudioEngineManualRenderingErrorInvalidMode = -80800,
    AVAudioEngineManualRenderingErrorInitialized = -80801,
    AVAudioEngineManualRenderingErrorNotRunning = -80802
};
enum __attribute__((enum_extensibility(open))) AVAudioEngineManualRenderingStatus : NSInteger;
typedef enum AVAudioEngineManualRenderingStatus AVAudioEngineManualRenderingStatus;

enum API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) AVAudioEngineManualRenderingStatus : NSInteger {
    AVAudioEngineManualRenderingStatusError = -1,
    AVAudioEngineManualRenderingStatusSuccess = 0,
    AVAudioEngineManualRenderingStatusInsufficientDataFromInputNode = 1,
    AVAudioEngineManualRenderingStatusCannotDoInCurrentContext = 2
};
enum __attribute__((enum_extensibility(open))) AVAudioEngineManualRenderingMode : NSInteger;
typedef enum AVAudioEngineManualRenderingMode AVAudioEngineManualRenderingMode;

enum API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) AVAudioEngineManualRenderingMode : NSInteger {
    AVAudioEngineManualRenderingModeOffline = 0,
    AVAudioEngineManualRenderingModeRealtime = 1
};
typedef AVAudioEngineManualRenderingStatus (^AVAudioEngineManualRenderingBlock)(AVAudioFrameCount, AudioBufferList * _Nonnull, OSStatus * _Nullable) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
typedef OSStatus (^AVMIDIEventListBlock)(SInt64, UInt8, const struct MIDIEventList * _Nonnull) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioEngine : NSObject {
@private
    void *_impl;
}
- (nonnull instancetype)init;
- (void)attachNode:(nonnull AVAudioNode *)node;
- (void)detachNode:(nonnull AVAudioNode *)node;
- (void)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat * _Nullable)format API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
- (BOOL)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("connectNode(_:to:fromBus:toBus:format:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
- (void)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 format:(AVAudioFormat * _Nullable)format API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
- (BOOL)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("connectNode(_:to:format:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
- (void)connect:(nonnull AVAudioNode *)sourceNode toConnectionPoints:(nonnull NSArray<AVAudioConnectionPoint *> *)destNodes fromBus:(AVAudioNodeBus)sourceBus format:(AVAudioFormat * _Nullable)format API_DEPRECATED("No longer supported.", ios(9.0, 27.0), watchos(2.0, 27.0), macos(10.11, 27.0), tvos(9.0, 27.0));
- (BOOL)connect:(nonnull AVAudioNode *)sourceNode toConnectionPoints:(nonnull NSArray<AVAudioConnectionPoint *> *)destNodes fromBus:(AVAudioNodeBus)sourceBus format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("connectNode(_:to:fromBus:format:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
- (void)disconnectNodeInput:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus;
- (void)disconnectNodeInput:(nonnull AVAudioNode *)node;
- (void)disconnectNodeOutput:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus;
- (void)disconnectNodeOutput:(nonnull AVAudioNode *)node;
- (void)prepare;
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError;
- (void)pause;
- (void)reset;
- (void)stop;
- (AVAudioConnectionPoint * _Nullable)inputConnectionPointForNode:(nonnull AVAudioNode *)node inputBus:(AVAudioNodeBus)bus API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
- (nonnull NSArray<AVAudioConnectionPoint *> *)outputConnectionPointsForNode:(nonnull AVAudioNode *)node outputBus:(AVAudioNodeBus)bus API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
@property (nonatomic, nullable) MusicSequence musicSequence __attribute__((swift_private));
@property (readonly, nonatomic) AVAudioOutputNode * _Nonnull outputNode;
@property (readonly, nonatomic) AVAudioInputNode * _Nonnull inputNode API_AVAILABLE(ios(8.0), macos(10.10), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) AVAudioMixerNode * _Nonnull mainMixerNode;
@property (readonly, getter=isRunning, nonatomic) BOOL running;
@property (getter=isAutoShutdownEnabled, nonatomic) BOOL autoShutdownEnabled API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy) NSSet<AVAudioNode *> * _Nonnull attachedNodes API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
- (BOOL)enableManualRenderingMode:(AVAudioEngineManualRenderingMode)mode format:(nonnull AVAudioFormat *)pcmFormat maximumFrameCount:(AVAudioFrameCount)maximumFrameCount error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
- (void)disableManualRenderingMode API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
- (AVAudioEngineManualRenderingStatus)renderOffline:(AVAudioFrameCount)numberOfFrames toBuffer:(nonnull AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((swift_error(nonnull_error)));
@property (readonly, nonatomic) AVAudioEngineManualRenderingBlock _Nonnull manualRenderingBlock API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) BOOL isInManualRenderingMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) AVAudioEngineManualRenderingMode manualRenderingMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) AVAudioFormat * _Nonnull manualRenderingFormat API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) AVAudioFrameCount manualRenderingMaximumFrameCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) AVAudioFramePosition manualRenderingSampleTime API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format block:(AUMIDIOutputEventBlock _Nullable)tapBlock __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", macos(10.14, 13.0), ios(13.0, 16.0), watchos(5.0, 9.0), tvos(12.0, 16.0));
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format eventListBlock:(AUMIDIEventListBlock _Nullable)tapBlock __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", macos(13.0, 27.0), ios(16.0, 27.0), watchos(9.0, 27.0), tvos(16.0, 27.0));
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format eventListProvider:(AVMIDIEventListBlock _Nullable)tapBlock API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format block:(AUMIDIOutputEventBlock _Nullable)tapBlock API_DEPRECATED("No longer supported.", macos(10.14, 13.0), ios(13.0, 16.0), watchos(5.0, 9.0), tvos(12.0, 16.0));
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format eventListBlock:(AUMIDIEventListBlock _Nullable)tapBlock __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", macos(13.0, 27.0), ios(16.0, 27.0), watchos(9.0, 27.0), tvos(16.0, 27.0));
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format eventListProvider:(AVMIDIEventListBlock _Nullable)tapBlock API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
- (void)disconnectMIDI:(nonnull AVAudioNode *)sourceNode from:(nonnull AVAudioNode *)destinationNode API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (void)disconnectMIDI:(nonnull AVAudioNode *)sourceNode fromNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (void)disconnectMIDIInput:(nonnull AVAudioNode *)node API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (void)disconnectMIDIOutput:(nonnull AVAudioNode *)node API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
@end

extern NSString *const _Nonnull AVAudioEngineConfigurationChangeNotification API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
