#import "Internal.h"
#if TARGET_OS_IPHONE

// The session of a program. Here a program has its devices for itself: nothing interrupts it, it interrupts nothing, and any category plays
// through the one loudspeaker there is. So the settings are kept for the program to read, and the route follows the category.

HIDDEN @interface AVFXDevices : NSObject
@property (class, readonly) double outputRate, inputRate;
@property (class, readonly) NSInteger outputChannels, inputChannels;
@end

#pragma mark Routes

@implementation AVAudioSessionChannelDescription
- (instancetype)initWithName:(NSString *)name port:(NSString *)port number:(NSUInteger)number label:(AudioChannelLabel)label {
    if ((self = [super init])) {
        _channelName = [name copy];
        _owningPortUID = [port copy];
        _channelNumber = number;
        _channelLabel = label;
    }
    return self;
}
@end

@implementation AVAudioSessionDataSourceDescription
- (BOOL)setPreferredPolarPattern:(AVAudioSessionPolarPattern)pattern error:(NSError **)error { return AVFXFail(error, kAudio_ParamError, @"polar pattern"); }
@end

@implementation AVAudioSessionPortExtensionBluetoothMicrophone
@end

@implementation AVAudioSessionPortDescription
- (instancetype)initWithType:(AVAudioSessionPort)type name:(NSString *)name channels:(NSInteger)count {
    if ((self = [super init])) {
        _portType = [type copy];
        _portName = [name copy];
        _UID = [name copy];
        NSMutableArray *channels = [NSMutableArray array];
        for (NSInteger index = 0; index < count; index++) {
            // One channel is mono. Of more, the first two are left and right.
            AudioChannelLabel label = count == 1 ? kAudioChannelLabel_Mono : index < 2 ? kAudioChannelLabel_Left + (AudioChannelLabel)index : kAudioChannelLabel_Unknown;
            NSString *title = [NSString stringWithFormat:@"%@ %ld", name, (long)index + 1];
            [channels addObject:[[AVAudioSessionChannelDescription alloc] initWithName:title port:_UID number:(NSUInteger)index + 1 label:label]];
        }
        _channels = channels;
    }
    return self;
}
- (BOOL)isEqual:(id)other { return [other isKindOfClass:AVAudioSessionPortDescription.class] && [_UID isEqual:[other UID]] && [_portType isEqual:[other portType]]; }
- (NSUInteger)hash { return _UID.hash; }
- (AVAudioSessionPortExtensionBluetoothMicrophone *)bluetoothMicrophoneExtension { return nil; }
/// No port has sources to choose from.
- (BOOL)setPreferredDataSource:(AVAudioSessionDataSourceDescription *)source error:(NSError **)error {
    return source ? AVFXFail(error, kAudio_ParamError, @"data source") : YES;
}
@end

@implementation AVAudioSessionRouteDescription
- (instancetype)initWithInputs:(NSArray *)inputs outputs:(NSArray *)outputs {
    if ((self = [super init])) {
        _inputs = [inputs copy];
        _outputs = [outputs copy];
    }
    return self;
}
@end

#pragma mark What iOS 27 tells of interruptions. There are none.

@implementation AVAudioSessionInterruptionContext
@end

@implementation AVAudioSessionDeactivationContext
@end

@implementation AVAudioSessionResumptionContext
@end

#pragma mark The session

/// An error with a code the session has names for. Always NO.
static BOOL Refuse(NSError **error, NSString *domain, NSInteger code) {
    if (error) *error = [NSError errorWithDomain:domain code:code userInfo:nil];
    return NO;
}
static BOOL RefuseSetting(NSError **error) { return Refuse(error, @"AVAudioSessionErrorDomain", kAudio_ParamError); }

@interface AVAudioSession ()
@property (readwrite) AVAudioSessionCategory category;
@property (readwrite) AVAudioSessionCategoryOptions categoryOptions;
@property (readwrite) AVAudioSessionRouteSharingPolicy routeSharingPolicy;
@property (readwrite) AVAudioSessionMode mode;
@property (readwrite) BOOL allowHapticsAndSystemSoundsDuringRecording;
@property (readwrite) AVAudioSessionPortDescription *preferredInput;
@end

@implementation AVAudioSession {
    double _sampleRate;
    NSTimeInterval _bufferDuration;
    NSInteger _inputs, _outputs;
    AVAudioStereoOrientation _orientation;
    BOOL _multichannel, _keepsPlaying;
    AVAudioSessionMicrophoneInjectionMode _injection;
    __unsafe_unretained id<AVAudioSessionDelegate> _delegate;
}

