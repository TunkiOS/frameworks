#import "Internal.h"
#import <mach/mach_time.h>

/// Meters for some channels, in decibels.
typedef struct { float peaks[64], averages[64]; } Meters;
enum { MaximumMeters = 64 };
static Meters SilentMeters(void) {
    Meters meters;
    for (int channel = 0; channel < MaximumMeters; channel++) meters.peaks[channel] = meters.averages[channel] = -160;
    return meters;
}
static NSTimeInterval Now(void) { return [AVAudioTime secondsForHostTime:mach_absolute_time()]; }
static BOOL FailSystem(NSError **error, OSStatus status) {
    if (error) *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:status userInfo:nil];
    return NO;
}

#pragma mark Playing

@implementation AVAudioPlayer {
    AVFXSound *_core;
    NSURL *_url;
    NSData *_data;
    Meters _meters;
    float _rate;
    BOOL _enableRate;
    NSTimeInterval _started;
}
- (instancetype)initWithURL:(NSURL *)url data:(NSData *)data error:(NSError **)error {
    if (!(self = [super init])) return nil;
    OSStatus status = noErr;
    _core = [AVFXSound open:url :data status:&status];
    if (!_core) {
        FailSystem(error, status);
        return nil;
    }
    _url = url;
    _data = data;
    _rate = 1;
    _meters = SilentMeters();
    _intendedSpatialExperience = [[NSClassFromString(@"CAAutomaticSpatialAudio") alloc] init];
    __weak AVAudioPlayer *weak = self;
    _core.finished = ^(BOOL isWhole) {
        AVAudioPlayer *player = weak;
        id<AVAudioPlayerDelegate> delegate = player.delegate;
        if ([delegate respondsToSelector:@selector(audioPlayerDidFinishPlaying:successfully:)]) [delegate audioPlayerDidFinishPlaying:player successfully:isWhole];
    };
    return self;
}
- (instancetype)initWithContentsOfURL:(NSURL *)url error:(NSError **)error { return [self initWithURL:url data:nil error:error]; }
- (instancetype)initWithData:(NSData *)data error:(NSError **)error { return [self initWithURL:nil data:data ?: [NSData data] error:error]; }
/// What is in a file says what kind it is, so the hint isn't needed.
- (instancetype)initWithContentsOfURL:(NSURL *)url fileTypeHint:(NSString *)type error:(NSError **)error { return [self initWithContentsOfURL:url error:error]; }
- (instancetype)initWithData:(NSData *)data fileTypeHint:(NSString *)type error:(NSError **)error { return [self initWithData:data error:error]; }

- (BOOL)prepareToPlay {
    if (!_started) _started = Now();
    [_core prepare];
    return YES;
}
- (BOOL)play { return [self playAtTime:0]; }
- (BOOL)playAtTime:(NSTimeInterval)time {
    [self prepareToPlay];
    [_core playAfter:time > 0 ? MAX(0, time - self.deviceCurrentTime) : 0];
    return YES;
}
- (void)pause { [_core pause]; }
- (void)stop {
    [_core pause];
    [_core rest];
}
- (BOOL)isPlaying { return _core.isPlaying; }
- (NSUInteger)numberOfChannels { return _core.format.channelCount; }
- (NSTimeInterval)duration { return _core.duration; }
- (NSURL *)url { return _url; }
- (NSData *)data { return _data; }
- (float)pan { return _core.pan; }
- (void)setPan:(float)pan { _core.pan = pan; }
- (float)volume { return _core.volume; }
- (void)setVolume:(float)volume { _core.volume = volume; }
- (void)setVolume:(float)volume fadeDuration:(NSTimeInterval)duration { [_core fade:volume :duration]; }
- (BOOL)enableRate { return _enableRate; }
- (void)setEnableRate:(BOOL)enable {
    _enableRate = enable;
    [_core setSpeed:enable ? _rate : 1];
}
- (float)rate { return _rate; }
- (void)setRate:(float)rate {
    _rate = rate;
    if (_enableRate) [_core setSpeed:rate];
}
- (NSTimeInterval)currentTime { return _core.time; }
- (void)setCurrentTime:(NSTimeInterval)time { _core.time = time; }
/// The seconds since the player first needed a device.
- (NSTimeInterval)deviceCurrentTime { return _started ? Now() - _started : 0; }
- (NSInteger)numberOfLoops { return _core.loops; }
- (void)setNumberOfLoops:(NSInteger)loops { _core.loops = loops; }
- (NSDictionary<NSString *, id> *)settings {
    NSMutableDictionary *settings = [_core.format.settings mutableCopy];
    settings[AVAudioFileTypeKey] = @(_core.fileType);
    settings[AVEncoderBitRateKey] = @0;
    return settings;
}
- (AVAudioFormat *)format { return _core.format; }
- (void)updateMeters {
    _meters = SilentMeters();
    if (self.meteringEnabled) [_core getLevels:_meters.peaks :_meters.averages count:MaximumMeters];
}
- (float)peakPowerForChannel:(NSUInteger)channel { return channel < MaximumMeters ? _meters.peaks[channel] : -160; }
- (float)averagePowerForChannel:(NSUInteger)channel { return channel < MaximumMeters ? _meters.averages[channel] : -160; }
@end

