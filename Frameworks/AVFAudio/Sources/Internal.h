// What the Objective-C classes and the Swift behind them share. None of it is exported.
#import <AVFAudio/AVFAudio.h>
#import <AudioToolbox/AudioFormat.h>
#import <AudioToolbox/ExtendedAudioFile.h>
#import <CoreMIDI/CoreMIDI.h>

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#if TARGET_OS_IPHONE && !TARGET_OS_MACCATALYST
/// The file manager's codes, which iOS's headers leave out.
enum { eofErr = -39, fnfErr = -43, permErr = -54, invalidComponentID = -3000 };
#endif

#define HIDDEN __attribute__((visibility("hidden")))

#pragma mark Errors

/// Throws an exception as the engine's classes do for a wrong call.
HIDDEN extern void AVFXThrow(NSString *reason) __attribute__((noreturn));
#define REQUIRE(condition, text) do { if (!(condition)) AVFXThrow(@"required condition is false: " text); } while (0)
/// Fills in an error in the engine's domain. The call is what failed, for people who read the error; it may be nil. Always NO.
HIDDEN extern BOOL AVFXFail(NSError **error, OSStatus status, NSString *call);
/// Runs something that may throw, and turns the exception into an error.
HIDDEN extern BOOL AVFXTry(NSError **error, void (NS_NOESCAPE ^body)(void));

#pragma mark Swift

HIDDEN extern void AVFXCommonFormat(NSUInteger common, double rate, uint32_t channels, BOOL interleaved, AudioStreamBasicDescription *out);
HIDDEN extern NSUInteger AVFXCommonFormatOf(const AudioStreamBasicDescription *format);
HIDDEN extern void AVFXSettingsFormat(NSDictionary *settings, AudioStreamBasicDescription *out);
HIDDEN extern uint32_t AVFXLayoutChannels(uint32_t tag, uint32_t bitmap, uint32_t descriptions);
HIDDEN extern uint32_t AVFXCanonicalLayout(uint32_t tag, uint32_t bitmap);
HIDDEN extern NSString *AVFXSpeechMarkupText(NSString *markup) NS_RETURNS_RETAINED;
HIDDEN extern NSArray<NSValue *> *AVFXSpeechWords(NSString *text) NS_RETURNS_RETAINED;
HIDDEN extern NSInteger AVFXSpeechLanguage(NSString *wanted, NSArray<NSString *> *languages);

HIDDEN @interface AVFXFile : NSObject
+ (AVFXFile *)reading:(NSURL *)url common:(NSUInteger)common interleaved:(BOOL)interleaved status:(OSStatus *)status;
+ (AVFXFile *)writing:(NSURL *)url format:(AVAudioFormat *)format bitRate:(NSInteger)bitRate common:(NSUInteger)common interleaved:(BOOL)interleaved status:(OSStatus *)status;
@property (readonly) AVAudioFormat *fileFormat, *processingFormat;
@property (readonly) int64_t length;
- (void)close;
- (OSStatus)readInto:(AVAudioPCMBuffer *)buffer from:(int64_t)start frames:(uint32_t)frames;
- (OSStatus)writeFrom:(AVAudioPCMBuffer *)buffer;
@end

HIDDEN @interface AVFXConverter : NSObject
- (instancetype)initFrom:(AVAudioFormat *)input to:(AVAudioFormat *)output cookie:(NSData *)cookie bitRate:(NSInteger)bitRate;
@property (copy) NSArray<NSNumber *> *channelMap;
@property BOOL downmix;
@property (readonly) NSData *cookie;
@property (readonly) NSInteger primingFrames, maximumPacketSize, bitRate;
- (void)reset;
- (BOOL)convert:(AVAudioPCMBuffer *)buffer into:(AVAudioPCMBuffer *)other;
- (NSInteger)convertInto:(AVAudioBuffer *)buffer input:(NS_NOESCAPE AVAudioConverterInputBlock)block;
@end

/// The settings of a source for the mixers it goes to.
enum { MixVolume, MixPan, MixAlgorithm, MixSourceMode, MixInHeadMode, MixRate, MixReverb, MixObstruction, MixOcclusion, MixX, MixY, MixZ };
HIDDEN @interface AVFXMixing : NSObject
- (double)value:(NSInteger)index;
- (void)setValue:(double)value at:(NSInteger)index;
@end

