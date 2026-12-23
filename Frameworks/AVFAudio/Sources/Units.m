#import "Internal.h"
#if TARGET_OS_OSX
#import <AppKit/NSImage.h>
#else
// iOS's headers leave out the kind of the reverb, whose code the original has there too.
enum { kAudioUnitSubType_MatrixReverb = 'mrev' };
#endif

/// A unit that is built in.
typedef struct {
    OSType type, subtype;
    NSInteger kind;
    NSUInteger version;
    const char *name, *tags;
} Unit;
static const Unit Units[] = {
    {kAudioUnitType_Effect, kAudioUnitSubType_Delay, KindDelay, 0x10600, "AUDelay", "Effects,Delay"},
    {kAudioUnitType_Effect, kAudioUnitSubType_MatrixReverb, KindReverb, 0x10600, "AUMatrixReverb", "Effects,Reverb"},
    {kAudioUnitType_Effect, kAudioUnitSubType_Distortion, KindDistortion, 0x10600, "AUDistortion", "Effects,Distortion"},
    {kAudioUnitType_Effect, kAudioUnitSubType_NBandEQ, KindEqualizer, 0x10600, "AUNBandEQ", "Effects,Equalizer"},
    {kAudioUnitType_FormatConverter, kAudioUnitSubType_Varispeed, KindVarispeed, 0x10600, "AUVarispeed", "Time Effect,Pitch"},
    {kAudioUnitType_FormatConverter, kAudioUnitSubType_NewTimePitch, KindTimePitch, 0x10600, "AUNewTimePitch", "Time Effect,Pitch"},
    {kAudioUnitType_MusicDevice, kAudioUnitSubType_Sampler, KindInstrument, 0x10000, "AUSampler", "Synthesizer,Sampler"},
};
enum { UnitCount = sizeof Units / sizeof *Units };
static const Unit *FindUnit(AudioComponentDescription description) {
    if (description.componentManufacturer && description.componentManufacturer != kAudioUnitManufacturer_Apple) return NULL;
    for (int index = 0; index < UnitCount; index++) {
        if (Units[index].type == description.componentType && Units[index].subtype == description.componentSubType) return &Units[index];
    }
    return NULL;
}
static AudioComponentDescription Describe(OSType type, OSType subtype) { return (AudioComponentDescription){type, subtype, kAudioUnitManufacturer_Apple, 0, 0}; }

#pragma mark Units

@implementation AVAudioUnit {
    AudioComponentDescription _description;
    const Unit *_unit;
}
- (instancetype)initWithComponent:(AudioComponentDescription)description extra:(NSInteger)extra {
    const Unit *unit = FindUnit(description);
    if (!unit) AVFXThrow([NSString stringWithFormat:@"error %d", invalidComponentID]);
    self = [self initWithCore:AVFXMakeNode(unit->kind, extra) inputs:unit->kind == KindInstrument ? 0 : 1 outputs:1];
    if (self) {
        _description = description;
        _unit = unit;
    }
    return self;
}
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)description options:(AudioComponentInstantiationOptions)options completionHandler:(void (^)(__kindof AVAudioUnit *, NSError *))handler {
    const Unit *unit = FindUnit(description);
    AVAudioUnit *made = nil;
    NSError *error = nil;
    if (unit) {
        Class class = unit->kind == KindInstrument ? [AVAudioUnitMIDIInstrument class] : unit->type == kAudioUnitType_FormatConverter ? [AVAudioUnitTimeEffect class] : [AVAudioUnitEffect class];
        made = [[class alloc] initWithComponent:description extra:16];
    } else {
        AVFXFail(&error, invalidComponentID, nil);
    }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(made, error); });
}
/// Presets describe the inside of Apple's units, which these don't have.
- (BOOL)loadAudioUnitPresetAtURL:(NSURL *)url error:(NSError **)error { return AVFXFail(error, kAudioUnitErr_InvalidFile, @"load preset"); }
- (AudioComponentDescription)audioComponentDescription { return _description; }
- (AudioUnit)audioUnit { return NULL; }
- (AUAudioUnit *)AUAudioUnit { return nil; }
- (NSString *)name { return @(_unit->name); }
- (NSString *)manufacturerName { return @"Apple"; }
- (NSUInteger)version { return _unit->version; }
@end

/// What the classes share: whether a unit is passed by, and one of its numbers.
#define BYPASS \
- (BOOL)bypass { return [self.core value:NodeBypass] != 0; } \
- (void)setBypass:(BOOL)bypass { [self.core setValue:bypass at:NodeBypass]; }
#define NUMBER(type, getter, setter, index) \
- (type)getter { return [self.core value:index]; } \
- (void)setter:(type)value { [self.core setValue:value at:index]; }

