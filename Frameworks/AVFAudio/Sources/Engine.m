#import "Internal.h"

@implementation AVAudioEngine {
    NSMutableSet<AVAudioNode *> *_nodes;
    AVAudioInputNode *_inputNode;
    AVAudioOutputNode *_outputNode;
    AVAudioMixerNode *_mainMixer;
    AVAudioFormat *_manualFormat;
    AVAudioEngineManualRenderingMode _manualMode;
    AVAudioFrameCount _manualFrames;
    AVAudioEngineManualRenderingBlock _manualBlock;
    MusicSequence _sequence;
}
- (instancetype)init {
    if ((self = [super init])) {
        _core = [[AVFXEngine alloc] init];
        _nodes = [NSMutableSet set];
    }
    return self;
}
- (void)dealloc { [_core stop]; }

#pragma mark Nodes

- (void)attachNode:(AVAudioNode *)node {
    REQUIRE(node != nil, @"node != nil");
    if (node.owningEngine == self) return;
    REQUIRE(!node.owningEngine, @"node.engine == nil");
    @synchronized (_nodes) { [_nodes addObject:node]; }
    node.owningEngine = self;
    [_core attach:node.core];
}
- (void)detachNode:(AVAudioNode *)node {
    REQUIRE(node != nil, @"node != nil");
    if (node.owningEngine != self || node == _outputNode || node == _inputNode) return;
    [_core detach:node.core];
    node.owningEngine = nil;
    if (node == _mainMixer) _mainMixer = nil;
    @synchronized (_nodes) { [_nodes removeObject:node]; }
}
- (NSSet<AVAudioNode *> *)attachedNodes { @synchronized (_nodes) { return [_nodes copy]; } }

- (AVAudioOutputNode *)outputNode {
    @synchronized (self) {
        if (!_outputNode) {
            _outputNode = [[AVAudioOutputNode alloc] initWithEngine:self];
            @synchronized (_nodes) { [_nodes addObject:_outputNode]; }
        }
        return _outputNode;
    }
}
- (AVAudioInputNode *)inputNode {
    @synchronized (self) {
        if (!_inputNode) {
            _inputNode = [[AVAudioInputNode alloc] initWithEngine:self];
            [_core attach:_inputNode.core];
            @synchronized (_nodes) { [_nodes addObject:_inputNode]; }
        }
        return _inputNode;
    }
}
- (AVAudioMixerNode *)mainMixerNode {
    @synchronized (self) {
        if (!_mainMixer) {
            _mainMixer = [[AVAudioMixerNode alloc] init];
            [self attachNode:_mainMixer];
            [self connect:_mainMixer to:self.outputNode format:[self.outputNode inputFormatForBus:0]];
        }
        return _mainMixer;
    }
}

#pragma mark Connections

