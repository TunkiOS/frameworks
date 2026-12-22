#import "Internal.h"
#import <mach/mach_time.h>

#pragma mark Nodes

@implementation AVAudioConnectionPoint {
    __weak AVAudioNode *_place;
}
- (instancetype)initWithNode:(AVAudioNode *)node bus:(AVAudioNodeBus)bus {
    if ((self = [super init])) {
        _place = node;
        _bus = bus;
    }
    return self;
}
- (AVAudioNode *)node { return _place; }
- (AVAudioNodeBus)bus { return _bus; }
@end

@implementation AVAudioNode {
    NSMutableArray<AVAudioFormat *> *_inputs, *_outputs;
}
- (instancetype)init { return [self initWithCore:nil inputs:0 outputs:0]; }
- (instancetype)initWithCore:(AVFXNode *)core inputs:(NSUInteger)inputs outputs:(NSUInteger)outputs {
    if (!(self = [super init])) return nil;
    _core = core;
    core.owner = self;
    _inputs = [NSMutableArray array];
    _outputs = [NSMutableArray array];
    AVAudioFormat *standard = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100 channels:2];
    while (_inputs.count < inputs) [_inputs addObject:[self held:standard input:YES]];
    while (_outputs.count < outputs) [_outputs addObject:[self held:standard input:NO]];
    return self;
}
/// The format as a bus of the node keeps it.
- (AVAudioFormat *)held:(AVAudioFormat *)format input:(BOOL)isInput { return format; }
- (BOOL)canGrow { return NO; }
- (void)setFormat:(AVAudioFormat *)format input:(BOOL)isInput bus:(NSUInteger)bus {
    NSMutableArray<AVAudioFormat *> *formats = isInput ? _inputs : _outputs;
    if (isInput && self.canGrow && bus < 1 << 16) while (formats.count <= bus) [formats addObject:formats[0]];
    (void)formats[bus];
    formats[bus] = [self held:format input:isInput];
}
- (AVAudioFormat *)inputFormatForBus:(AVAudioNodeBus)bus { return _inputs[bus]; }
- (AVAudioFormat *)outputFormatForBus:(AVAudioNodeBus)bus { return _outputs[bus]; }
- (NSString *)nameForInputBus:(AVAudioNodeBus)bus { return nil; }
- (NSString *)nameForOutputBus:(AVAudioNodeBus)bus { return nil; }
- (NSUInteger)numberOfInputs { return _inputs.count; }
- (NSUInteger)numberOfOutputs { return _outputs.count; }
- (AVAudioEngine *)engine { return self.owningEngine; }
- (BOOL)isConnected { return [self.owningEngine.core hasOutput:_core] || self == (id)self.owningEngine.outputNode; }
- (void)reset { [_core reset]; }

- (void)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)size format:(AVAudioFormat *)format block:(AVAudioNodeTapBlock)block {
    AVAudioFormat *made = _outputs[bus];
    REQUIRE(![_core hasTap:bus], @"nullptr == Tap()");
    REQUIRE(!format || format.sampleRate == made.sampleRate, @"format.sampleRate == outputFormat.sampleRate");
    [_core installTap:bus frames:size format:format ?: made handler:block];
}
- (BOOL)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)size format:(AVAudioFormat *)format error:(NSError **)error block:(AVAudioNodeTapBlock)block {
    return AVFXTry(error, ^{ [self installTapOnBus:bus bufferSize:size format:format block:block]; });
}
- (void)removeTapOnBus:(AVAudioNodeBus)bus { [_core removeTap:bus]; }

- (AVAudioTime *)lastRenderTime {
    AVAudioEngine *engine = self.owningEngine;
    REQUIRE(engine, @"_engine != nil");
    if (!self.isConnected && ![engine.core hasInput:_core bus:0]) return nil;
    uint64_t host = engine.core.hostTime;
    int64_t time = engine.core.sampleTime;
    double rate = self.renderRate;
    if (!time) return [AVAudioTime timeWithAudioTimeStamp:&(AudioTimeStamp){0} sampleRate:rate];
    return host && !engine.isInManualRenderingMode ? [AVAudioTime timeWithHostTime:host sampleTime:time atRate:rate] : [AVAudioTime timeWithSampleTime:time atRate:rate];
}
/// The rate that the engine's time counts in.
- (double)renderRate { return [self.owningEngine.outputNode inputFormatForBus:0].sampleRate; }
- (AUAudioUnit *)AUAudioUnit { return nil; }
- (NSTimeInterval)latency { return 0; }
- (NSTimeInterval)outputPresentationLatency { return 0; }
@end