+ (AVAudioSession *)sharedInstance {
    static AVAudioSession *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [[AVAudioSession alloc] initShared]; });
    return shared;
}

- (instancetype)initShared {
    if ((self = [super init])) {
        _category = AVAudioSessionCategorySoloAmbient;
        _mode = AVAudioSessionModeDefault;
    }
    return self;
}

/// There is one session, whoever makes it.
- (instancetype)init { return self = AVAudioSession.sharedInstance; }

#pragma mark Category and mode

- (NSArray<AVAudioSessionCategory> *)availableCategories {
    return @[
        AVAudioSessionCategoryAmbient, AVAudioSessionCategorySoloAmbient, AVAudioSessionCategoryPlayback, AVAudioSessionCategoryPlayAndRecord,
        AVAudioSessionCategoryRecord, AVAudioSessionCategoryMultiRoute, @"AVAudioSessionCategoryAudioProcessing"
    ];
}

- (NSArray<AVAudioSessionMode> *)availableModes {
    return @[
        AVAudioSessionModeDefault, AVAudioSessionModeVoiceChat, AVAudioSessionModeVideoRecording, AVAudioSessionModeMeasurement,
        AVAudioSessionModeMoviePlayback, AVAudioSessionModeVideoChat, AVAudioSessionModeSpokenAudio, AVAudioSessionModeVoicePrompt
    ];
}

/// The modes that exist and that this device doesn't list.
- (BOOL)isMode:(AVAudioSessionMode)mode {
    return mode && ([self.availableModes containsObject:mode] || [@[ AVAudioSessionModeGameChat, AVAudioSessionModeDualRoute, AVAudioSessionModeShortFormVideo ] containsObject:mode]);
}

// QUIRK: the category, the mode and the options are set apart from each other: what a method doesn't name stays as it was, even with
// another category. Observed on macOS 27.0 (Mac Catalyst). Pinned by session() in Tests/main.swift.
- (BOOL)setCategory:(AVAudioSessionCategory)category error:(NSError **)error { return [self setCategory:category withOptions:self.categoryOptions error:error]; }

- (BOOL)setCategory:(AVAudioSessionCategory)category withOptions:(AVAudioSessionCategoryOptions)options error:(NSError **)error {
    return [self setCategory:category mode:self.mode options:options error:error];
}

- (BOOL)setCategory:(AVAudioSessionCategory)category mode:(AVAudioSessionMode)mode options:(AVAudioSessionCategoryOptions)options error:(NSError **)error {
    if (!category || ![self.availableCategories containsObject:category] || ![self isMode:mode]) return RefuseSetting(error);
    self.category = category;
    self.mode = mode;
    self.categoryOptions = options;
    return YES;
}

- (BOOL)setCategory:(AVAudioSessionCategory)category mode:(AVAudioSessionMode)mode routeSharingPolicy:(AVAudioSessionRouteSharingPolicy)policy
            options:(AVAudioSessionCategoryOptions)options error:(NSError **)error {
    // Only what is played for its own sake is shared.
    BOOL isLong = policy == AVAudioSessionRouteSharingPolicyLongFormAudio || policy == AVAudioSessionRouteSharingPolicyLongFormVideo;
    if (isLong && ![category isEqual:AVAudioSessionCategoryPlayback]) return Refuse(error, NSOSStatusErrorDomain, kAudio_ParamError);
    if (![self setCategory:category mode:mode options:options error:error]) return NO;
    self.routeSharingPolicy = policy;
    return YES;
}

- (BOOL)setMode:(AVAudioSessionMode)mode error:(NSError **)error {
    if (![self isMode:mode]) return RefuseSetting(error);
    self.mode = mode;
    return YES;
}

- (BOOL)setAllowHapticsAndSystemSoundsDuringRecording:(BOOL)allows error:(NSError **)error {
    self.allowHapticsAndSystemSoundsDuringRecording = allows;
    return YES;
}

#pragma mark Activation

- (BOOL)setActive:(BOOL)active error:(NSError **)error { return YES; }
- (BOOL)setActive:(BOOL)active withOptions:(AVAudioSessionSetActiveOptions)options error:(NSError **)error { return YES; }
- (BOOL)setActive:(BOOL)active withFlags:(NSInteger)flags error:(NSError **)error { return YES; }

