#import "Internal.h"

#pragma mark Events

/// What Swift asks an event for besides its properties.
@interface AVMusicEvent ()
- (NSData *)AVFXContents;
@property UInt32 AVFXRelease;
@end

@implementation AVMusicEvent
@synthesize AVFXRelease = _release;
- (NSData *)AVFXContents { return [NSData data]; }
@end

@implementation AVMIDINoteEvent
- (instancetype)initWithChannel:(UInt32)channel key:(UInt32)key velocity:(UInt32)velocity duration:(AVMusicTimeStamp)duration {
    if ((self = [super init])) {
        _channel = channel;
        _key = key;
        _velocity = velocity;
        _duration = duration;
    }
    return self;
}
@end

@implementation AVMIDIChannelEvent
@end

@implementation AVMIDIControlChangeEvent
- (instancetype)initWithChannel:(UInt32)channel messageType:(AVMIDIControlChangeMessageType)type value:(UInt32)value {
    if ((self = [super init])) {
        self.channel = channel;
        _messageType = type;
        _value = value;
    }
    return self;
}
@end

@implementation AVMIDIPolyPressureEvent
- (instancetype)initWithChannel:(UInt32)channel key:(UInt32)key pressure:(UInt32)pressure {
    if ((self = [super init])) {
        self.channel = channel;
        _key = key;
        _pressure = pressure;
    }
    return self;
}
@end

@implementation AVMIDIProgramChangeEvent
- (instancetype)initWithChannel:(UInt32)channel programNumber:(UInt32)number {
    if ((self = [super init])) {
        self.channel = channel;
        _programNumber = number;
    }
    return self;
}
@end

@implementation AVMIDIChannelPressureEvent
- (instancetype)initWithChannel:(UInt32)channel pressure:(UInt32)pressure {
    if ((self = [super init])) {
        self.channel = channel;
        _pressure = pressure;
    }
    return self;
}
@end

@implementation AVMIDIPitchBendEvent
- (instancetype)initWithChannel:(UInt32)channel value:(UInt32)value {
    if ((self = [super init])) {
        self.channel = channel;
        _value = value;
    }
    return self;
}
@end

@implementation AVMIDISysexEvent {
    NSData *_data;
}
- (instancetype)initWithData:(NSData *)data {
    if ((self = [super init])) _data = [data copy];
    return self;
}
- (UInt32)sizeInBytes { return (UInt32)_data.length; }
- (NSData *)AVFXContents { return _data; }
@end

@implementation AVMIDIMetaEvent {
    NSData *_data;
}
- (instancetype)initWithType:(AVMIDIMetaEventType)type data:(NSData *)data {
    if ((self = [super init])) {
        _type = type;
        _data = [data copy];
    }
    return self;
}
- (NSData *)AVFXContents { return _data; }
@end

@implementation AVMusicUserEvent {
    NSData *_data;
}
- (instancetype)initWithData:(NSData *)data {
    if ((self = [super init])) _data = [data copy];
    return self;
}
- (UInt32)sizeInBytes { return (UInt32)_data.length; }
- (NSData *)AVFXContents { return _data; }
@end

@implementation AVExtendedNoteOnEvent
- (instancetype)initWithMIDINote:(float)note velocity:(float)velocity instrumentID:(UInt32)instrument groupID:(UInt32)group duration:(AVMusicTimeStamp)duration {
    if ((self = [super init])) {
        _midiNote = note;
        _velocity = velocity;
        _instrumentID = instrument;
        _groupID = group;
        _duration = duration;
    }
    return self;
}
- (instancetype)initWithMIDINote:(float)note velocity:(float)velocity groupID:(UInt32)group duration:(AVMusicTimeStamp)duration {
    return [self initWithMIDINote:note velocity:velocity instrumentID:AVExtendedNoteOnEventDefaultInstrument groupID:group duration:duration];
}
@end

@implementation AVParameterEvent
- (instancetype)initWithParameterID:(UInt32)parameter scope:(UInt32)scope element:(UInt32)element value:(float)value {
    if ((self = [super init])) {
        _parameterID = parameter;
        _scope = scope;
        _element = element;
        _value = value;
    }
    return self;
}
@end