#pragma mark Mixing

@implementation AVAudioMixingDestination {
    AVAudioConnectionPoint *_point;
    AVFXMixing *_mixing;
}
- (instancetype)initWithPoint:(AVAudioConnectionPoint *)point mixing:(AVFXMixing *)mixing {
    if ((self = [super init])) {
        _point = point;
        _mixing = mixing;
    }
    return self;
}
- (AVAudioConnectionPoint *)connectionPoint { return _point; }
MIXING(_mixing)
- (AVAudioMixingDestination *)destinationForMixer:(AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { return mixer == _point.node && bus == _point.bus ? self : nil; }
@end

static AVAudioNodeBus NextInput(AVAudioNode *node) {
    AVAudioNodeBus bus = 0;
    while ([node.owningEngine.core hasInput:node.core bus:bus]) bus++;
    return bus;
}

@implementation AVAudioMixerNode
- (instancetype)init { return [self initWithCore:AVFXMakeNode(KindMixer, 0) inputs:8 outputs:1]; }
- (BOOL)canGrow { return YES; }
/// A mixer says where its channels are.
- (AVAudioFormat *)held:(AVAudioFormat *)format input:(BOOL)isInput {
    if (format.channelLayout || format.channelCount < 1 || format.channelCount > 2) return format;
    AudioChannelLayoutTag tag = format.channelCount == 1 ? kAudioChannelLayoutTag_Mono : kAudioChannelLayoutTag_Stereo;
    return [[AVAudioFormat alloc] initWithStreamDescription:format.streamDescription channelLayout:[AVAudioChannelLayout layoutWithLayoutTag:tag]];
}
- (float)outputVolume { return [self.core value:NodeOutputVolume]; }
- (void)setOutputVolume:(float)volume { [self.core setValue:volume at:NodeOutputVolume]; }
- (AVAudioNodeBus)nextAvailableInputBus { return NextInput(self); }
NODE_MIXING
@end

@implementation AVAudioEnvironmentDistanceAttenuationParameters {
    AVFXNode *_core;
}
- (instancetype)initWithCore:(AVFXNode *)core {
    if ((self = [super init])) _core = core;
    return self;
}
- (AVAudioEnvironmentDistanceAttenuationModel)distanceAttenuationModel { return [_core value:NodeModel]; }
- (void)setDistanceAttenuationModel:(AVAudioEnvironmentDistanceAttenuationModel)model { [_core setValue:model at:NodeModel]; }
- (float)referenceDistance { return [_core value:NodeReference]; }
- (void)setReferenceDistance:(float)distance { [_core setValue:distance at:NodeReference]; }
- (float)maximumDistance { return [_core value:NodeMaximum]; }
- (void)setMaximumDistance:(float)distance { [_core setValue:distance at:NodeMaximum]; }
- (float)rolloffFactor { return [_core value:NodeRolloff]; }
- (void)setRolloffFactor:(float)factor { [_core setValue:factor at:NodeRolloff]; }
@end

@implementation AVAudioEnvironmentReverbParameters {
    AVFXNode *_core;
    AVAudioUnitEQFilterParameters *_filter;
}
- (instancetype)initWithCore:(AVFXNode *)core {
    if ((self = [super init])) {
        _core = core;
        _filter = [[AVAudioUnitEQFilterParameters alloc] initWithCore:core band:0];
    }
    return self;
}
- (BOOL)enable { return [_core value:NodeReverbEnabled] != 0; }
- (void)setEnable:(BOOL)enable { [_core setValue:enable at:NodeReverbEnabled]; }
- (float)level { return [_core value:NodeReverbLevel]; }
- (void)setLevel:(float)level { [_core setValue:level at:NodeReverbLevel]; }
- (AVAudioUnitEQFilterParameters *)filterParameters { return _filter; }
- (void)loadFactoryReverbPreset:(AVAudioUnitReverbPreset)preset { [_core setValue:preset at:NodePreset]; }
@end

@implementation AVAudioEnvironmentNode {
    AVAudioEnvironmentDistanceAttenuationParameters *_distance;
    AVAudioEnvironmentReverbParameters *_reverb;
}
- (instancetype)init {
    AVFXNode *core = AVFXMakeNode(KindEnvironment, 0);
    if ((self = [self initWithCore:core inputs:32 outputs:1])) {
        _distance = [[AVAudioEnvironmentDistanceAttenuationParameters alloc] initWithCore:core];
        _reverb = [[AVAudioEnvironmentReverbParameters alloc] initWithCore:core];
    }
    return self;
}
- (float)outputVolume { return [self.core value:NodeOutputVolume]; }
- (void)setOutputVolume:(float)volume { [self.core setValue:volume at:NodeOutputVolume]; }
- (AVAudioNodeBus)nextAvailableInputBus { return NextInput(self); }
- (AVAudio3DPoint)listenerPosition { return (AVAudio3DPoint){[self.core value:NodeListenerX], [self.core value:NodeListenerY], [self.core value:NodeListenerZ]}; }
- (void)setListenerPosition:(AVAudio3DPoint)position {
    [self.core setValue:position.x at:NodeListenerX];
    [self.core setValue:position.y at:NodeListenerY];
    [self.core setValue:position.z at:NodeListenerZ];
}
- (AVAudio3DVectorOrientation)listenerVectorOrientation {
    AVAudio3DVectorOrientation vectors = {0};
    AVAudio3DAngularOrientation angles;
    [self.core getOrientation:&vectors angles:&angles];
    return vectors;
}
- (void)setListenerVectorOrientation:(AVAudio3DVectorOrientation)orientation { [self.core setOrientation:&orientation]; }
- (AVAudio3DAngularOrientation)listenerAngularOrientation {
    AVAudio3DVectorOrientation vectors;
    AVAudio3DAngularOrientation angles = {0};
    [self.core getOrientation:&vectors angles:&angles];
    return angles;
}
- (void)setListenerAngularOrientation:(AVAudio3DAngularOrientation)angles { [self.core setAnglesWithYaw:angles.yaw pitch:angles.pitch roll:angles.roll]; }
- (AVAudioEnvironmentDistanceAttenuationParameters *)distanceAttenuationParameters { return _distance; }
- (AVAudioEnvironmentReverbParameters *)reverbParameters { return _reverb; }
- (NSArray<NSNumber *> *)applicableRenderingAlgorithms {
    return @[@(AVAudio3DMixingRenderingAlgorithmEqualPowerPanning), @(AVAudio3DMixingRenderingAlgorithmSphericalHead), @(AVAudio3DMixingRenderingAlgorithmHRTF),
             @(AVAudio3DMixingRenderingAlgorithmHRTFHQ), @(AVAudio3DMixingRenderingAlgorithmSoundField), @(AVAudio3DMixingRenderingAlgorithmAuto)];
}
NODE_MIXING
@end

#pragma mark Devices

@implementation AVAudioIONode {
@protected
    BOOL _processesVoice;
}
- (NSTimeInterval)presentationLatency { return 0; }
- (AudioUnit)audioUnit { return NULL; }
- (BOOL)isVoiceProcessingEnabled { return NO; }
/// Nothing here can cancel echoes, so it can only be turned off.
- (BOOL)setVoiceProcessingEnabled:(BOOL)enabled error:(NSError **)error { return !enabled || AVFXFail(error, kAudioUnitErr_InvalidProperty, @"voice processing"); }
@end

@implementation AVAudioInputNode
- (instancetype)initWithEngine:(AVAudioEngine *)engine {
    if (!(self = [self initWithCore:engine.core.input inputs:1 outputs:1])) return nil;
    self.owningEngine = engine;
    // Without a device there is no rate and there are no channels.
    AVAudioFormat *format = engine.isInManualRenderingMode ? engine.manualRenderingFormat : AVFXEngine.inputFormat;
    if (!format) format = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:0 channels:0];
    [self setFormat:format input:YES bus:0];
    [self setFormat:format input:NO bus:0];
    return self;
}
- (BOOL)setManualRenderingInputPCMFormat:(AVAudioFormat *)format inputBlock:(AVAudioIONodeInputBlock)block {
    AVAudioEngine *engine = self.owningEngine;
    if (!engine.isInManualRenderingMode || engine.running || format.streamDescription->mFormatID != kAudioFormatLinearPCM) return NO;
    [engine.core setInput:format block:block];
    [self setFormat:format input:YES bus:0];
    return YES;
}
- (BOOL)setRealtimeSafeManualRenderingInputPCMFormat:(AVAudioFormat *)format inputBlock:(AVAudioIONodeInputBlockRealtimeSafe)block {
    return [self setManualRenderingInputPCMFormat:format inputBlock:block];
}
- (BOOL)setMutedSpeechActivityEventListener:(void (^)(AVAudioVoiceProcessingSpeechActivityEvent))listener { return listener == nil; }
NODE_MIXING
@end