- (void)activateWithOptions:(AVAudioSessionActivationOptions)options completionHandler:(void (^)(BOOL, NSError *))handler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(YES, nil); });
}

- (void)deactivateWithOptions:(AVAudioSessionDeactivationOptions)options completionHandler:(void (^)(BOOL, NSError *))handler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(YES, nil); });
}

- (BOOL)setPrefersNoInterruptionsFromSystemAlerts:(BOOL)prefers error:(NSError **)error {
    _prefersNoInterruptionsFromSystemAlerts = prefers;
    return YES;
}

- (BOOL)isOtherAudioPlaying { return NO; }
- (BOOL)secondaryAudioShouldBeSilencedHint { return NO; }
- (float)outputVolume { return 1; }
- (AVAudioSessionPromptStyle)promptStyle { return AVAudioSessionPromptStyleNormal; }

#pragma mark Recording

- (AVAudioSessionRecordPermission)recordPermission { return (AVAudioSessionRecordPermission)AVAudioApplication.sharedInstance.recordPermission; }
- (void)requestRecordPermission:(void (^)(BOOL))response { [AVAudioApplication requestRecordPermissionWithCompletionHandler:response]; }

- (BOOL)records {
    return [@[ AVAudioSessionCategoryRecord, AVAudioSessionCategoryPlayAndRecord, AVAudioSessionCategoryMultiRoute ] containsObject:self.category];
}
- (BOOL)plays { return ![self.category isEqual:AVAudioSessionCategoryRecord]; }

- (BOOL)setPrefersEchoCancelledInput:(BOOL)prefers error:(NSError **)error {
    _prefersEchoCancelledInput = prefers;
    return YES;
}
- (BOOL)isEchoCancelledInputEnabled { return NO; }
- (BOOL)isEchoCancelledInputAvailable { return NO; }

- (BOOL)setPreferredMicrophoneInjectionMode:(AVAudioSessionMicrophoneInjectionMode)mode error:(NSError **)error {
    _injection = mode;
    return YES;
}
- (AVAudioSessionMicrophoneInjectionMode)preferredMicrophoneInjectionMode { return _injection; }
- (BOOL)isMicrophoneInjectionAvailable { return NO; }

/// The microphone's gain is up to the platform.
- (BOOL)setInputGain:(float)gain error:(NSError **)error { return Refuse(error, NSOSStatusErrorDomain, kAudio_UnimplementedError); }
- (float)inputGain { return 1; }
- (BOOL)isInputGainSettable { return NO; }

#pragma mark The devices

- (BOOL)setPreferredSampleRate:(double)rate error:(NSError **)error {
    _sampleRate = rate;
    return YES;
}
- (double)preferredSampleRate { return _sampleRate; }
/// That of the device, whatever is preferred: what plays is converted.
- (double)sampleRate { return AVFXDevices.outputRate ?: AVFXDevices.inputRate ?: 44100; }

- (BOOL)setPreferredIOBufferDuration:(NSTimeInterval)duration error:(NSError **)error {
    _bufferDuration = duration;
    return YES;
}
- (NSTimeInterval)preferredIOBufferDuration { return _bufferDuration; }
/// About what the platform asks for at a time.
- (NSTimeInterval)IOBufferDuration { return 0.01; }
- (NSTimeInterval)outputLatency { return 0.01; }
- (NSTimeInterval)inputLatency { return 0.01; }

- (BOOL)setPreferredInputNumberOfChannels:(NSInteger)count error:(NSError **)error {
    _inputs = count;
    return YES;
}
- (NSInteger)preferredInputNumberOfChannels { return _inputs; }
- (BOOL)setPreferredOutputNumberOfChannels:(NSInteger)count error:(NSError **)error {
    _outputs = count;
    return YES;
}
- (NSInteger)preferredOutputNumberOfChannels { return _outputs; }
- (NSInteger)maximumInputNumberOfChannels { return [self records] ? AVFXDevices.inputChannels : 0; }
- (NSInteger)maximumOutputNumberOfChannels { return [self plays] ? AVFXDevices.outputChannels : 0; }
- (NSInteger)inputNumberOfChannels { return self.maximumInputNumberOfChannels; }
- (NSInteger)outputNumberOfChannels { return self.maximumOutputNumberOfChannels; }
- (BOOL)isInputAvailable { return AVFXDevices.inputChannels > 0; }