#pragma mark Recording

@implementation AVAudioRecorder {
    AVFXRecording *_core;
    NSURL *_url;
    NSDictionary<NSString *, id> *_settings;
    AVAudioFormat *_format;
    Meters _meters;
    NSTimeInterval _started;
    BOOL _isPrepared;
}
- (instancetype)initWithURL:(NSURL *)url settings:(NSDictionary<NSString *, id> *)settings format:(AVAudioFormat *)format error:(NSError **)error {
    if (!(self = [super init])) return nil;
    if (!format || format.sampleRate <= 0 || !format.channelCount) {
        FailSystem(error, kAudioFormatUnsupportedDataFormatError);
        return nil;
    }
    _core = [[AVFXRecording alloc] init];
    _url = url;
    _format = format;
    _settings = [settings copy];
    _meters = SilentMeters();
    __weak AVAudioRecorder *weak = self;
    _core.finished = ^(BOOL isWhole) { [weak finish:isWhole]; };
    return self;
}
- (instancetype)initWithURL:(NSURL *)url settings:(NSDictionary<NSString *, id> *)settings error:(NSError **)error {
    return [self initWithURL:url settings:settings format:[[AVAudioFormat alloc] initWithSettings:settings] error:error];
}
- (instancetype)initWithURL:(NSURL *)url format:(AVAudioFormat *)format error:(NSError **)error {
    return [self initWithURL:url settings:format.settings format:format error:error];
}
- (void)finish:(BOOL)isWhole {
    if (!_isPrepared) return;
    [_core stop];
    _isPrepared = NO;
    id<AVAudioRecorderDelegate> delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(audioRecorderDidFinishRecording:successfully:)]) [delegate audioRecorderDidFinishRecording:self successfully:isWhole];
}
- (BOOL)prepareToRecord {
    if (!_isPrepared) _isPrepared = [_core prepare:_url :_format bitRate:[_settings[AVEncoderBitRateKey] integerValue]] == noErr;
    if (!_started) _started = Now();
    return _isPrepared;
}
- (BOOL)record { return [self recordAtTime:0 forDuration:-1]; }
- (BOOL)recordAtTime:(NSTimeInterval)time { return [self recordAtTime:time forDuration:-1]; }
- (BOOL)recordForDuration:(NSTimeInterval)duration { return [self recordAtTime:0 forDuration:duration]; }
- (BOOL)recordAtTime:(NSTimeInterval)time forDuration:(NSTimeInterval)duration {
    // Without something to hear with there is nothing to record, and no file is left behind.
    if (!AVFXRecording.hasDevice || ![self prepareToRecord]) return NO;
    return [_core startAfter:time > 0 ? MAX(0, time - self.deviceCurrentTime) : 0 for:duration];
}
- (void)pause { [_core pause]; }
- (void)stop { [self finish:YES]; }
- (BOOL)deleteRecording { return !_isPrepared && [NSFileManager.defaultManager removeItemAtURL:_url error:NULL]; }
- (BOOL)isRecording { return _core.isRecording; }
- (NSURL *)url { return _url; }
- (NSDictionary<NSString *, id> *)settings { return _settings; }
- (AVAudioFormat *)format { return _format; }
- (NSTimeInterval)currentTime { return _core.time; }
- (NSTimeInterval)deviceCurrentTime { return _started ? Now() - _started : 0; }
- (void)updateMeters {
    _meters = SilentMeters();
    if (self.meteringEnabled) [_core getLevels:_meters.peaks :_meters.averages count:MaximumMeters];
}
- (float)peakPowerForChannel:(NSUInteger)channel { return channel < MaximumMeters ? _meters.peaks[channel] : -160; }
- (float)averagePowerForChannel:(NSUInteger)channel { return channel < MaximumMeters ? _meters.averages[channel] : -160; }
@end