@implementation AVAudioOutputNode
- (instancetype)initWithEngine:(AVAudioEngine *)engine {
    if (!(self = [self initWithCore:engine.core.output inputs:1 outputs:1])) return nil;
    self.owningEngine = engine;
    AVAudioFormat *format = engine.isInManualRenderingMode ? engine.manualRenderingFormat : AVFXEngine.outputFormat;
    [self setFormat:format input:YES bus:0];
    [self setFormat:format input:NO bus:0];
    _intendedSpatialExperience = [[NSClassFromString(@"CAAutomaticSpatialAudio") alloc] init];
    return self;
}
@end

#pragma mark Sources

@implementation AVAudioSourceNode
- (instancetype)initWithBlock:(AVAudioSourceNodeRenderBlock)block format:(AVAudioFormat *)format {
    if ((self = [self initWithCore:AVFXMakeSourceNode(format, block) inputs:1 outputs:1]) && format) [self setFormat:format input:YES bus:0];
    return self;
}
/// What the block makes comes in through no bus, though its format can be asked for as that of one.
- (NSUInteger)numberOfInputs { return 0; }
- (instancetype)initWithRenderBlock:(AVAudioSourceNodeRenderBlock)block { return [self initWithBlock:block format:nil]; }
- (instancetype)initWithRealtimeSafeRenderBlock:(AVAudioSourceNodeRenderBlockRealtimeSafe)block { return [self initWithBlock:block format:nil]; }
- (instancetype)initWithFormat:(AVAudioFormat *)format renderBlock:(AVAudioSourceNodeRenderBlock)block { return [self initWithBlock:block format:format]; }
- (instancetype)initWithFormat:(AVAudioFormat *)format realtimeSafeRenderBlock:(AVAudioSourceNodeRenderBlockRealtimeSafe)block { return [self initWithBlock:block format:format]; }
NODE_MIXING
@end