@implementation AVAudioUnitEffect
- (instancetype)initWithAudioComponentDescription:(AudioComponentDescription)description { return [self initWithComponent:description extra:16]; }
BYPASS
@end
@implementation AVAudioUnitTimeEffect
- (instancetype)initWithAudioComponentDescription:(AudioComponentDescription)description { return [self initWithComponent:description extra:0]; }
BYPASS
@end
@implementation AVAudioUnitGenerator
- (instancetype)initWithAudioComponentDescription:(AudioComponentDescription)description { return [self initWithComponent:description extra:0]; }
BYPASS
NODE_MIXING
@end

@implementation AVAudioUnitDelay
- (instancetype)init { return [self initWithComponent:Describe(kAudioUnitType_Effect, kAudioUnitSubType_Delay) extra:0]; }
NUMBER(NSTimeInterval, delayTime, setDelayTime, NodeDelayTime)
NUMBER(float, feedback, setFeedback, NodeFeedback)
NUMBER(float, lowPassCutoff, setLowPassCutoff, NodeCutoff)
NUMBER(float, wetDryMix, setWetDryMix, NodeWetDryMix)
@end

@implementation AVAudioUnitReverb
- (instancetype)init { return [self initWithComponent:Describe(kAudioUnitType_Effect, kAudioUnitSubType_MatrixReverb) extra:0]; }
/// What comes out says where its channels are.
- (AVAudioFormat *)held:(AVAudioFormat *)format input:(BOOL)isInput {
    if (isInput || format.channelLayout || format.channelCount != 2) return format;
    return [[AVAudioFormat alloc] initWithStreamDescription:format.streamDescription channelLayout:[AVAudioChannelLayout layoutWithLayoutTag:kAudioChannelLayoutTag_Stereo]];
}
- (void)loadFactoryPreset:(AVAudioUnitReverbPreset)preset { [self.core setValue:preset at:NodePreset]; }
NUMBER(float, wetDryMix, setWetDryMix, NodeWetDryMix)
@end

@implementation AVAudioUnitDistortion
- (instancetype)init { return [self initWithComponent:Describe(kAudioUnitType_Effect, kAudioUnitSubType_Distortion) extra:0]; }
- (void)loadFactoryPreset:(AVAudioUnitDistortionPreset)preset {
    // QUIRK: a preset brings a gain and a mix of its own. Observed on macOS 27. Test: "a distortion's mix".
    static const float gains[] = {-0.9f, -0.3f, 20, 0.4f, 9.9f, 4.5f, 6.5f, 13.2f, 20, 7.2f, 7.2f, 7.2f, 18, 3.8f, 5.8f, 7.8f, 2.4f, 15.3f, 14.6f, 9.9f, 13.9f, 16.6f};
    if (preset < 0 || preset >= (NSInteger)(sizeof gains / sizeof *gains)) return;
    [self.core setValue:preset at:NodePreset];
    self.preGain = gains[preset];
    self.wetDryMix = preset == AVAudioUnitDistortionPresetDrumsBitBrush ? 44.6f : preset == AVAudioUnitDistortionPresetMultiEcho1 ? 62.2f : 100;
}
NUMBER(float, preGain, setPreGain, NodePreGain)
NUMBER(float, wetDryMix, setWetDryMix, NodeWetDryMix)
@end

@implementation AVAudioUnitEQFilterParameters {
    AVFXNode *_core;
    NSInteger _band;
}
- (instancetype)initWithCore:(AVFXNode *)core band:(NSInteger)band {
    if ((self = [super init])) {
        _core = core;
        _band = band;
    }
    return self;
}
- (AVAudioUnitEQFilterType)filterType { return [_core bandValue:BandType band:_band]; }
- (void)setFilterType:(AVAudioUnitEQFilterType)type { [_core setBandValue:type at:BandType band:_band]; }
- (float)frequency { return [_core bandValue:BandFrequency band:_band]; }
- (void)setFrequency:(float)frequency { [_core setBandValue:frequency at:BandFrequency band:_band]; }
- (float)bandwidth { return [_core bandValue:BandWidth band:_band]; }
- (void)setBandwidth:(float)bandwidth { [_core setBandValue:bandwidth at:BandWidth band:_band]; }
- (float)gain { return [_core bandValue:BandGain band:_band]; }
- (void)setGain:(float)gain { [_core setBandValue:gain at:BandGain band:_band]; }
- (BOOL)bypass { return [_core bandValue:BandBypass band:_band] != 0; }
- (void)setBypass:(BOOL)bypass { [_core setBandValue:bypass at:BandBypass band:_band]; }
@end