- (void)connect:(AVAudioNode *)node toConnectionPoints:(NSArray<AVAudioConnectionPoint *> *)points fromBus:(AVAudioNodeBus)bus format:(AVAudioFormat *)format {
    NSMutableArray<AVFXNode *> *cores = [NSMutableArray array];
    NSMutableArray<NSNumber *> *buses = [NSMutableArray array];
    REQUIRE(node.owningEngine == self, @"[_nodes containsObject: node1] && [_nodes containsObject: node2]");
    AVAudioFormat *made = format ?: [node outputFormatForBus:bus];
    (void)[node outputFormatForBus:bus];
    REQUIRE(made.sampleRate > 0 && made.channelCount > 0, @"IsFormatSampleRateAndChannelCountValid(format)");
    for (AVAudioConnectionPoint *point in points) {
        AVAudioNode *other = point.node;
        REQUIRE(other.owningEngine == self, @"[_nodes containsObject: node1] && [_nodes containsObject: node2]");
        [other setFormat:made input:YES bus:point.bus];
        [cores addObject:other.core];
        [buses addObject:@(point.bus)];
    }
    [node setFormat:made input:NO bus:bus];
    [_core connect:node.core bus:bus to:cores buses:buses format:made];
}
- (BOOL)connect:(AVAudioNode *)node toConnectionPoints:(NSArray<AVAudioConnectionPoint *> *)points fromBus:(AVAudioNodeBus)bus format:(AVAudioFormat *)format error:(NSError **)error {
    return AVFXTry(error, ^{ [self connect:node toConnectionPoints:points fromBus:bus format:format]; });
}
- (void)connect:(AVAudioNode *)from to:(AVAudioNode *)to fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat *)format {
    REQUIRE(from && to, @"[_nodes containsObject: node1] && [_nodes containsObject: node2]");
    [self connect:from toConnectionPoints:@[[[AVAudioConnectionPoint alloc] initWithNode:to bus:bus2]] fromBus:bus1 format:format];
}
- (BOOL)connect:(AVAudioNode *)from to:(AVAudioNode *)to fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat *)format error:(NSError **)error {
    return AVFXTry(error, ^{ [self connect:from to:to fromBus:bus1 toBus:bus2 format:format]; });
}
/// Goes to the first input, or to one that is free if the other node is a mixer.
- (void)connect:(AVAudioNode *)from to:(AVAudioNode *)to format:(AVAudioFormat *)format {
    BOOL isMixer = [to isKindOfClass:[AVAudioMixerNode class]] || [to isKindOfClass:[AVAudioEnvironmentNode class]];
    [self connect:from to:to fromBus:0 toBus:isMixer ? [(AVAudioMixerNode *)to nextAvailableInputBus] : 0 format:format];
}
- (BOOL)connect:(AVAudioNode *)from to:(AVAudioNode *)to format:(AVAudioFormat *)format error:(NSError **)error {
    return AVFXTry(error, ^{ [self connect:from to:to format:format]; });
}
- (void)disconnectNodeInput:(AVAudioNode *)node bus:(AVAudioNodeBus)bus { [_core disconnectInput:node.core bus:bus]; }
- (void)disconnectNodeInput:(AVAudioNode *)node { [_core disconnectInput:node.core bus:-1]; }
- (void)disconnectNodeOutput:(AVAudioNode *)node bus:(AVAudioNodeBus)bus { [_core disconnectOutput:node.core bus:bus]; }
- (void)disconnectNodeOutput:(AVAudioNode *)node { [_core disconnectOutput:node.core bus:-1]; }
- (AVAudioConnectionPoint *)inputConnectionPointForNode:(AVAudioNode *)node inputBus:(AVAudioNodeBus)bus {
    NSUInteger from = 0;
    AVAudioNode *source = [_core sourceOf:node.core bus:bus outputBus:&from];
    return source ? [[AVAudioConnectionPoint alloc] initWithNode:source bus:from] : nil;
}
- (NSArray<AVAudioConnectionPoint *> *)outputConnectionPointsForNode:(AVAudioNode *)node outputBus:(AVAudioNodeBus)bus {
    NSMutableArray *points = [NSMutableArray array];
    NSArray *found = [_core destinationsOf:node.core bus:bus];
    for (NSUInteger index = 0; index + 1 < found.count; index += 2) {
        [points addObject:[[AVAudioConnectionPoint alloc] initWithNode:found[index] bus:[found[index + 1] unsignedIntegerValue]]];
    }
    return points;
}

#pragma mark Running

- (void)prepare { REQUIRE(_inputNode || _outputNode || _manualFormat, @"inputNode != nullptr || outputNode != nullptr"); }
- (BOOL)startAndReturnError:(NSError **)error {
    if (_running) return YES;
    [self prepare];
    _running = YES;
    if (!_manualFormat) [_core start:[self.outputNode inputFormatForBus:0]];
    return YES;
}
- (void)pause {
    if (!_manualFormat) [_core stop];
    _running = NO;
}
- (void)stop { [self pause]; }
- (void)reset { [_core reset]; }
- (MusicSequence)musicSequence { return _sequence; }
- (void)setMusicSequence:(MusicSequence)sequence { _sequence = sequence; }

#pragma mark Rendering by hand