@implementation AVAUPresetEvent
- (instancetype)initWithScope:(UInt32)scope element:(UInt32)element dictionary:(NSDictionary *)dictionary {
    if ((self = [super init])) {
        _scope = scope;
        _element = element;
        _presetDictionary = [dictionary copy];
    }
    return self;
}
@end

@implementation AVExtendedTempoEvent
- (instancetype)initWithTempo:(double)tempo {
    if ((self = [super init])) _tempo = tempo;
    return self;
}
@end

#pragma mark Tracks

@interface AVMusicTrack ()
- (instancetype)initWithCore:(AVFXTrack *)core;
@property (readonly) AVFXTrack *core;
@end

/// The port that messages to other programs and devices leave through. It is made when a track first has such a destination.
static MIDIPortRef OutputPort(void) {
    static MIDIPortRef port;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        MIDIClientRef client = 0;
        if (MIDIClientCreate(CFSTR("AVFAudio"), NULL, NULL, &client) == noErr) MIDIOutputPortCreate(client, CFSTR("Output"), &port);
    });
    return port;
}

@implementation AVMusicTrack {
    BOOL _isAutomated;
}
- (instancetype)initWithCore:(AVFXTrack *)core {
    if ((self = [super init])) {
        _core = core;
        core.owner = self;
    }
    return self;
}
- (void)setDestinationAudioUnit:(AVAudioUnit *)unit {
    _destinationAudioUnit = unit;
    _core.instrument = unit.core;
    if (!unit) return;
    _destinationMIDIEndpoint = 0;
    _core.sender = nil;
}
- (void)setDestinationMIDIEndpoint:(MIDIEndpointRef)endpoint {
    _destinationMIDIEndpoint = endpoint;
    _core.sender = !endpoint ? nil : ^(const uint8_t *bytes, NSInteger count, uint64_t time) {
        MIDIPacketList list;
        MIDIPacket *packet = MIDIPacketListInit(&list);
        if (MIDIPacketListAdd(&list, sizeof list, packet, time, count, bytes)) MIDISend(OutputPort(), endpoint, &list);
    };
    if (!endpoint) return;
    _destinationAudioUnit = nil;
    _core.instrument = nil;
}
- (AVBeatRange)loopRange {
    AVBeatRange range;
    [_core getLoop:&range.start :&range.length];
    return range;
}
- (void)setLoopRange:(AVBeatRange)range { [_core setLoop:range.start :range.length]; }
- (BOOL)isLoopingEnabled { return _core.isLooping; }
- (void)setLoopingEnabled:(BOOL)enabled { _core.isLooping = enabled; }
- (NSInteger)numberOfLoops { return _core.loops; }
- (void)setNumberOfLoops:(NSInteger)numberOfLoops {
    REQUIRE(numberOfLoops != 0, @"numberOfLoops != 0");
    _core.loops = numberOfLoops;
}
- (AVMusicTimeStamp)offsetTime { return _core.offset; }
- (void)setOffsetTime:(AVMusicTimeStamp)offset { _core.offset = offset; }
- (BOOL)isMuted { return _core.isMuted; }
- (void)setMuted:(BOOL)muted { _core.isMuted = muted; }
- (BOOL)isSoloed { return _core.isSoloed; }
- (void)setSoloed:(BOOL)soloed { _core.isSoloed = soloed; }
- (AVMusicTimeStamp)lengthInBeats { return _core.length; }
- (void)setLengthInBeats:(AVMusicTimeStamp)length { _core.length = length; }
- (NSTimeInterval)lengthInSeconds { return _core.lengthInSeconds; }
- (void)setLengthInSeconds:(NSTimeInterval)length { _core.lengthInSeconds = length; }
// QUIRK: only the tempo track knows the resolution, any other track throws. Observed on macOS 27. Test: "the resolution of a track".
- (NSUInteger)timeResolution {
    if (!_core.isTempoTrack) AVFXThrow([NSString stringWithFormat:@"error %d", kAudio_ParamError]);
    return _core.resolution;
}