/// The settings of effects, mixers, instruments and environments.
enum {
    NodeBypass, NodeDelayTime, NodeFeedback, NodeCutoff, NodeWetDryMix, NodePreGain, NodeGlobalGain, NodeRate, NodePitch, NodeOverlap,
    NodeOutputVolume, NodeStereoPan, NodeOverallGain, NodeTuning, NodePreset,
    NodeListenerX = 20, NodeListenerY, NodeListenerZ, NodeModel, NodeReference, NodeMaximum, NodeRolloff, NodeReverbEnabled, NodeReverbLevel,
};
enum { BandType, BandFrequency, BandWidth, BandGain, BandBypass };
HIDDEN @interface AVFXNode : NSObject
@property (weak) AVAudioNode *owner;
@property (readonly) AVFXMixing *mixing;
- (double)value:(NSInteger)index;
- (void)setValue:(double)value at:(NSInteger)index;
@property (readonly) NSInteger bandCount;
- (double)bandValue:(NSInteger)index band:(NSInteger)band;
- (void)setBandValue:(double)value at:(NSInteger)index band:(NSInteger)band;
- (void)getOrientation:(AVAudio3DVectorOrientation *)vectors angles:(AVAudio3DAngularOrientation *)angles;
- (void)setOrientation:(const AVAudio3DVectorOrientation *)vectors;
- (void)setAnglesWithYaw:(float)yaw pitch:(float)pitch roll:(float)roll;
- (void)reset;
- (BOOL)hasTap:(NSInteger)bus;
- (void)removeTap:(NSInteger)bus;
- (void)installTap:(NSInteger)bus frames:(uint32_t)frames format:(AVAudioFormat *)format handler:(AVAudioNodeTapBlock)handler;
@property (readonly) BOOL isPlaying;
- (void)playAt:(int64_t)time;
- (void)pause;
- (void)stop;
- (BOOL)playerTime:(int64_t)time :(int64_t *)out reversed:(BOOL)reversed;
- (void)schedule:(AVAudioPCMBuffer *)buffer format:(AVAudioFormat *)format at:(int64_t)time options:(NSUInteger)options done:(void (^)(void))done;
- (void)schedule:(AVFXFile *)file format:(AVAudioFormat *)format from:(int64_t)start frames:(uint32_t)frames at:(int64_t)time done:(void (^)(void))done;
- (void)startWithNote:(float)note velocity:(float)velocity channel:(NSInteger)channel;
- (void)stopWithNote:(float)note channel:(NSInteger)channel;
- (void)sendMIDI:(uint8_t)status :(uint8_t)data1 :(uint8_t)data2;
- (OSStatus)load:(NSArray<NSURL *> *)files;
@end
enum { KindMixer, KindPlayer, KindEnvironment, KindDelay, KindReverb, KindDistortion, KindEqualizer, KindVarispeed, KindTimePitch, KindInstrument };
HIDDEN extern AVFXNode *AVFXMakeNode(NSInteger kind, NSInteger extra) NS_RETURNS_RETAINED;
HIDDEN extern AVFXNode *AVFXMakeSourceNode(AVAudioFormat *format, AVAudioSourceNodeRenderBlock block) NS_RETURNS_RETAINED;
HIDDEN extern AVFXNode *AVFXMakeSinkNode(AVAudioSinkNodeReceiverBlock block) NS_RETURNS_RETAINED;

HIDDEN @interface AVFXEngine : NSObject
@property (readonly) AVFXNode *output, *input;
@property (readonly) uint64_t hostTime;
@property (readonly) int64_t sampleTime;
- (void)attach:(AVFXNode *)node;
- (void)detach:(AVFXNode *)node;
- (void)connect:(AVFXNode *)node bus:(NSInteger)bus to:(NSArray<AVFXNode *> *)nodes buses:(NSArray<NSNumber *> *)buses format:(AVAudioFormat *)format;
- (void)disconnectInput:(AVFXNode *)node bus:(NSInteger)bus;
- (void)disconnectOutput:(AVFXNode *)node bus:(NSInteger)bus;
- (AVAudioNode *)sourceOf:(AVFXNode *)node bus:(NSInteger)bus outputBus:(NSUInteger *)outputBus;
- (NSArray *)destinationsOf:(AVFXNode *)node bus:(NSInteger)bus;
- (BOOL)hasOutput:(AVFXNode *)node;
- (BOOL)hasInput:(AVFXNode *)node bus:(NSInteger)bus;
- (AVFXMixing *)mixingFrom:(AVFXNode *)node to:(AVFXNode *)mixer bus:(NSInteger)bus;
- (void)reset;
- (void)start:(AVAudioFormat *)format;
- (void)stop;
- (void)setInput:(AVAudioFormat *)format block:(AVAudioIONodeInputBlock)block;
- (BOOL)render:(uint32_t)frames into:(AudioBufferList *)list format:(AVAudioFormat *)format;
@property (class, readonly) AVAudioFormat *outputFormat, *inputFormat;
@end