/// Gives the ends of the graph a format. What went to the output still does.
- (void)setDeviceFormats:(AVAudioFormat *)output input:(AVAudioFormat *)input {
    if (_outputNode) {
        NSUInteger bus = 0;
        AVAudioNode *source = [_core sourceOf:_outputNode.core bus:0 outputBus:&bus];
        BOOL isSame = [[_outputNode inputFormatForBus:0] isEqual:output];
        [_outputNode setFormat:output input:YES bus:0];
        [_outputNode setFormat:output input:NO bus:0];
        AVAudioFormat *standard = output.channelLayout ? [[AVAudioFormat alloc] initStandardFormatWithSampleRate:output.sampleRate channelLayout:output.channelLayout]
                                                       : [[AVAudioFormat alloc] initStandardFormatWithSampleRate:output.sampleRate channels:output.channelCount];
        if (source && !isSame) [self connect:source to:_outputNode fromBus:bus toBus:0 format:standard];
    }
    if (_inputNode && input) {
        [_inputNode setFormat:input input:YES bus:0];
        [_inputNode setFormat:input input:NO bus:0];
    }
}
- (BOOL)enableManualRenderingMode:(AVAudioEngineManualRenderingMode)mode format:(AVAudioFormat *)format maximumFrameCount:(AVAudioFrameCount)frames error:(NSError **)error {
    if (_running) return AVFXFail(error, AVAudioEngineManualRenderingErrorInitialized, nil);
    if (format.streamDescription->mFormatID != kAudioFormatLinearPCM || !frames) return AVFXFail(error, kAudio_ParamError, nil);
    _manualFormat = format;
    _manualMode = mode;
    _manualFrames = frames;
    [self setDeviceFormats:format input:format];
    (void)self.outputNode;
    return YES;
}
- (void)disableManualRenderingMode {
    if (!_manualFormat || _running) return;
    _manualFormat = nil;
    [self setDeviceFormats:AVFXEngine.outputFormat input:AVFXEngine.inputFormat ?: [[AVAudioFormat alloc] initStandardFormatWithSampleRate:0 channels:0]];
}
/// Checks what is asked for: no error, or why it can't be done.
- (OSStatus)statusForFrames:(AVAudioFrameCount)frames {
    if (!_manualFormat) return AVAudioEngineManualRenderingErrorInvalidMode;
    if (!_running) return AVAudioEngineManualRenderingErrorNotRunning;
    return frames > _manualFrames ? kAudioUnitErr_TooManyFramesToProcess : noErr;
}
- (AVAudioEngineManualRenderingStatus)renderOffline:(AVAudioFrameCount)frames toBuffer:(AVAudioPCMBuffer *)buffer error:(NSError **)error {
    OSStatus status = [self statusForFrames:frames];
    if (status == noErr && (_manualMode != AVAudioEngineManualRenderingModeOffline)) status = AVAudioEngineManualRenderingErrorInvalidMode;
    if (status == noErr && (frames > buffer.frameCapacity || ![buffer.format isEqual:_manualFormat])) status = kAudio_ParamError;
    buffer.frameLength = 0;
    if (status != noErr) {
        AVFXFail(error, status, nil);
        return AVAudioEngineManualRenderingStatusError;
    }
    buffer.frameLength = frames;
    return [_core render:frames into:buffer.mutableAudioBufferList format:_manualFormat] ? AVAudioEngineManualRenderingStatusSuccess
                                                                                       : AVAudioEngineManualRenderingStatusInsufficientDataFromInputNode;
}
- (AVAudioEngineManualRenderingBlock)manualRenderingBlock {
    if (!_manualBlock) {
        __weak AVAudioEngine *weak = self;
        _manualBlock = ^AVAudioEngineManualRenderingStatus(AVAudioFrameCount frames, AudioBufferList *list, OSStatus *failure) {
            AVAudioEngine *engine = weak;
            OSStatus status = engine ? [engine statusForFrames:frames] : AVAudioEngineManualRenderingErrorNotRunning;
            if (status == noErr) {
                const AudioStreamBasicDescription *format = engine->_manualFormat.streamDescription;
                UInt32 blocks = engine->_manualFormat.interleaved ? 1 : format->mChannelsPerFrame;
                if (list->mNumberBuffers != blocks) status = kAudio_ParamError;
                for (UInt32 index = 0; status == noErr && index < blocks; index++) {
                    if (!list->mBuffers[index].mData || list->mBuffers[index].mDataByteSize < frames * format->mBytesPerFrame) status = kAudio_ParamError;
                }
            }
            if (failure) *failure = status;
            if (status != noErr) return AVAudioEngineManualRenderingStatusError;
            return [engine->_core render:frames into:list format:engine->_manualFormat] ? AVAudioEngineManualRenderingStatusSuccess
                                                                                       : AVAudioEngineManualRenderingStatusInsufficientDataFromInputNode;
        };
    }
    return _manualBlock;
}
- (BOOL)isInManualRenderingMode { return _manualFormat != nil; }
- (AVAudioEngineManualRenderingMode)manualRenderingMode { return _manualMode; }
- (AVAudioFormat *)manualRenderingFormat { return _manualFormat ?: [[AVAudioFormat alloc] initStandardFormatWithSampleRate:0 channels:0]; }
- (AVAudioFrameCount)manualRenderingMaximumFrameCount { return _manualFormat ? _manualFrames : 0; }
- (AVAudioFramePosition)manualRenderingSampleTime { return _manualFormat ? _core.sampleTime : 0; }

#pragma mark MIDI

typedef void (^MIDITap)(const uint8_t *bytes, NSUInteger count);