- (BOOL)usesAutomatedParameters { return _isAutomated; }
- (void)setUsesAutomatedParameters:(BOOL)uses { _isAutomated = uses; }
- (void)addEvent:(AVMusicEvent *)event atBeat:(AVMusicTimeStamp)beat {
    if (![_core add:event at:beat]) AVFXThrow([NSString stringWithFormat:@"error %d", kAudioToolboxErr_IllegalTrackDestination]);
}
- (void)moveEventsInRange:(AVBeatRange)range byAmount:(AVMusicTimeStamp)beats { [_core move:range.start :range.length by:beats]; }
- (void)clearEventsInRange:(AVBeatRange)range { [_core clear:range.start :range.length]; }
- (void)cutEventsInRange:(AVBeatRange)range { [_core cut:range.start :range.length]; }
- (void)copyEventsInRange:(AVBeatRange)range fromTrack:(AVMusicTrack *)track insertAtBeat:(AVMusicTimeStamp)beat {
    [_core copy:range.start :range.length from:track.core to:beat isInserted:YES];
}
- (void)copyAndMergeEventsInRange:(AVBeatRange)range fromTrack:(AVMusicTrack *)track mergeAtBeat:(AVMusicTimeStamp)beat {
    [_core copy:range.start :range.length from:track.core to:beat isInserted:NO];
}
- (void)enumerateEventsInRange:(AVBeatRange)range usingBlock:(AVMusicEventEnumerationBlock)block { [_core enumerate:range.start :range.length :block]; }
@end

#pragma mark Sequencers

@implementation AVAudioSequencer {
    AVFXSequencer *_core;
    AVAudioEngine *_engine;
    NSArray<AVMusicTrack *> *_tracks;
    AVMusicTrack *_tempoTrack;
    BOOL _isLoaded;
}
- (instancetype)init {
    if ((self = [super init])) {
        _core = [[AVFXSequencer alloc] init];
        [self findTracks];
    }
    return self;
}
- (instancetype)initWithAudioEngine:(AVAudioEngine *)engine {
    if ((self = [self init])) _engine = engine;
    return self;
}
- (void)dealloc { [_core stop]; }
/// Makes objects for the tracks that have none.
- (void)findTracks {
    NSMutableArray *tracks = [NSMutableArray array];
    for (AVFXTrack *track in _core.tracks) [tracks addObject:track.owner ?: [[AVMusicTrack alloc] initWithCore:track]];
    _tracks = tracks;
    _tempoTrack = _core.tempoTrack.owner ?: [[AVMusicTrack alloc] initWithCore:_core.tempoTrack];
}

- (BOOL)loadFromURL:(NSURL *)url options:(AVMusicSequenceLoadOptions)options error:(NSError **)error {
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:NULL];
    if (!data) return AVFXFail(error, fnfErr, @"load from URL");
    return [self loadFromData:data options:options error:error];
}
- (BOOL)loadFromData:(NSData *)data options:(AVMusicSequenceLoadOptions)options error:(NSError **)error {
    if (![_core load:data channelsToTracks:(options & AVMusicSequenceLoadSMF_ChannelsToTracks) != 0]) return AVFXFail(error, kAudioUnitErr_InvalidFile, @"load from data");
    _isLoaded = YES;
    [self findTracks];
    return YES;
}
- (BOOL)writeToURL:(NSURL *)url SMPTEResolution:(NSInteger)resolution replaceExisting:(BOOL)replace error:(NSError **)error {
    if (!replace && [url checkResourceIsReachableAndReturnError:NULL]) return AVFXFail(error, permErr, @"write to URL");
    return [[_core data:resolution] writeToURL:url options:NSDataWritingAtomic error:NULL] || AVFXFail(error, fnfErr, @"write to URL");
}
- (NSData *)dataWithSMPTEResolution:(NSInteger)resolution error:(NSError **)error { return [_core data:resolution]; }
- (NSTimeInterval)secondsForBeats:(AVMusicTimeStamp)beats { return [_core seconds:beats]; }
- (AVMusicTimeStamp)beatsForSeconds:(NSTimeInterval)seconds { return [_core beats:seconds]; }
- (void)reverseEvents { [_core reverse]; }
- (AVMusicTrack *)createAndAppendTrack {
    [_core addTrack];
    [self findTracks];
    return _tracks.lastObject;
}
- (BOOL)removeTrack:(AVMusicTrack *)track {
    BOOL isRemoved = track && [_core remove:track.core];
    [self findTracks];
    return isRemoved;
}
- (void)setUserCallback:(AVAudioSequencerUserCallback)callback { _core.userCallback = callback; }
- (NSArray<AVMusicTrack *> *)tracks { return _tracks; }
- (AVMusicTrack *)tempoTrack { return _tempoTrack; }
- (NSDictionary<NSString *, id> *)userInfo { return _core.information; }