HIDDEN @interface AVFXTrack : NSObject
@property (weak) AVMusicTrack *owner;
@property (strong) AVFXNode *instrument;
@property (copy) void (^sender)(const uint8_t *bytes, NSInteger count, uint64_t time);
@property (readonly) BOOL isTempoTrack;
@property (readonly) NSInteger resolution;
@property double length, offset, lengthInSeconds;
@property BOOL isLooping, isMuted, isSoloed;
@property NSInteger loops;
- (void)getLoop:(double *)start :(double *)length;
- (void)setLoop:(double)start :(double)length;
- (BOOL)add:(AVMusicEvent *)event at:(double)beat;
- (void)move:(double)start :(double)length by:(double)beats;
- (void)clear:(double)start :(double)length;
- (void)cut:(double)start :(double)length;
- (void)copy:(double)start :(double)length from:(AVFXTrack *)other to:(double)beat isInserted:(BOOL)isInserted;
- (void)enumerate:(double)start :(double)length :(NS_NOESCAPE AVMusicEventEnumerationBlock)body;
@end

HIDDEN @interface AVFXSequencer : NSObject
@property (readonly) NSArray<AVFXTrack *> *tracks;
@property (readonly) AVFXTrack *tempoTrack;
@property (copy) AVAudioSequencerUserCallback userCallback;
@property (copy) void (^finished)(void);
@property (readonly) NSDictionary<NSString *, id> *information;
@property (readonly) double length;
@property double position, rate;
@property (readonly) BOOL isPlaying;
- (BOOL)load:(NSData *)data channelsToTracks:(BOOL)channelsToTracks;
- (NSData *)data:(NSInteger)resolution;
- (double)seconds:(double)beats;
- (double)beats:(double)seconds;
- (void)reverse;
- (AVFXTrack *)addTrack;
- (BOOL)remove:(AVFXTrack *)track;
- (void)start:(AVFXEngine *)engine;
- (void)startAlone;
- (void)stop;
- (uint64_t)hostTime:(double)beats;
- (double)beatsWithHostTime:(uint64_t)hostTime;
@end

HIDDEN @interface AVFXSound : NSObject
+ (AVFXSound *)open:(NSURL *)url :(NSData *)data status:(OSStatus *)status;
@property (copy) void (^finished)(BOOL isWhole);
@property (readonly) AVAudioFormat *format;
@property (readonly) uint32_t fileType;
@property (readonly) BOOL isPlaying;
@property (readonly) double duration;
@property float volume, pan;
@property NSInteger loops;
@property double time;
- (void)prepare;
- (void)rest;
- (void)playAfter:(double)delay;
- (void)pause;
- (void)fade:(float)volume :(double)seconds;
- (void)setSpeed:(double)rate;
- (void)getLevels:(float *)peaks :(float *)averages count:(NSInteger)count;
@end

HIDDEN @interface AVFXRecording : NSObject
@property (class, readonly) BOOL hasDevice;
@property (copy) void (^finished)(BOOL isWhole);
@property (readonly) BOOL isRecording;
@property (readonly) double time;
- (OSStatus)prepare:(NSURL *)url :(AVAudioFormat *)format bitRate:(NSInteger)bitRate;
- (BOOL)startAfter:(double)delay for:(double)seconds;
- (void)pause;
- (void)stop;
- (void)getLevels:(float *)peaks :(float *)averages count:(NSInteger)count;
@end

#pragma mark Classes