@implementation AVAudioSinkNode
- (instancetype)initWithReceiverBlock:(AVAudioSinkNodeReceiverBlock)block { return [self initWithCore:AVFXMakeSinkNode(block) inputs:1 outputs:0]; }
- (instancetype)initWithRealtimeSafeReceiverBlock:(AVAudioSinkNodeReceiverBlockRealtimeSafe)block { return [self initWithReceiverBlock:block]; }
@end

@implementation AVAudioPlayerNode
- (instancetype)init { return [self initWithCore:AVFXMakeNode(KindPlayer, 0) inputs:0 outputs:1]; }

/// A time in frames of the player, or below zero for none. A host time counts from when the engine last rendered.
- (int64_t)frames:(AVAudioTime *)time ofPlayer:(BOOL)isPlayer {
    if (!time) return -1;
    double rate = isPlayer ? [self outputFormatForBus:0].sampleRate : self.renderRate;
    if (time.sampleTimeValid) return MAX(0, (int64_t)llround(time.sampleTime * rate / (time.sampleRate > 0 ? time.sampleRate : rate)));
    if (!time.hostTimeValid) return -1;
    AVFXEngine *engine = self.owningEngine.core;
    uint64_t host = engine.hostTime ?: mach_absolute_time();
    double seconds = [AVAudioTime secondsForHostTime:time.hostTime] - [AVAudioTime secondsForHostTime:host];
    int64_t now = engine.sampleTime;
    if (isPlayer && ![self.core playerTime:now :&now reversed:NO]) now = 0;
    return MAX(0, now + (int64_t)llround(seconds * rate));
}
- (void)check:(AVAudioFormat *)format { REQUIRE([self outputFormatForBus:0].channelCount == format.channelCount, @"_outputFormat.channelCount == buffer.format.channelCount"); }

