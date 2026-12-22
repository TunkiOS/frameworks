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

/// Why an engine couldn't render when it was told to.
enum API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) AVAudioEngineManualRenderingError : OSStatus {
    /// It is in the other mode, or in none.
    AVAudioEngineManualRenderingErrorInvalidMode = -80800,
    /// It is running already.
    AVAudioEngineManualRenderingErrorInitialized = -80801,
    /// It isn't running.
    AVAudioEngineManualRenderingErrorNotRunning = -80802
};
enum __attribute__((enum_extensibility(open))) AVAudioEngineManualRenderingStatus : NSInteger;
typedef enum AVAudioEngineManualRenderingStatus AVAudioEngineManualRenderingStatus;

/// How rendering went.
enum API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) AVAudioEngineManualRenderingStatus : NSInteger {
    /// It failed.
    AVAudioEngineManualRenderingStatusError = -1,
    /// The buffer is filled.
    AVAudioEngineManualRenderingStatusSuccess = 0,
    /// The program's input block had nothing.
    AVAudioEngineManualRenderingStatusInsufficientDataFromInputNode = 1,
    /// It couldn't be done now; try again.
    AVAudioEngineManualRenderingStatusCannotDoInCurrentContext = 2
};
enum __attribute__((enum_extensibility(open))) AVAudioEngineManualRenderingMode : NSInteger;
typedef enum AVAudioEngineManualRenderingMode AVAudioEngineManualRenderingMode;

/// How an engine renders without a device.
enum API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) AVAudioEngineManualRenderingMode : NSInteger {
    /// As fast as it can, for files and the like.
    AVAudioEngineManualRenderingModeOffline = 0,
    /// In time with something else, without waiting for anything.
    AVAudioEngineManualRenderingModeRealtime = 1
};
/// Renders some frames into a list of buffers.
typedef AVAudioEngineManualRenderingStatus (^AVAudioEngineManualRenderingBlock)(AVAudioFrameCount, AudioBufferList * _Nonnull, OSStatus * _Nullable) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Takes a list of MIDI events for a cable, at a time.
typedef OSStatus (^AVMIDIEventListBlock)(SInt64, UInt8, const struct MIDIEventList * _Nonnull) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));