@interface AVAudioFile ()
@property (readonly) AVFXFile *core;
@end
@interface AVAudioNode ()
- (instancetype)initWithCore:(AVFXNode *)core inputs:(NSUInteger)inputs outputs:(NSUInteger)outputs;
@property (readonly) AVFXNode *core;
@property (weak) AVAudioEngine *owningEngine;
/// Sets the format of a bus, and of any before it that isn't there yet if the node can have more.
- (void)setFormat:(AVAudioFormat *)format input:(BOOL)isInput bus:(NSUInteger)bus;
@property (readonly) BOOL canGrow;
@property (readonly) BOOL isConnected;
@end
@interface AVAudioEngine ()
@property (readonly) AVFXEngine *core;
@end
/// A node of a program for messages of MIDI, and what they go on to.
@interface AVAudioUnitMIDIInstrument ()
@property (readonly) NSMutableArray<AVAudioNode *> *midiDestinations;
@property (readonly) NSMutableArray<void (^)(const uint8_t *bytes, NSUInteger count)> *midiTaps;
- (void)send:(const uint8_t *)bytes count:(NSUInteger)count;
@end
@interface AVAudioUnit ()
- (instancetype)initWithComponent:(AudioComponentDescription)description extra:(NSInteger)extra;
@end
@interface AVAudioInputNode ()
- (instancetype)initWithEngine:(AVAudioEngine *)engine;
@end
@interface AVAudioOutputNode ()
- (instancetype)initWithEngine:(AVAudioEngine *)engine;
@end
@interface AVAudioMixingDestination ()
- (instancetype)initWithPoint:(AVAudioConnectionPoint *)point mixing:(AVFXMixing *)mixing;
@end
@interface AVAudioUnitEQFilterParameters ()
- (instancetype)initWithCore:(AVFXNode *)core band:(NSInteger)band;
@end
@interface AVAudioEnvironmentDistanceAttenuationParameters ()
- (instancetype)initWithCore:(AVFXNode *)core;
@end
@interface AVAudioEnvironmentReverbParameters ()
- (instancetype)initWithCore:(AVFXNode *)core;
@end

/// The settings of a source, for a class that conforms to AVAudioMixing.
#define MIXING(core) \
- (float)volume { return [core value:MixVolume]; } \
- (void)setVolume:(float)volume { [core setValue:volume at:MixVolume]; } \
- (float)pan { return [core value:MixPan]; } \
- (void)setPan:(float)pan { [core setValue:pan at:MixPan]; } \
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { return [core value:MixAlgorithm]; } \
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)algorithm { [core setValue:algorithm at:MixAlgorithm]; } \
- (AVAudio3DMixingSourceMode)sourceMode { return [core value:MixSourceMode]; } \
- (void)setSourceMode:(AVAudio3DMixingSourceMode)mode { [core setValue:mode at:MixSourceMode]; } \
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { return [core value:MixInHeadMode]; } \
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)mode { [core setValue:mode at:MixInHeadMode]; } \
- (float)rate { return [core value:MixRate]; } \
- (void)setRate:(float)rate { [core setValue:rate at:MixRate]; } \
- (float)reverbBlend { return [core value:MixReverb]; } \
- (void)setReverbBlend:(float)blend { [core setValue:blend at:MixReverb]; } \
- (float)obstruction { return [core value:MixObstruction]; } \
- (void)setObstruction:(float)obstruction { [core setValue:obstruction at:MixObstruction]; } \
- (float)occlusion { return [core value:MixOcclusion]; } \
- (void)setOcclusion:(float)occlusion { [core setValue:occlusion at:MixOcclusion]; } \
- (AVAudio3DPoint)position { return (AVAudio3DPoint){[core value:MixX], [core value:MixY], [core value:MixZ]}; } \
- (void)setPosition:(AVAudio3DPoint)position { \
    [core setValue:position.x at:MixX]; \
    [core setValue:position.y at:MixY]; \
    [core setValue:position.z at:MixZ]; \
}
/// The same for a node, which can also tell the settings for one mixer.
#define NODE_MIXING \
MIXING(self.core.mixing) \
- (AVAudioMixingDestination *)destinationForMixer:(AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { \
    AVFXMixing *mixing = mixer ? [self.owningEngine.core mixingFrom:self.core to:mixer.core bus:bus] : nil; \
    if (!mixing) return nil; \
    return [[AVAudioMixingDestination alloc] initWithPoint:[[AVAudioConnectionPoint alloc] initWithNode:mixer bus:bus] mixing:mixing]; \
}