- (void)scheduleBuffer:(AVAudioPCMBuffer *)buffer completionHandler:(AVAudioNodeCompletionHandler)handler { [self scheduleBuffer:buffer atTime:nil options:0 completionHandler:handler]; }
- (void)scheduleBuffer:(AVAudioPCMBuffer *)buffer completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)type completionHandler:(AVAudioPlayerNodeCompletionHandler)handler {
    [self scheduleBuffer:buffer atTime:nil options:0 completionCallbackType:type completionHandler:handler];
}
- (void)scheduleBuffer:(AVAudioPCMBuffer *)buffer atTime:(AVAudioTime *)when options:(AVAudioPlayerNodeBufferOptions)options completionHandler:(AVAudioNodeCompletionHandler)handler {
    [self check:buffer.format];
    [self.core schedule:buffer format:[self outputFormatForBus:0] at:[self frames:when ofPlayer:YES] options:options done:handler];
}
- (void)scheduleBuffer:(AVAudioPCMBuffer *)buffer atTime:(AVAudioTime *)when options:(AVAudioPlayerNodeBufferOptions)options completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)type completionHandler:(AVAudioPlayerNodeCompletionHandler)handler {
    [self scheduleBuffer:buffer atTime:when options:options completionHandler:handler ? ^{ handler(type); } : (AVAudioNodeCompletionHandler)nil];
}
- (void)scheduleFile:(AVAudioFile *)file atTime:(AVAudioTime *)when completionHandler:(AVAudioNodeCompletionHandler)handler {
    // A file plays from where it stands.
    AVAudioFramePosition start = file.framePosition;
    [self scheduleSegment:file startingFrame:start frameCount:(AVAudioFrameCount)MIN(MAX(file.length - start, 0), UINT32_MAX) atTime:when completionHandler:handler];
}
- (void)scheduleFile:(AVAudioFile *)file atTime:(AVAudioTime *)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)type completionHandler:(AVAudioPlayerNodeCompletionHandler)handler {
    [self scheduleFile:file atTime:when completionHandler:handler ? ^{ handler(type); } : (AVAudioNodeCompletionHandler)nil];
}
- (void)scheduleSegment:(AVAudioFile *)file startingFrame:(AVAudioFramePosition)start frameCount:(AVAudioFrameCount)count atTime:(AVAudioTime *)when completionHandler:(AVAudioNodeCompletionHandler)handler {
    REQUIRE(file.core, @"file != nil");
    [self check:file.processingFormat];
    [self.core schedule:file.core format:[self outputFormatForBus:0] from:start frames:count at:[self frames:when ofPlayer:YES] done:handler];
}
- (void)scheduleSegment:(AVAudioFile *)file startingFrame:(AVAudioFramePosition)start frameCount:(AVAudioFrameCount)count atTime:(AVAudioTime *)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)type completionHandler:(AVAudioPlayerNodeCompletionHandler)handler {
    [self scheduleSegment:file startingFrame:start frameCount:count atTime:when completionHandler:handler ? ^{ handler(type); } : (AVAudioNodeCompletionHandler)nil];
}
- (void)stop { [self.core stop]; }
- (void)prepareWithFrameCount:(AVAudioFrameCount)count {}
- (void)play { [self playAtTime:nil]; }
- (void)playAtTime:(AVAudioTime *)when {
    REQUIRE(self.owningEngine, @"_engine != nil");
    if (!self.isConnected) AVFXThrow(@"player started when in a disconnected state");
    REQUIRE(self.owningEngine.running, @"_engine->IsRunning()");
    [self.core playAt:[self frames:when ofPlayer:NO]];
}
- (BOOL)playAndReturnError:(NSError **)error { return [self playAtTime:nil error:error]; }
- (BOOL)playAtTime:(AVAudioTime *)when error:(NSError **)error { return AVFXTry(error, ^{ [self playAtTime:when]; }); }
- (void)pause { [self.core pause]; }
- (BOOL)isPlaying { return self.core.isPlaying; }

- (AVAudioTime *)convert:(AVAudioTime *)time reversed:(BOOL)reversed {
    int64_t frames = [self frames:time ofPlayer:reversed], found;
    double rate = reversed ? self.renderRate : [self outputFormatForBus:0].sampleRate;
    if (frames < 0 || !self.owningEngine || ![self.core playerTime:frames :&found reversed:reversed]) return nil;
    return time.hostTimeValid ? [AVAudioTime timeWithHostTime:time.hostTime sampleTime:found atRate:rate] : [AVAudioTime timeWithSampleTime:found atRate:rate];
}
- (AVAudioTime *)nodeTimeForPlayerTime:(AVAudioTime *)time { return [self convert:time reversed:YES]; }
- (AVAudioTime *)playerTimeForNodeTime:(AVAudioTime *)time { return [self convert:time reversed:NO]; }
NODE_MIXING
@end