@implementation AVAudioUnitEQ {
    NSArray<AVAudioUnitEQFilterParameters *> *_bands;
}
- (instancetype)init { return [self initWithNumberOfBands:16]; }
- (instancetype)initWithNumberOfBands:(NSUInteger)count { return [self initWithComponent:Describe(kAudioUnitType_Effect, kAudioUnitSubType_NBandEQ) extra:count]; }
- (NSArray<AVAudioUnitEQFilterParameters *> *)bands {
    if (!_bands) {
        NSMutableArray *bands = [NSMutableArray array];
        for (NSInteger band = 0; band < self.core.bandCount; band++) [bands addObject:[[AVAudioUnitEQFilterParameters alloc] initWithCore:self.core band:band]];
        _bands = bands;
    }
    return _bands;
}
NUMBER(float, globalGain, setGlobalGain, NodeGlobalGain)
@end

@implementation AVAudioUnitVarispeed
- (instancetype)init { return [self initWithComponent:Describe(kAudioUnitType_FormatConverter, kAudioUnitSubType_Varispeed) extra:0]; }
NUMBER(float, rate, setRate, NodeRate)
@end

@implementation AVAudioUnitTimePitch
- (instancetype)init { return [self initWithComponent:Describe(kAudioUnitType_FormatConverter, kAudioUnitSubType_NewTimePitch) extra:0]; }
NUMBER(float, rate, setRate, NodeRate)
NUMBER(float, pitch, setPitch, NodePitch)
NUMBER(float, overlap, setOverlap, NodeOverlap)
@end

#pragma mark Instruments

@implementation AVAudioUnitMIDIInstrument {
    NSMutableArray *_destinations, *_taps;
}
- (instancetype)initWithComponent:(AudioComponentDescription)description extra:(NSInteger)extra {
    if ((self = [super initWithComponent:description extra:extra])) {
        _destinations = [NSMutableArray array];
        _taps = [NSMutableArray array];
    }
    return self;
}
- (instancetype)initWithAudioComponentDescription:(AudioComponentDescription)description { return [self initWithComponent:description extra:0]; }
- (NSMutableArray<AVAudioNode *> *)midiDestinations { return _destinations; }
- (NSMutableArray *)midiTaps { return _taps; }