/// Nodes that make, change and mix sound, and the connections between them.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioEngine : NSObject {
@private
    void *_impl;
}
/// Makes an engine without nodes.
- (nonnull instancetype)init;
/// Adds a node, which can then be connected.
- (void)attachNode:(nonnull AVAudioNode *)node;
/// Takes a node out, with its connections.
- (void)detachNode:(nonnull AVAudioNode *)node;
/// Connects an output of a node to an input of another. Without a format it is that of the output.
- (void)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat * _Nullable)format API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
/// The same, with an error instead of an exception.
- (BOOL)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("connectNode(_:to:fromBus:toBus:format:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
/// Connects the first output of a node to an input of another: the next free one of a mixer, else the first.
- (void)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 format:(AVAudioFormat * _Nullable)format API_DEPRECATED("No longer supported.", ios(8.0, 27.0), watchos(2.0, 27.0), macos(10.10, 27.0), tvos(9.0, 27.0));
/// The same, with an error instead of an exception.
- (BOOL)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("connectNode(_:to:format:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
/// Connects an output of a node to several inputs at once.
- (void)connect:(nonnull AVAudioNode *)sourceNode toConnectionPoints:(nonnull NSArray<AVAudioConnectionPoint *> *)destNodes fromBus:(AVAudioNodeBus)sourceBus format:(AVAudioFormat * _Nullable)format API_DEPRECATED("No longer supported.", ios(9.0, 27.0), watchos(2.0, 27.0), macos(10.11, 27.0), tvos(9.0, 27.0));
/// The same, with an error instead of an exception.
- (BOOL)connect:(nonnull AVAudioNode *)sourceNode toConnectionPoints:(nonnull NSArray<AVAudioConnectionPoint *> *)destNodes fromBus:(AVAudioNodeBus)sourceBus format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("connectNode(_:to:fromBus:format:)"))) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0));
/// Cuts the connection to an input.
- (void)disconnectNodeInput:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus;
/// Cuts the connections to all inputs of a node.
- (void)disconnectNodeInput:(nonnull AVAudioNode *)node;
/// Cuts the connections of an output.
- (void)disconnectNodeOutput:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus;
/// Cuts the connections of all outputs of a node.
- (void)disconnectNodeOutput:(nonnull AVAudioNode *)node;
/// Gets ready to start.
- (void)prepare;
/// Starts to render, for the device or on demand.
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError;
/// Stops the device, and leaves everything else as it is.
- (void)pause;
/// Makes all nodes forget the sound before, such as echoes.
- (void)reset;
/// Stops, and lets go of the device.
- (void)stop;
/// The output that an input is connected to; nil if none.
- (AVAudioConnectionPoint * _Nullable)inputConnectionPointForNode:(nonnull AVAudioNode *)node inputBus:(AVAudioNodeBus)bus API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
/// The inputs that an output is connected to.
- (nonnull NSArray<AVAudioConnectionPoint *> *)outputConnectionPointsForNode:(nonnull AVAudioNode *)node outputBus:(AVAudioNodeBus)bus API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
/// A sequence of AudioToolbox for the engine's instruments. It is kept, and not played here.
@property (nonatomic, nullable) MusicSequence musicSequence __attribute__((swift_private));
/// The device that plays, made when it is first asked for.
@property (readonly, nonatomic) AVAudioOutputNode * _Nonnull outputNode;
/// The device that records, made when it is first asked for.
@property (readonly, nonatomic) AVAudioInputNode * _Nonnull inputNode API_AVAILABLE(ios(8.0), macos(10.10), tvos(11.0), watchos(4.0));
/// A mixer connected to the output, made when it is first asked for.
@property (readonly, nonatomic) AVAudioMixerNode * _Nonnull mainMixerNode;
/// Whether the engine runs.
@property (readonly, getter=isRunning, nonatomic) BOOL running;
/// Whether the device stops when nothing plays. It is kept, and changes nothing here.
@property (getter=isAutoShutdownEnabled, nonatomic) BOOL autoShutdownEnabled API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The nodes of the engine, in no order.
@property (readonly, copy) NSSet<AVAudioNode *> * _Nonnull attachedNodes API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Leaves the device, to render on demand in a format and at most so many frames at a time.
- (BOOL)enableManualRenderingMode:(AVAudioEngineManualRenderingMode)mode format:(nonnull AVAudioFormat *)pcmFormat maximumFrameCount:(AVAudioFrameCount)maximumFrameCount error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Goes back to the device.
- (void)disableManualRenderingMode API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// Renders the next frames into a buffer.
- (AVAudioEngineManualRenderingStatus)renderOffline:(AVAudioFrameCount)numberOfFrames toBuffer:(nonnull AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((swift_error(nonnull_error)));
/// Does the same without an engine object, for a thread that can't wait.
@property (readonly, nonatomic) AVAudioEngineManualRenderingBlock _Nonnull manualRenderingBlock API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Whether the engine renders on demand.
@property (readonly, nonatomic) BOOL isInManualRenderingMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How it does.
@property (readonly, nonatomic) AVAudioEngineManualRenderingMode manualRenderingMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The format of what is rendered on demand.
@property (readonly, nonatomic) AVAudioFormat * _Nonnull manualRenderingFormat API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// The most frames that can be asked for at once.
@property (readonly, nonatomic) AVAudioFrameCount manualRenderingMaximumFrameCount API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How many frames were rendered on demand so far.
@property (readonly, nonatomic) AVAudioFramePosition manualRenderingSampleTime API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Hands the MIDI events of a node to an instrument, and to a block.
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format block:(AUMIDIOutputEventBlock _Nullable)tapBlock __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", macos(10.14, 13.0), ios(13.0, 16.0), watchos(5.0, 9.0), tvos(12.0, 16.0));
/// The same, with a block for lists of events.
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format eventListBlock:(AUMIDIEventListBlock _Nullable)tapBlock __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", macos(13.0, 27.0), ios(16.0, 27.0), watchos(9.0, 27.0), tvos(16.0, 27.0));
/// The same, with a block that gives the one for lists of events.
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format eventListProvider:(AVMIDIEventListBlock _Nullable)tapBlock API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
/// Hands the MIDI events of a node to several instruments, and to a block.
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format block:(AUMIDIOutputEventBlock _Nullable)tapBlock API_DEPRECATED("No longer supported.", macos(10.14, 13.0), ios(13.0, 16.0), watchos(5.0, 9.0), tvos(12.0, 16.0));
/// The same, with a block for lists of events.
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format eventListBlock:(AUMIDIEventListBlock _Nullable)tapBlock __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", macos(13.0, 27.0), ios(16.0, 27.0), watchos(9.0, 27.0), tvos(16.0, 27.0));
/// The same, with a block that gives the one for lists of events.
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format eventListProvider:(AVMIDIEventListBlock _Nullable)tapBlock API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
/// Cuts the MIDI connection between two nodes.
- (void)disconnectMIDI:(nonnull AVAudioNode *)sourceNode from:(nonnull AVAudioNode *)destinationNode API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
/// Cuts those between a node and some others.
- (void)disconnectMIDI:(nonnull AVAudioNode *)sourceNode fromNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
/// Cuts the MIDI connections to a node.
- (void)disconnectMIDIInput:(nonnull AVAudioNode *)node API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
/// Cuts the MIDI connections from a node.
- (void)disconnectMIDIOutput:(nonnull AVAudioNode *)node API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
@end

/// Sent when the rate or the channels of a device changed and the engine stopped.
extern NSString *const _Nonnull AVAudioEngineConfigurationChangeNotification API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