- (BOOL)setPreferredInputOrientation:(AVAudioStereoOrientation)orientation error:(NSError **)error {
    _orientation = orientation;
    return YES;
}
- (AVAudioStereoOrientation)preferredInputOrientation { return _orientation; }
- (AVAudioStereoOrientation)inputOrientation { return AVAudioStereoOrientationNone; }

/// No device has sources to choose from.
- (NSArray<AVAudioSessionDataSourceDescription *> *)inputDataSources { return nil; }
- (AVAudioSessionDataSourceDescription *)inputDataSource { return nil; }
- (BOOL)setInputDataSource:(AVAudioSessionDataSourceDescription *)source error:(NSError **)error { return source ? RefuseSetting(error) : YES; }
- (NSArray<AVAudioSessionDataSourceDescription *> *)outputDataSources { return nil; }
- (AVAudioSessionDataSourceDescription *)outputDataSource { return nil; }
- (BOOL)setOutputDataSource:(AVAudioSessionDataSourceDescription *)source error:(NSError **)error { return source ? RefuseSetting(error) : YES; }

- (BOOL)setSupportsMultichannelContent:(BOOL)supports error:(NSError **)error {
    _multichannel = supports;
    return YES;
}
- (BOOL)supportsMultichannelContent { return _multichannel; }
- (NSArray<AVAudioChannelLayout *> *)supportedOutputChannelLayouts { return @[]; }
- (AVAudioSessionRenderingMode)renderingMode { return AVAudioSessionRenderingModeNotApplicable; }

- (BOOL)setOutputMuted:(BOOL)muted error:(NSError **)error {
    if (muted == _outputMuted) return YES;
    _outputMuted = muted;
    [NSNotificationCenter.defaultCenter postNotificationName:AVAudioSessionOutputMuteStateChangeNotification object:self
                                                    userInfo:@{AVAudioSessionMuteStateKey: @(muted)}];
    return YES;
}

#pragma mark The route

- (NSArray<AVAudioSessionPortDescription *> *)availableInputs {
    if (![self records]) return nil;
    NSInteger channels = AVFXDevices.inputChannels;
    return channels > 0 ? @[ [[AVAudioSessionPortDescription alloc] initWithType:AVAudioSessionPortBuiltInMic name:@"Microphone" channels:channels] ] : @[];
}

- (AVAudioSessionRouteDescription *)currentRoute {
    NSInteger channels = self.maximumOutputNumberOfChannels;
    NSArray *outputs = channels > 0 ? @[ [[AVAudioSessionPortDescription alloc] initWithType:AVAudioSessionPortBuiltInSpeaker name:@"Speaker" channels:channels] ] : @[];
    return [[AVAudioSessionRouteDescription alloc] initWithInputs:self.availableInputs ?: @[] outputs:outputs];
}

- (BOOL)setPreferredInput:(AVAudioSessionPortDescription *)port error:(NSError **)error {
    if (port && ![self.availableInputs containsObject:port]) return RefuseSetting(error);
    self.preferredInput = port;
    return YES;
}

/// It is the loudspeaker already.
- (BOOL)overrideOutputAudioPort:(AVAudioSessionPortOverride)port error:(NSError **)error { return YES; }
- (BOOL)setAggregatedIOPreference:(AVAudioSessionIOType)type error:(NSError **)error { return YES; }

- (BOOL)setPrefersInterruptionOnRouteDisconnect:(BOOL)prefers error:(NSError **)error {
    _keepsPlaying = !prefers;
    return YES;
}
- (BOOL)prefersInterruptionOnRouteDisconnect { return !_keepsPlaying; }

#pragma mark What came before iOS 6

- (id<AVAudioSessionDelegate>)delegate { return _delegate; }
- (void)setDelegate:(id<AVAudioSessionDelegate>)delegate { _delegate = delegate; }
- (BOOL)inputIsAvailable { return self.inputAvailable; }
- (double)currentHardwareSampleRate { return self.sampleRate; }
- (NSInteger)currentHardwareInputNumberOfChannels { return self.inputNumberOfChannels; }
- (NSInteger)currentHardwareOutputNumberOfChannels { return self.outputNumberOfChannels; }
- (BOOL)setPreferredHardwareSampleRate:(double)rate error:(NSError **)error { return [self setPreferredSampleRate:rate error:error]; }
- (double)preferredHardwareSampleRate { return self.preferredSampleRate; }

@end

#endif