- (void)send:(const uint8_t *)bytes count:(NSUInteger)count {
    if (!count) return;
    if (bytes[0] < 0xf0) [self.core sendMIDI:bytes[0] :count > 1 ? bytes[1] : 0 :count > 2 ? bytes[2] : 0];
    for (void (^tap)(const uint8_t *, NSUInteger) in [_taps copy]) tap(bytes, count);
    for (AVAudioNode *node in [_destinations copy]) {
        if ([node isKindOfClass:[AVAudioUnitMIDIInstrument class]]) [(AVAudioUnitMIDIInstrument *)node send:bytes count:count];
    }
}
- (void)sendMIDIEvent:(uint8_t)status data1:(uint8_t)data1 data2:(uint8_t)data2 { [self send:(uint8_t[]){status, data1, data2} count:3]; }
- (void)sendMIDIEvent:(uint8_t)status data1:(uint8_t)data1 { [self send:(uint8_t[]){status, data1} count:2]; }
- (void)startNote:(uint8_t)note withVelocity:(uint8_t)velocity onChannel:(uint8_t)channel { [self sendMIDIEvent:0x90 | (channel & 15) data1:note data2:velocity]; }
- (void)stopNote:(uint8_t)note onChannel:(uint8_t)channel { [self sendMIDIEvent:0x80 | (channel & 15) data1:note data2:0]; }
- (void)sendController:(uint8_t)controller withValue:(uint8_t)value onChannel:(uint8_t)channel { [self sendMIDIEvent:0xb0 | (channel & 15) data1:controller data2:value]; }
- (void)sendPitchBend:(uint16_t)bend onChannel:(uint8_t)channel { [self sendMIDIEvent:0xe0 | (channel & 15) data1:bend & 127 data2:bend >> 7 & 127]; }
- (void)sendPressure:(uint8_t)pressure onChannel:(uint8_t)channel { [self sendMIDIEvent:0xd0 | (channel & 15) data1:pressure]; }
- (void)sendPressureForKey:(uint8_t)key withValue:(uint8_t)value onChannel:(uint8_t)channel { [self sendMIDIEvent:0xa0 | (channel & 15) data1:key data2:value]; }
- (void)sendProgramChange:(uint8_t)program onChannel:(uint8_t)channel { [self sendMIDIEvent:0xc0 | (channel & 15) data1:program]; }
- (void)sendProgramChange:(uint8_t)program bankMSB:(uint8_t)high bankLSB:(uint8_t)low onChannel:(uint8_t)channel {
    [self sendController:0 withValue:high onChannel:channel];
    [self sendController:32 withValue:low onChannel:channel];
    [self sendProgramChange:program onChannel:channel];
}
- (void)sendMIDISysExEvent:(NSData *)data { [self send:data.bytes count:data.length]; }
/// Messages of the first version of the protocol, a word for each. Others, whose numbers are finer, are brought down to it.
- (void)sendMIDIEventList:(const MIDIEventList *)list {
    const MIDIEventPacket *packet = &list->packet[0];
    for (UInt32 index = 0; index < list->numPackets; index++, packet = MIDIEventPacketNext(packet)) {
        static const UInt32 sizes[16] = {1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4};
        for (UInt32 place = 0; place < packet->wordCount; place += sizes[packet->words[place] >> 28]) {
            UInt32 word = packet->words[place], kind = word >> 28;
            uint8_t status = word >> 16, message = status >> 4;
            if (kind == 2) {
                [self send:(uint8_t[]){status, word >> 8 & 127, word & 127} count:message == 0xc || message == 0xd ? 2 : 3];
            } else if (kind == 4 && place + 1 < packet->wordCount) {
                UInt32 value = packet->words[place + 1];
                switch (message) {
                    case 0x8: case 0x9: {
                        uint8_t velocity = value >> 25;
                        // Here no velocity is still a note, where the first version means the end of it.
                        [self sendMIDIEvent:status data1:word >> 8 & 127 data2:message == 9 && !velocity ? 1 : velocity];
                        break;
                    }
                    case 0xa: case 0xb: [self sendMIDIEvent:status data1:word >> 8 & 127 data2:value >> 25]; break;
                    case 0xc: [self sendMIDIEvent:status data1:value >> 24 & 127]; break;
                    case 0xd: [self sendMIDIEvent:status data1:value >> 25]; break;
                    case 0xe: [self sendPitchBend:value >> 18 onChannel:status & 15]; break;
                }
            }
        }
    }
}
NODE_MIXING
@end

@implementation AVAudioUnitSampler
- (instancetype)init { return [self initWithComponent:Describe(kAudioUnitType_MusicDevice, kAudioUnitSubType_Sampler) extra:0]; }
/// Banks of sounds and presets for them aren't read.
- (BOOL)loadSoundBankInstrumentAtURL:(NSURL *)url program:(uint8_t)program bankMSB:(uint8_t)high bankLSB:(uint8_t)low error:(NSError **)error {
    return AVFXFail(error, kAudioUnitErr_InvalidFile, @"load sound bank");
}
- (BOOL)loadInstrumentAtURL:(NSURL *)url error:(NSError **)error {
    NSArray *banks = @[@"sf2", @"dls", @"aupreset", @"exs"];
    if ([banks containsObject:url.pathExtension.lowercaseString]) return AVFXFail(error, kAudioUnitErr_InvalidFile, @"load instrument");
    return [self loadAudioFilesAtURLs:@[url] error:error];
}
- (BOOL)loadAudioFilesAtURLs:(NSArray<NSURL *> *)urls error:(NSError **)error {
    OSStatus status = [self.core load:urls];
    return status == noErr || AVFXFail(error, status, @"load audio files");
}
NUMBER(float, stereoPan, setStereoPan, NodeStereoPan)
NUMBER(float, overallGain, setOverallGain, NodeOverallGain)
NUMBER(float, masterGain, setMasterGain, NodeOverallGain)
NUMBER(float, globalTuning, setGlobalTuning, NodeTuning)
@end

#pragma mark Components

@interface AVAudioUnitComponent ()
- (instancetype)initWithUnit:(const Unit *)unit;
@end