#pragma mark The program and its devices

@implementation AVAudioApplication {
    BOOL (^_muteHandler)(BOOL);
}
- (instancetype)initShared { return [super init]; }
+ (AVAudioApplication *)sharedInstance {
    static AVAudioApplication *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [[AVAudioApplication alloc] initShared]; });
    return shared;
}
- (BOOL)setInputMuted:(BOOL)muted error:(NSError **)error {
    if (muted == _inputMuted) return YES;
    // The program itself mutes what it hears, and may say that it couldn't.
    if (_muteHandler && !_muteHandler(muted)) return AVFXFail(error, kAudio_ParamError, @"mute handler");
    _inputMuted = muted;
    [NSNotificationCenter.defaultCenter postNotificationName:AVAudioApplicationInputMuteStateChangeNotification object:self userInfo:@{AVAudioApplicationMuteStateKey: @(muted)}];
    return YES;
}
- (BOOL)setInputMuteStateChangeHandler:(BOOL (^)(BOOL))handler error:(NSError **)error {
    _muteHandler = [handler copy];
    return YES;
}
/// The platform has no such question to put to somebody: whoever has a microphone may record.
- (AVAudioApplicationRecordPermission)recordPermission { return AVFXRecording.hasDevice ? AVAudioApplicationRecordPermissionGranted : AVAudioApplicationRecordPermissionDenied; }
+ (void)requestRecordPermissionWithCompletionHandler:(void (^)(BOOL))handler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(AVFXRecording.hasDevice); });
}
- (AVAudioApplicationMicrophoneInjectionPermission)microphoneInjectionPermission { return AVAudioApplicationMicrophoneInjectionPermissionServiceDisabled; }
+ (void)requestMicrophoneInjectionPermissionWithCompletionHandler:(void (^)(AVAudioApplicationMicrophoneInjectionPermission))handler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(AVAudioApplicationMicrophoneInjectionPermissionServiceDisabled); });
}
@end

#if TARGET_OS_OSX
@implementation AVAudioRoutingArbiter
- (instancetype)initShared { return [super init]; }
+ (AVAudioRoutingArbiter *)sharedRoutingArbiter {
    static AVAudioRoutingArbiter *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [[AVAudioRoutingArbiter alloc] initShared]; });
    return shared;
}
/// There are no headphones that go from one computer to another, so the device never changes.
- (void)beginArbitrationWithCategory:(AVAudioRoutingArbitrationCategory)category completionHandler:(void (^)(BOOL, NSError *))handler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(NO, nil); });
}
- (void)leaveArbitration {}
@end
#endif

@implementation AVAudioSessionCapability
- (BOOL)isSupported { return NO; }
- (BOOL)isEnabled { return NO; }
@end