- (NSTimeInterval)currentPositionInSeconds { return [_core seconds:_core.position]; }
- (void)setCurrentPositionInSeconds:(NSTimeInterval)seconds { _core.position = [_core beats:seconds]; }
- (NSTimeInterval)currentPositionInBeats { return _core.position; }
- (void)setCurrentPositionInBeats:(NSTimeInterval)beats { _core.position = beats; }
- (BOOL)isPlaying { return _core.isPlaying; }
- (float)rate { return _core.rate; }
- (void)setRate:(float)rate { _core.rate = rate; }
- (UInt64)hostTimeForBeats:(AVMusicTimeStamp)beats error:(NSError **)error {
    uint64_t time = [_core hostTime:beats];
    if (!time) AVFXFail(error, kAudioToolboxErr_InvalidPlayerState, @"host time for beats");
    return time;
}
- (AVMusicTimeStamp)beatsForHostTime:(UInt64)time error:(NSError **)error {
    double beats = [_core beatsWithHostTime:time];
    if (beats >= 0) return beats;
    AVFXFail(error, kAudioToolboxErr_InvalidPlayerState, @"beats for host time");
    return 0;
}
- (void)prepareToPlay {}
- (BOOL)startAndReturnError:(NSError **)error {
    if (!_isLoaded && _tracks.count == 0) return AVFXFail(error, kAudioToolboxErr_InvalidPlayerState, @"start");
    if (!_engine.running && !_engine.isInManualRenderingMode) return AVFXFail(error, kAudioUnitErr_NoConnection, @"start");
    [_core start:_engine.core];
    return YES;
}
- (void)stop { [_core stop]; }
@end

@implementation AVMIDIPlayer {
    AVFXSequencer *_core;
}
/// Plays with a simple instrument: a bank of sounds isn't read.
- (instancetype)initWithData:(NSData *)data soundBankURL:(NSURL *)bank error:(NSError **)error {
    if (!(self = [super init])) return nil;
    _core = [[AVFXSequencer alloc] init];
    if ([_core load:data channelsToTracks:NO]) return self;
    AVFXFail(error, kAudioUnitErr_InvalidFile, @"load from data");
    return nil;
}
- (instancetype)initWithContentsOfURL:(NSURL *)url soundBankURL:(NSURL *)bank error:(NSError **)error {
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:NULL];
    if (data) return [self initWithData:data soundBankURL:bank error:error];
    AVFXFail(error, fnfErr, @"load from URL");
    return nil;
}
- (void)dealloc { [_core stop]; }
- (void)prepareToPlay {}
- (void)play:(AVMIDIPlayerCompletionHandler)handler {
    __weak AVFXSequencer *core = _core;
    _core.finished = ^{
        [core stop];
        if (handler) handler();
    };
    [_core startAlone];
}
- (void)stop { [_core stop]; }
- (NSTimeInterval)duration { return [_core seconds:_core.length]; }
- (BOOL)isPlaying { return _core.isPlaying; }
- (float)rate { return _core.rate; }
- (void)setRate:(float)rate { _core.rate = rate; }
- (NSTimeInterval)currentPosition { return [_core seconds:_core.position]; }
- (void)setCurrentPosition:(NSTimeInterval)seconds { _core.position = [_core beats:seconds]; }
@end