@implementation AVAudioUnitComponent {
    const Unit *_unit;
}
@synthesize userTagNames = _userTags;
- (instancetype)initWithUnit:(const Unit *)unit {
    if ((self = [super init])) {
        _unit = unit;
        _userTags = @[];
    }
    return self;
}
- (NSString *)name { return @(_unit->name); }
- (NSString *)typeName {
    switch (_unit->type) {
        case kAudioUnitType_MusicDevice: return AVAudioUnitTypeMusicDevice;
        case kAudioUnitType_FormatConverter: return AVAudioUnitTypeFormatConverter;
        default: return AVAudioUnitTypeEffect;
    }
}
- (NSString *)localizedTypeName { return self.typeName; }
- (NSString *)manufacturerName { return AVAudioUnitManufacturerNameApple; }
- (NSUInteger)version { return _unit->version; }
- (NSString *)versionString { return [NSString stringWithFormat:@"%lu.%lu.%lu", _unit->version >> 16, _unit->version >> 8 & 255, _unit->version & 255]; }
- (NSURL *)componentURL { return [NSBundle bundleForClass:[AVAudioUnitComponent class]].bundleURL; }
- (NSArray<NSNumber *> *)availableArchitectures { return @[@(NSBundleExecutableArchitectureX86_64), @(NSBundleExecutableArchitectureARM64)]; }
- (BOOL)isSandboxSafe { return YES; }
- (BOOL)hasMIDIInput { return _unit->kind == KindInstrument; }
- (BOOL)hasMIDIOutput { return NO; }
- (AudioComponent)audioComponent {
    AudioComponentDescription description = self.audioComponentDescription;
    return AudioComponentFindNext(NULL, &description);
}
- (NSArray<NSString *> *)allTagNames { return [[@(_unit->tags) componentsSeparatedByString:@","] arrayByAddingObjectsFromArray:_userTags ?: @[]]; }
- (AudioComponentDescription)audioComponentDescription { return Describe(_unit->type, _unit->subtype); }
- (NSURL *)iconURL { return nil; }
#if TARGET_OS_OSX
- (NSImage *)icon { return nil; }
#endif
- (BOOL)passesAUVal { return YES; }
- (BOOL)hasCustomView { return NO; }
- (NSDictionary<NSString *, id> *)configurationDictionary { return @{}; }
- (BOOL)supportsNumberInputChannels:(NSInteger)inputs outputChannels:(NSInteger)outputs {
    if (_unit->kind == KindInstrument) return inputs <= 0 && (outputs == 1 || outputs == 2);
    return inputs == outputs && inputs > 0;
}
@end

@implementation AVAudioUnitComponentManager {
    NSArray<AVAudioUnitComponent *> *_components;
}
- (instancetype)init {
    if ((self = [super init])) {
        NSMutableArray *components = [NSMutableArray array];
        for (int index = 0; index < UnitCount; index++) [components addObject:[[AVAudioUnitComponent alloc] initWithUnit:&Units[index]]];
        _components = components;
    }
    return self;
}
+ (instancetype)sharedAudioUnitComponentManager {
    static AVAudioUnitComponentManager *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [[AVAudioUnitComponentManager alloc] init]; });
    return shared;
}
- (NSArray<NSString *> *)tagNames {
    NSMutableOrderedSet *names = [NSMutableOrderedSet orderedSet];
    for (AVAudioUnitComponent *component in _components) [names addObjectsFromArray:component.allTagNames];
    return names.array;
}
- (NSArray<NSString *> *)standardLocalizedTagNames {
    return @[@"Effects", @"Equalizer", @"Filter", @"Dynamics Processor", @"Reverb", @"Distortion", @"Delay", @"Time Effect", @"Synthesizer", @"Sampler", @"Drums",
             @"Guitar", @"Vocal", @"Bass", @"MIDI", @"Pitch", @"Panner", @"Imaging", @"Mixer", @"Format Converter", @"Output", @"Offline Effect"];
}
- (NSArray<AVAudioUnitComponent *> *)componentsMatchingPredicate:(NSPredicate *)predicate { return [_components filteredArrayUsingPredicate:predicate]; }
- (NSArray<AVAudioUnitComponent *> *)componentsPassingTest:(BOOL (^)(AVAudioUnitComponent *, BOOL *))test {
    return [_components objectsAtIndexes:[_components indexesOfObjectsPassingTest:^BOOL(AVAudioUnitComponent *component, NSUInteger index, BOOL *stop) { return test(component, stop); }]];
}
/// Zero in a description stands for anything.
- (NSArray<AVAudioUnitComponent *> *)componentsMatchingDescription:(AudioComponentDescription)wanted {
    return [self componentsPassingTest:^BOOL(AVAudioUnitComponent *component, BOOL *stop) {
        AudioComponentDescription has = component.audioComponentDescription;
        return (!wanted.componentType || wanted.componentType == has.componentType) && (!wanted.componentSubType || wanted.componentSubType == has.componentSubType)
            && (!wanted.componentManufacturer || wanted.componentManufacturer == has.componentManufacturer);
    }];
}
@end