/// A tap that gets the messages as packets of the newer protocol's lists.
static MIDITap ListTap(void (^block)(const MIDIEventList *list)) {
    return ^(const uint8_t *bytes, NSUInteger count) {
        if (count > 3) return;
        UInt32 word = 2u << 28 | (UInt32)bytes[0] << 16 | (count > 1 ? (UInt32)bytes[1] << 8 : 0) | (count > 2 ? bytes[2] : 0);
        MIDIEventList list;
        MIDIEventPacket *packet = MIDIEventListInit(&list, kMIDIProtocol_1_0);
        MIDIEventListAdd(&list, sizeof list, packet, 0, 1, &word);
        block(&list);
    };
}
- (void)connectMIDI:(AVAudioNode *)source to:(NSArray<AVAudioNode *> *)nodes tap:(MIDITap)tap {
    REQUIRE(source.owningEngine == self, @"[_nodes containsObject: sourceNode]");
    for (AVAudioNode *node in nodes) REQUIRE(node.owningEngine == self, @"[_nodes containsObject: destinationNode]");
    if (![source isKindOfClass:[AVAudioUnitMIDIInstrument class]]) return;
    AVAudioUnitMIDIInstrument *instrument = (AVAudioUnitMIDIInstrument *)source;
    for (AVAudioNode *node in nodes) if (node != source && ![instrument.midiDestinations containsObject:node]) [instrument.midiDestinations addObject:node];
    if (tap) [instrument.midiTaps addObject:tap];
}
- (void)connectMIDI:(AVAudioNode *)source toNodes:(NSArray<AVAudioNode *> *)nodes format:(AVAudioFormat *)format block:(AUMIDIOutputEventBlock)block {
    [self connectMIDI:source to:nodes tap:block ? ^(const uint8_t *bytes, NSUInteger count) { block(AUEventSampleTimeImmediate, 0, count, bytes); } : (MIDITap)nil];
}
- (void)connectMIDI:(AVAudioNode *)source toNodes:(NSArray<AVAudioNode *> *)nodes format:(AVAudioFormat *)format eventListBlock:(AUMIDIEventListBlock)block {
    [self connectMIDI:source to:nodes tap:block ? ListTap(^(const MIDIEventList *list) { block(AUEventSampleTimeImmediate, 0, list); }) : nil];
}
- (void)connectMIDI:(AVAudioNode *)source toNodes:(NSArray<AVAudioNode *> *)nodes format:(AVAudioFormat *)format eventListProvider:(AVMIDIEventListBlock)block {
    [self connectMIDI:source to:nodes tap:block ? ListTap(^(const MIDIEventList *list) { block(AUEventSampleTimeImmediate, 0, list); }) : nil];
}
- (void)connectMIDI:(AVAudioNode *)source to:(AVAudioNode *)node format:(AVAudioFormat *)format block:(AUMIDIOutputEventBlock)block { [self connectMIDI:source toNodes:@[node] format:format block:block]; }
- (void)connectMIDI:(AVAudioNode *)source to:(AVAudioNode *)node format:(AVAudioFormat *)format eventListBlock:(AUMIDIEventListBlock)block { [self connectMIDI:source toNodes:@[node] format:format eventListBlock:block]; }
- (void)connectMIDI:(AVAudioNode *)source to:(AVAudioNode *)node format:(AVAudioFormat *)format eventListProvider:(AVMIDIEventListBlock)block { [self connectMIDI:source toNodes:@[node] format:format eventListProvider:block]; }
- (void)disconnectMIDI:(AVAudioNode *)source fromNodes:(NSArray<AVAudioNode *> *)nodes {
    if (![source isKindOfClass:[AVAudioUnitMIDIInstrument class]]) return;
    AVAudioUnitMIDIInstrument *instrument = (AVAudioUnitMIDIInstrument *)source;
    [instrument.midiDestinations removeObjectsInArray:nodes];
    if (!instrument.midiDestinations.count) [instrument.midiTaps removeAllObjects];
}
- (void)disconnectMIDI:(AVAudioNode *)source from:(AVAudioNode *)node { [self disconnectMIDI:source fromNodes:@[node]]; }
- (void)disconnectMIDIInput:(AVAudioNode *)node { for (AVAudioNode *source in self.attachedNodes) [self disconnectMIDI:source from:node]; }
- (void)disconnectMIDIOutput:(AVAudioNode *)node {
    if ([node isKindOfClass:[AVAudioUnitMIDIInstrument class]]) [self disconnectMIDI:node fromNodes:[((AVAudioUnitMIDIInstrument *)node).midiDestinations copy]];
}
@end
