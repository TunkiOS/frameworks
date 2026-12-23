#import "Internal.h"

/// Runs something on the main thread, where the changes of players are told: now, or when the thread gets to it.
static void OnMain(dispatch_block_t body) {
    if (NSThread.isMainThread) body(); else dispatch_async(dispatch_get_main_queue(), body);
}
/// Sets a variable between the calls that tell observers of a key.
#define CHANGE(key, ...) do { [self willChangeValueForKey:key]; __VA_ARGS__; [self didChangeValueForKey:key]; } while (0)

@interface AVPlayerItem ()
// What is kept for whoever asks, and changes nothing here: there are no live streams, no variants and nothing that protects content.
@property BOOL automaticallyHandlesInterstitialEvents;
@property CMTime configuredTimeOffsetFromLive;
@property (nonatomic) BOOL automaticallyPreservesTimeOffsetFromLive;
@property (copy, nullable) AVVideoComposition *videoComposition;
@property BOOL seekingWaitsForVideoCompositionRendering;
@property (copy, nullable) NSArray<AVTextStyleRule *> *textStyleRules;
@property (copy) AVVideoApertureMode videoApertureMode;
@property (nonatomic) BOOL appliesPerFrameHDRDisplayMetadata;
@property (getter=isAudioSpatializationAllowed, assign, nonatomic) BOOL audioSpatializationAllowed;
@property (assign, nonatomic) AVAudioSpatializationFormats allowedAudioSpatializationFormats;
@property (assign) BOOL canUseNetworkResourcesForLiveStreamingWhilePaused;
@property NSTimeInterval preferredForwardBufferDuration;
@property double preferredPeakBitRate, preferredPeakBitRateForExpensiveNetworks;
@property CGSize preferredMaximumResolution, preferredMaximumResolutionForExpensiveNetworks;
@property (nonatomic) BOOL startsOnFirstEligibleVariant;
@property AVVariantPreferences variantPreferences;
@property (copy, nonatomic) NSArray<AVCustomMediaSelectionScheme *> *preferredCustomMediaSelectionSchemes;
@end

@implementation AVPlayerItem {
    AVAsset *_media;
    NSArray<NSString *> *_keys;
    AVPlayerItemStatus _state;
    NSError *_fault;
    NSArray<AVPlayerItemTrack *> *_parts;
    CMTime _length, _held, _end, _start;
    CGSize _size;
    AVMediaSelection *_selection;
    AVAudioMix *_mix;
    NSString *_algorithm;
    NSMutableArray<AVPlayerItemOutput *> *_outputs;
    NSMutableArray<AVPlayerItemMediaDataCollector *> *_collectors;
    CMTimebaseRef _clock;
    AVFXFilm *_film;
    AVFXPlay *_core;
    BOOL _isLoading, _isRunning;
    /// How fast time goes on after the end, and since when.
    float _overrunRate;
    CFTimeInterval _overrunStart;
    /// The number of the last seek, whose handler waits, and where it goes.
    NSInteger _seek;
    void (^_handler)(BOOL);
    CMTime _target;
    NSInteger _build;
}
+ (instancetype)playerItemWithURL:(NSURL *)URL { return [[self alloc] initWithURL:URL]; }
+ (instancetype)playerItemWithAsset:(AVAsset *)asset { return [[self alloc] initWithAsset:asset]; }
+ (instancetype)playerItemWithAsset:(AVAsset *)asset automaticallyLoadedAssetKeys:(NSArray<NSString *> *)automaticallyLoadedAssetKeys {
    return [[self alloc] initWithAsset:asset automaticallyLoadedAssetKeys:automaticallyLoadedAssetKeys];
}
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithAsset:[AVURLAsset URLAssetWithURL:URL options:nil]]; }
- (instancetype)initWithAsset:(AVAsset *)asset {
    return [self initWithAsset:asset automaticallyLoadedAssetKeys:@[@"duration", @"availableMediaCharacteristicsWithMediaSelectionOptions"]];
}
- (instancetype)initWithAsset:(AVAsset *)asset automaticallyLoadedAssetKeys:(NSArray<NSString *> *)automaticallyLoadedAssetKeys {
    if (!asset) REFUSE("invalid parameter not satisfying: asset != nil");
    if (!(self = [super init])) return nil;
    _media = [asset copy], _keys = [automaticallyLoadedAssetKeys copy] ?: @[], _parts = @[], _outputs = [NSMutableArray array], _collectors = [NSMutableArray array];
    _length = kCMTimeIndefinite, _held = CMTimeMake(0, 1), _end = _start = _target = kCMTimeInvalid;
    _algorithm = AVAudioTimePitchAlgorithmTimeDomain;
    _videoApertureMode = AVVideoApertureModeCleanAperture, _configuredTimeOffsetFromLive = kCMTimeInvalid;
    _audioSpatializationAllowed = YES, _allowedAudioSpatializationFormats = AVAudioSpatializationFormatMultichannel, _preferredCustomMediaSelectionSchemes = @[];
    CMTimebaseCreateWithSourceClock(NULL, CMClockGetHostTimeClock(), &_clock);
    CMTimebaseSetTime(_clock, _held);
    return self;
}
- (void)dealloc {
    [_core close];
    if (_clock) CFRelease(_clock);
}
- (id)copy { return [self copyWithZone:nil]; }
- (id)copyWithZone:(NSZone *)zone {
    AVPlayerItem *copy = [[self.class alloc] initWithAsset:_media automaticallyLoadedAssetKeys:_keys];
    copy->_end = _end, copy->_start = _start, copy->_mix = _mix, copy->_algorithm = _algorithm;
    copy.videoComposition = _videoComposition, copy.textStyleRules = _textStyleRules, copy.videoApertureMode = _videoApertureMode;
    copy.audioSpatializationAllowed = _audioSpatializationAllowed, copy.allowedAudioSpatializationFormats = _allowedAudioSpatializationFormats;
    copy.preferredForwardBufferDuration = _preferredForwardBufferDuration, copy.preferredPeakBitRate = _preferredPeakBitRate;
    copy.preferredMaximumResolution = _preferredMaximumResolution, copy.seekingWaitsForVideoCompositionRendering = _seekingWaitsForVideoCompositionRendering;
    return copy;
}
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p, asset = %@>", self.class, self, _media]; }

#pragma mark Loading

- (void)load {
    @synchronized (self) {
        if (_isLoading) return;
        _isLoading = YES;
    }
    AVAsset *asset = _media;
    NSArray *keys = _keys;
    AVFXAsync(^{
        NSArray<AVAssetTrack *> *tracks = asset.tracks;
        if (keys.count) [asset loadValuesAsynchronouslyForKeys:keys completionHandler:nil];
        AVFXFilm *film = asset.fault ? nil : [AVFXFilm filmOf:tracks];
        AVMediaSelection *selection = film ? asset.preferredMediaSelection : nil;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (film) [self opened:film tracks:tracks selection:selection];
            else [self failed:asset.fault ?: AVFXError(AVErrorNoCompatibleAlternatesForExternalDisplay, 0, nil)];
        });
    });
}
- (void)failed:(NSError *)error {
    @synchronized (self) { _fault = error; }
    CHANGE(@"status", _state = AVPlayerItemStatusFailed);
    [self answer:NO];
    [self.player itemFailed:self];
}
- (void)opened:(AVFXFilm *)film tracks:(NSArray<AVAssetTrack *> *)tracks selection:(AVMediaSelection *)selection {
    NSMutableArray *parts = [NSMutableArray array];
    for (AVAssetTrack *track in tracks) [parts addObject:[[AVPlayerItemTrack alloc] initWithItem:self track:track]];
    _film = film;
    CHANGE(@"tracks", @synchronized (self) { _parts = parts; });
    CHANGE(@"duration", @synchronized (self) { _length = film.duration; });
    @synchronized (self) { _selection = [selection copy]; }
    [self.player applyCriteriaTo:self];
    [self hearSelection];
    [self tellSelection];
    [self build:^{
        AVAssetTrack *first;
        for (AVAssetTrack *track in tracks) if (!first && [track.mediaType isEqual:AVMediaTypeVideo] && track.isEnabled) first = track;
        CGRect frame = first ? CGRectApplyAffineTransform((CGRect){CGPointZero, first.naturalSize}, first.preferredTransform) : CGRectZero;
        // Everything is there from now on.
        NSArray *changed = @[@"loadedTimeRanges", @"seekableTimeRanges", @"playbackBufferEmpty", @"playbackLikelyToKeepUp", @"canPlayFastForward", @"canPlaySlowForward",
                             @"canPlayReverse", @"canPlaySlowReverse", @"canPlayFastReverse", @"canStepForward", @"canStepBackward", @"status"];
        CHANGE(@"presentationSize", self->_size = frame.size);
        for (NSString *key in changed) [self willChangeValueForKey:key];
        self->_state = AVPlayerItemStatusReadyToPlay;
        for (NSString *key in changed.reverseObjectEnumerator) [self didChangeValueForKey:key];
        if (CMTIME_IS_VALID(self->_target)) [self go];
        [self.player itemIsReady:self];
    }];
}
/// The tracks that are played: those that are enabled, and can be heard or seen.
- (NSArray<NSNumber *> *)active:(BOOL *)hasSound {
    NSMutableArray *numbers = [NSMutableArray array];
    for (AVPlayerItemTrack *part in _parts) {
        BOOL isSound = [part.assetTrack.mediaType isEqual:AVMediaTypeAudio];
        if (!part.isEnabled || !(isSound || [part.assetTrack.mediaType isEqual:AVMediaTypeVideo])) continue;
        [numbers addObject:@(part.assetTrack.trackID)];
        if (isSound) *hasSound = YES;
    }
    return numbers;
}
/// Makes what plays the tracks, and then calls back on the main thread, unless the tracks changed again.
- (void)build:(dispatch_block_t)done {
    BOOL hasSound = NO;
    NSArray *numbers = [self active:&hasSound];
    NSInteger build = ++_build;
    AVFXFilm *film = _film;
    __weak AVPlayerItem *weak = self;
    AVFXAsync(^{
        AVFXPlay *core = [AVFXPlay play:film tracks:numbers hasSound:hasSound handler:^(NSInteger event) {
            dispatch_async(dispatch_get_main_queue(), ^{ [weak happened:event build:build]; });
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!core) return [self failed:AVFXError(AVErrorDecodeFailed, 0, nil)];
            if (build != self->_build) return [core close];
            AVFXPlay *old = self->_core;
            BOOL isRunning = self->_isRunning;
            float rate = self.player.rate;
            if (old) [self run:0];
            [old close];
            self->_core = core;
            [core stopAt:self->_end orAt:self->_start];
            [core setKeepsPitch:![self->_algorithm isEqual:AVAudioTimePitchAlgorithmVarispeed]];
            [self updateVolume];
            [core seek:self->_held done:^{}];
            if (isRunning) [self run:rate];
            if (done) done();
        });
    });
}
- (void)happened:(NSInteger)event build:(NSInteger)build {
    if (build != _build) return;
    if (event == 1) {
        for (AVPlayerItemOutput *output in self.outputs) [output pictureChanged];
        [self.player itemHasPicture:self];
    } else if (event == 2 && _isRunning) {
        BOOL isForward = self.player.rate >= 0;
        _isRunning = NO, _held = isForward ? self.last : self.first;
        [self.player item:self ended:isForward];
    } else if (event == 3) {
        NSError *error = AVFXError(AVErrorDecodeFailed, 0, nil);
        _isRunning = NO;
        [self failed:error];
        [NSNotificationCenter.defaultCenter postNotificationName:AVPlayerItemFailedToPlayToEndTimeNotification object:self userInfo:@{AVPlayerItemFailedToPlayToEndTimeErrorKey: error}];
    }
}
- (AVPlayerItemStatus)status { return _state; }
- (NSError *)error { @synchronized (self) { return _fault; } }
- (AVAsset *)asset { return _media; }
- (NSArray<NSString *> *)automaticallyLoadedAssetKeys { return _keys; }
- (NSArray<AVPlayerItemTrack *> *)tracks { @synchronized (self) { return _parts; } }
- (CMTime)duration {
    @synchronized (self) {
        // What the asset knows already is known here before the item is ready.
        if (!CMTIME_IS_NUMERIC(_length) && [_media statusOfValueForKey:@"duration" error:nil] == AVKeyValueStatusLoaded) return _media.duration;
        return _length;
    }
}
- (CGSize)presentationSize { return _size; }
- (NSArray<AVMetadataItem *> *)timedMetadata { return nil; }
- (void)changeTracks { if (_core) [self build:nil]; }

#pragma mark Time

- (BOOL)isReady { return _state == AVPlayerItemStatusReadyToPlay; }
// A file is all there once it is open, so everything can be done with it.
- (BOOL)canPlayFastForward { return self.isReady; }
- (BOOL)canPlaySlowForward { return self.isReady; }
- (BOOL)canPlayReverse { return self.isReady; }
- (BOOL)canPlaySlowReverse { return self.isReady; }
- (BOOL)canPlayFastReverse { return self.isReady; }
- (BOOL)canStepForward { return self.isReady; }
- (BOOL)canStepBackward { return self.isReady; }
- (CMTime)recommendedTimeOffsetFromLive { return kCMTimeInvalid; }

- (CMTime)last { return CMTIME_IS_NUMERIC(_end) && CMTIME_IS_NUMERIC(_length) ? CMTimeMinimum(_end, _length) : _length; }
- (CMTime)first { return CMTIME_IS_NUMERIC(_start) ? CMTimeMaximum(_start, kCMTimeZero) : CMTimeMake(0, 1); }
- (BOOL)isAtEnd { return CMTIME_IS_NUMERIC(self.last) && CMTIME_COMPARE_INLINE(self.currentTime, >=, self.last); }
- (BOOL)isAtStart { return CMTIME_COMPARE_INLINE(self.currentTime, <=, self.first); }
- (CMTime)currentTime {
    if (_overrunRate) return CMTimeAdd(_held, CMTimeMakeWithSeconds((CACurrentMediaTime() - _overrunStart) * _overrunRate, NSEC_PER_SEC));
    AVFXPlay *core = _core;
    return _isRunning && core ? core.time : _held;
}
- (CMTimebaseRef)timebase { return _clock; }
- (void)updateClock:(float)rate {
    CMTimebaseSetTime(_clock, self.currentTime);
    CMTimebaseSetRate(_clock, rate);
}
- (void)run:(float)rate {
    if (rate == 0) {
        _held = self.currentTime, _overrunRate = 0, _isRunning = NO;
        [_core run:0];
    } else if (self.isReady) {
        _overrunRate = 0, _isRunning = YES;
        [_core run:rate];
    }
    [self updateClock:_isRunning ? rate : 0];
}
- (void)overrun:(float)rate {
    _overrunStart = CACurrentMediaTime(), _overrunRate = rate;
    [self updateClock:rate];
}
- (CMTime)forwardPlaybackEndTime { return _end; }
- (void)setForwardPlaybackEndTime:(CMTime)value {
    _end = value;
    [_core stopAt:_end orAt:_start];
}
- (CMTime)reversePlaybackEndTime { return _start; }
- (void)setReversePlaybackEndTime:(CMTime)value {
    _start = value;
    [_core stopAt:_end orAt:_start];
}
- (NSArray<NSValue *> *)seekableTimeRanges { return self.isReady ? @[[NSValue valueWithCMTimeRange:CMTimeRangeMake(CMTimeMake(0, 1), _length)]] : @[]; }
- (NSArray<NSValue *> *)loadedTimeRanges { return self.seekableTimeRanges; }
- (BOOL)isPlaybackLikelyToKeepUp { return self.isReady; }
- (BOOL)isPlaybackBufferFull { return NO; }
- (BOOL)isPlaybackBufferEmpty { return !self.isReady; }

/// Tells whoever waits for the last seek what came of it.
- (void)answer:(BOOL)isDone {
    void (^handler)(BOOL) = _handler;
    _handler = nil;
    if (handler) handler(isDone);
}
- (void)seekToTime:(CMTime)time completionHandler:(void (^)(BOOL))completionHandler {
    [self seekToTime:time toleranceBefore:kCMTimePositiveInfinity toleranceAfter:kCMTimePositiveInfinity completionHandler:completionHandler];
}
// Every seek goes to the time itself, which is within any tolerance.
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(void (^)(BOOL))completionHandler {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!CMTIME_IS_NUMERIC(time)) {
            if (completionHandler) completionHandler(NO);
            return;
        }
        [self answer:NO];
        self->_handler = [completionHandler copy], self->_target = time;
        // One that isn't open yet goes there as soon as it is.
        if (self->_state == AVPlayerItemStatusFailed) [self answer:NO];
        else if (self.isReady) [self go];
    });
}
- (void)go {
    CMTime time = CMTimeMaximum(_target, CMTimeMake(0, 1));
    if (CMTIME_IS_NUMERIC(_length)) time = CMTimeMinimum(time, _length);
    NSInteger seek = ++_seek;
    float rate = _overrunRate;
    if (rate) {
        // What went on past the end plays again from there.
        _overrunRate = 0, _held = time;
        [self run:rate];
    }
    [_core seek:time done:^{
        dispatch_async(dispatch_get_main_queue(), ^{
            if (seek != self->_seek) return;
            self->_target = kCMTimeInvalid, self->_held = time;
            [self updateClock:self->_isRunning ? self.player.rate : 0];
            for (AVPlayerItemOutput *output in self.outputs) [output flush];
            [self answer:YES];
            [NSNotificationCenter.defaultCenter postNotificationName:AVPlayerItemTimeJumpedNotification object:self];
            [self.player itemJumped:self];
        });
    }];
}
- (void)seekToTime:(CMTime)time { [self seekToTime:time completionHandler:nil]; }
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter {
    [self seekToTime:time toleranceBefore:toleranceBefore toleranceAfter:toleranceAfter completionHandler:nil];
}
- (void)cancelPendingSeeks {
    OnMain(^{
        self->_target = kCMTimeInvalid;
        if (self->_handler) self->_seek++;
        [self answer:NO];
    });
}
// Times aren't tied to dates in files.
- (NSDate *)currentDate { return nil; }
- (BOOL)seekToDate:(NSDate *)date { return NO; }
- (BOOL)seekToDate:(NSDate *)date completionHandler:(void (^)(BOOL))completionHandler {
    if (completionHandler) dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(NO); });
    return NO;
}
- (void)stepByCount:(NSInteger)stepCount {
    if (!self.isReady || !stepCount) return;
    [self.player pause];
    AVFXFilm *film = _film;
    CMTime time = _held;
    AVFXAsync(^{
        CMTime target = [[AVFXPictures picturesOf:film] step:stepCount from:time];
        if (CMTIME_IS_NUMERIC(target)) [self seekToTime:target];
    });
}

#pragma mark Sound and choices

- (AVFXPicture *)shownPicture { return _core.picture; }
- (CMTime)shownTime { return _core ? _core.pictureTime : kCMTimeInvalid; }
- (AVFXFilm *)film { return _film; }

- (void)updateVolume {
    // The volumes of a mix are for one track each. They can be followed when that is the one that is heard.
    NSMutableArray *heard = [NSMutableArray array];
    for (AVPlayerItemTrack *part in _parts) if (part.isEnabled && [part.assetTrack.mediaType isEqual:AVMediaTypeAudio]) [heard addObject:part.assetTrack];
    AVFXRamps *ramps = _mix && heard.count ? AVFXRampsOf(_mix, heard).firstObject : nil;
    AVPlayer *player = self.player;
    [_core setVolume:player ? player.loudness : 1 ramps:ramps];
}
- (AVAudioMix *)audioMix { return _mix; }
- (void)setAudioMix:(AVAudioMix *)value {
    _mix = [value copy];
    [self updateVolume];
}
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { return _algorithm; }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value {
    if (!value) REFUSE("invalid parameter not satisfying: audioTimePitchAlgorithm != nil");
    _algorithm = [value copy];
    [_core setKeepsPitch:![value isEqual:AVAudioTimePitchAlgorithmVarispeed]];
}
- (AVMediaSelection *)currentMediaSelection {
    AVMediaSelection *selection;
    @synchronized (self) { selection = _selection; }
    return selection ? [selection copy] : _media.preferredMediaSelection;
}
/// Of the sounds of which one is chosen, only that one is heard.
- (void)hearSelection {
    AVMediaSelectionGroup *group = [_media mediaSelectionGroupForMediaCharacteristic:AVMediaCharacteristicAudible];
    if (!group) return;
    AVAssetTrack *chosen = [_selection selectedMediaOptionInMediaSelectionGroup:group].track;
    for (AVMediaSelectionOption *option in group.options) {
        for (AVPlayerItemTrack *part in _parts) if (part.assetTrack == option.track || part.assetTrack.trackID == option.track.trackID) [part enable:option.track == chosen];
    }
}
- (void)tellSelection { [NSNotificationCenter.defaultCenter postNotificationName:AVPlayerItemMediaSelectionDidChangeNotification object:self]; }
- (void)changeSelection:(void (^)(AVMediaSelection *))change {
    AVMediaSelection *selection = self.currentMediaSelection;
    change(selection);
    @synchronized (self) { _selection = selection; }
    OnMain(^{
        [self hearSelection];
        [self changeTracks];
        [self tellSelection];
    });
}
- (void)selectMediaOption:(AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    if (!mediaSelectionGroup) REFUSE("invalid parameter not satisfying: mediaSelectionGroup != nil");
    if (mediaSelectionOption && ![mediaSelectionGroup.options containsObject:mediaSelectionOption]) REFUSE("the option isn't one of the group");
    if (!mediaSelectionOption && !mediaSelectionGroup.allowsEmptySelection) return;
    [self changeSelection:^(AVMediaSelection *selection) { [selection choose:mediaSelectionOption in:mediaSelectionGroup]; }];
}
- (void)selectMediaOptionAutomaticallyInMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    [self changeSelection:^(AVMediaSelection *selection) { [selection chooseAutomaticallyIn:mediaSelectionGroup]; }];
}
- (AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    return [self.currentMediaSelection selectedMediaOptionInMediaSelectionGroup:mediaSelectionGroup];
}
- (NSArray<AVMediaSelectionOption *> *)selectableMediaSelectionOptionsInMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup { return mediaSelectionGroup.options ?: @[]; }
- (void)selectMediaPresentationLanguage:(NSString *)language forMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    AVMediaSelectionOption *option = [AVMediaSelectionGroup mediaSelectionOptionsFromArray:mediaSelectionGroup.options filteredAndSortedAccordingToPreferredLanguages:@[language]].firstObject;
    if (option) [self selectMediaOption:option inMediaSelectionGroup:mediaSelectionGroup];
}
- (NSString *)selectedMediaPresentationLanguageForMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {
    return [self selectedMediaOptionInMediaSelectionGroup:mediaSelectionGroup].extendedLanguageTag;
}
// Files have no settings to present their sound or text by.
- (void)selectMediaPresentationSetting:(AVMediaPresentationSetting *)mediaPresentationSetting forMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup {}
- (NSDictionary<AVMediaPresentationSelector *, id> *)selectedMediaPresentationSettingsForMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup { return @{}; }
- (NSDictionary<AVMediaPresentationSelector *, id> *)effectiveMediaPresentationSettingsForMediaSelectionGroup:(AVMediaSelectionGroup *)mediaSelectionGroup { return @{}; }

#pragma mark Outputs

- (NSArray<AVPlayerItemOutput *> *)outputs { @synchronized (_outputs) { return [_outputs copy]; } }
- (void)addOutput:(AVPlayerItemOutput *)output {
    if (!output) REFUSE("invalid parameter not satisfying: output != nil");
    if (output.item && output.item != self) REFUSE("Cannot attach an output that is already attached to another AVPlayerItem");
    @synchronized (_outputs) { if ([_outputs indexOfObjectIdenticalTo:output] == NSNotFound) [_outputs addObject:output]; }
    output.item = self;
    if (_core && CMTIME_IS_VALID(_core.pictureTime)) [output pictureChanged];
}
- (void)removeOutput:(AVPlayerItemOutput *)output {
    @synchronized (_outputs) { [_outputs removeObjectIdenticalTo:output]; }
    if (output.item == self) output.item = nil;
}
- (NSArray<AVPlayerItemMediaDataCollector *> *)mediaDataCollectors { @synchronized (_collectors) { return [_collectors copy]; } }
- (void)addMediaDataCollector:(AVPlayerItemMediaDataCollector *)collector { @synchronized (_collectors) { [_collectors addObject:collector]; } }
- (void)removeMediaDataCollector:(AVPlayerItemMediaDataCollector *)collector { @synchronized (_collectors) { [_collectors removeObjectIdenticalTo:collector]; } }

// Nothing is streamed, so there is nothing to log.
- (AVPlayerItemAccessLog *)accessLog { return nil; }
- (AVPlayerItemErrorLog *)errorLog { return nil; }
- (void)fetchAccessLogWithCompletionHandler:(void (^)(AVPlayerItemAccessLog *))completionHandler { AVFXAsync(^{ completionHandler(nil); }); }
- (void)fetchErrorLogWithCompletionHandler:(void (^)(AVPlayerItemErrorLog *))completionHandler { AVFXAsync(^{ completionHandler(nil); }); }

// There are no interstitials and no compositors here, and nothing that needs to be authorized.
- (AVPlayerItem *)templatePlayerItem { return nil; }
- (NSString *)interstitialEventIdentifier { return nil; }
- (AVPlayerItemIntegratedTimeline *)integratedTimeline { return nil; }
- (id<AVVideoCompositing>)customVideoCompositor { return nil; }
- (BOOL)isAuthorizationRequiredForPlayback { return NO; }
- (BOOL)isApplicationAuthorizedForPlayback { return YES; }
- (BOOL)isContentAuthorizedForPlayback { return YES; }
- (void)requestContentAuthorizationAsynchronouslyWithTimeoutInterval:(NSTimeInterval)timeoutInterval completionHandler:(void (^)(void))handler { AVFXAsync(handler); }
- (void)cancelContentAuthorizationRequest {}
- (AVContentAuthorizationStatus)contentAuthorizationRequestStatus { return AVContentAuthorizationCompleted; }
@end

@implementation AVPlayerItemTrack {
    __weak AVPlayerItem *_owner;
    AVAssetTrack *_track;
    BOOL _isOn;
    NSString *_mode;
}
- (instancetype)initWithItem:(AVPlayerItem *)item track:(AVAssetTrack *)track {
    if ((self = [super init])) _owner = item, _track = track, _isOn = track.isEnabled;
    return self;
}
- (AVAssetTrack *)assetTrack { return _track; }
- (BOOL)isEnabled { return _isOn; }
- (void)setEnabled:(BOOL)value {
    if (value == _isOn) return;
    _isOn = value;
    AVPlayerItem *item = _owner;
    OnMain(^{ [item changeTracks]; });
}
- (void)enable:(BOOL)isEnabled { if (isEnabled != _isOn) CHANGE(@"enabled", _isOn = isEnabled); }
- (float)currentVideoFrameRate {
    AVPlayerItem *item = _owner;
    return _isOn && [_track.mediaType isEqual:AVMediaTypeVideo] && item.player.timeControlStatus == AVPlayerTimeControlStatusPlaying ? _track.nominalFrameRate * fabsf(item.player.rate) : 0;
}
- (NSString *)videoFieldMode { return _mode; }
- (void)setVideoFieldMode:(NSString *)value { _mode = [value copy]; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p, assetTrack = %@>", self.class, self, _track]; }
@end

#pragma mark Outputs

@implementation AVPlayerItemOutput {
    BOOL _hidesPlayer;
}
@synthesize item = _attached;
/// The time an item will have at a time of the host.
- (CMTime)itemTimeForHostTime:(CFTimeInterval)hostTimeInSeconds {
    AVPlayerItem *item = self.item;
    if (!item) return kCMTimeInvalid;
    AVPlayer *player = item.player;
    float rate = player.timeControlStatus == AVPlayerTimeControlStatusPlaying ? player.rate : 0;
    CMTime now = item.currentTime;
    if (!rate) return now;
    return CMTimeMaximum(kCMTimeZero, CMTimeAdd(now, CMTimeMakeWithSeconds((hostTimeInSeconds - CACurrentMediaTime()) * rate, NSEC_PER_SEC)));
}
- (CMTime)itemTimeForMachAbsoluteTime:(int64_t)machAbsoluteTime { return [self itemTimeForHostTime:CMTimeGetSeconds(CMClockMakeHostTimeFromSystemUnits(machAbsoluteTime))]; }
- (CMTime)itemTimeForCVTimeStamp:(CVTimeStamp)timestamp {
    return timestamp.flags & kCVTimeStampHostTimeValid ? [self itemTimeForMachAbsoluteTime:timestamp.hostTime] : kCMTimeInvalid;
}
- (BOOL)suppressesPlayerRendering { return _hidesPlayer; }
- (void)setSuppressesPlayerRendering:(BOOL)value { _hidesPlayer = value; }
- (void)flush {}
- (void)pictureChanged {}
@end

@implementation AVPlayerItemVideoOutput {
    NSDictionary *_attributes;
    uint32_t _kind;
    __weak id<AVPlayerItemOutputPullDelegate> _delegate;
    dispatch_queue_t _queue;
    BOOL _isAsked;
    /// When the last picture that was taken starts.
    CMTime _taken;
    AVFXPictures *_finder;
}
- (instancetype)init { return [self initWithPixelBufferAttributes:nil]; }
- (instancetype)initWithPixelBufferAttributes:(NSDictionary<NSString *, id> *)pixelBufferAttributes {
    if (!(self = [super init])) return nil;
    _attributes = [pixelBufferAttributes copy], _taken = kCMTimeInvalid;
    id kinds = _attributes[(__bridge NSString *)kCVPixelBufferPixelFormatTypeKey];
    for (NSNumber *kind in [kinds isKindOfClass:NSArray.class] ? kinds : kinds ? @[kinds] : @[]) if (!_kind && [AVFXPicture knows:kind.unsignedIntValue]) _kind = kind.unsignedIntValue;
    if (!_kind) _kind = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
    return self;
}
- (instancetype)initWithOutputSettings:(NSDictionary<NSString *, id> *)outputSettings { return [self initWithPixelBufferAttributes:outputSettings]; }

/// When the picture of a time starts. Invalid where there is none.
- (CMTime)startAt:(CMTime)time picture:(AVFXPicture **)picture {
    AVPlayerItem *item = self.item;
    if (item.status != AVPlayerItemStatusReadyToPlay || !CMTIME_IS_NUMERIC(time) || CMTIME_COMPARE_INLINE(time, <, kCMTimeZero)) return kCMTimeInvalid;
    // What the player shows now is there already.
    CMTime shown = item.shownTime;
    if (CMTIME_IS_NUMERIC(shown) && CMTIME_COMPARE_INLINE(shown, <=, time) && fabs(CMTimeGetSeconds(CMTimeSubtract(time, item.currentTime))) < 0.02) {
        if (picture) *picture = item.shownPicture;
        return shown;
    }
    @synchronized (self) {
        if (!_finder) _finder = [AVFXPictures picturesOf:item.film];
        CMTime start = kCMTimeInvalid;
        NSInteger width = [_attributes[(__bridge NSString *)kCVPixelBufferWidthKey] integerValue], height = [_attributes[(__bridge NSString *)kCVPixelBufferHeightKey] integerValue];
        AVFXPicture *found = [_finder pictureAt:time kind:_kind width:width height:height start:&start];
        if (picture) *picture = found;
        return found ? start : kCMTimeInvalid;
    }
}
- (BOOL)hasNewPixelBufferForItemTime:(CMTime)itemTime {
    CMTime start = [self startAt:itemTime picture:NULL];
    return CMTIME_IS_VALID(start) && !(CMTIME_IS_VALID(_taken) && CMTIME_COMPARE_INLINE(start, ==, _taken));
}
- (CVPixelBufferRef)copyPixelBufferForItemTime:(CMTime)itemTime itemTimeForDisplay:(CMTime *)outItemTimeForDisplay {
    AVFXPicture *picture;
    CMTime start = [self startAt:itemTime picture:&picture];
    if (!picture) return NULL;
    _taken = start;
    if (outItemTimeForDisplay) *outItemTimeForDisplay = start;
    NSInteger width = [_attributes[(__bridge NSString *)kCVPixelBufferWidthKey] integerValue], height = [_attributes[(__bridge NSString *)kCVPixelBufferHeightKey] integerValue];
    return AVFXCopyPixels([picture as:_kind width:width height:height], _attributes);
}
- (void)setDelegate:(id<AVPlayerItemOutputPullDelegate>)delegate queue:(dispatch_queue_t)delegateQueue {
    if (delegate && !delegateQueue) REFUSE("a delegate needs a queue");
    _delegate = delegate, _queue = delegateQueue;
}
- (id<AVPlayerItemOutputPullDelegate>)delegate { return _delegate; }
- (dispatch_queue_t)delegateQueue { return _queue; }
- (void)requestNotificationOfMediaDataChangeWithAdvanceInterval:(NSTimeInterval)interval {
    _isAsked = YES;
    if (CMTIME_IS_VALID(self.item.shownTime)) [self pictureChanged];
}
- (void)pictureChanged {
    id<AVPlayerItemOutputPullDelegate> delegate = _delegate;
    if (!_isAsked || !_queue || ![delegate respondsToSelector:@selector(outputMediaDataWillChange:)]) return;
    _isAsked = NO;
    dispatch_async(_queue, ^{ [delegate outputMediaDataWillChange:self]; });
}
- (void)flush {
    _taken = kCMTimeInvalid;
    id<AVPlayerItemOutputPullDelegate> delegate = _delegate;
    if (_queue && [delegate respondsToSelector:@selector(outputSequenceWasFlushed:)]) dispatch_async(_queue, ^{ [delegate outputSequenceWasFlushed:self]; });
}
- (void)setItem:(AVPlayerItem *)item {
    [super setItem:item];
    @synchronized (self) { _finder = nil; }
    _taken = kCMTimeInvalid;
}
@end

// Text and metadata that come with time aren't given to a program, so the outputs for them only say when time jumps.
/// The parts that the outputs with a pushed delegate have in common.
#define PUSHED(Protocol) { \
    __weak id<Protocol> _delegate; \
    dispatch_queue_t _queue; \
    NSTimeInterval _advance;
#define PUSHED_METHODS(Protocol) \
- (void)setDelegate:(id<Protocol>)delegate queue:(dispatch_queue_t)delegateQueue { \
    if (delegate && !delegateQueue) REFUSE("a delegate needs a queue"); \
    _delegate = delegate, _queue = delegateQueue; \
} \
- (id<Protocol>)delegate { return _delegate; } \
- (dispatch_queue_t)delegateQueue { return _queue; } \
- (NSTimeInterval)advanceIntervalForDelegateInvocation { return _advance; } \
- (void)setAdvanceIntervalForDelegateInvocation:(NSTimeInterval)value { _advance = value; } \
- (void)flush { \
    id<Protocol> delegate = _delegate; \
    if (_queue && [delegate respondsToSelector:@selector(outputSequenceWasFlushed:)]) dispatch_async(_queue, ^{ [delegate outputSequenceWasFlushed:self]; }); \
}

@implementation AVPlayerItemLegibleOutput PUSHED(AVPlayerItemLegibleOutputPushDelegate)
    NSArray *_subtypes;
    NSString *_styling;
}
- (instancetype)init { return [self initWithMediaSubtypesForNativeRepresentation:@[]]; }
- (instancetype)initWithMediaSubtypesForNativeRepresentation:(NSArray<NSNumber *> *)subtypes {
    if ((self = [super init])) _subtypes = [subtypes copy], _styling = AVPlayerItemLegibleOutputTextStylingResolutionDefault;
    return self;
}
PUSHED_METHODS(AVPlayerItemLegibleOutputPushDelegate)
- (AVPlayerItemLegibleOutputTextStylingResolution)textStylingResolution { return _styling; }
- (void)setTextStylingResolution:(AVPlayerItemLegibleOutputTextStylingResolution)value { _styling = [value copy]; }
@end

@implementation AVPlayerItemMetadataOutput PUSHED(AVPlayerItemMetadataOutputPushDelegate)
    NSArray *_identifiers;
}
- (instancetype)init { return [self initWithIdentifiers:nil]; }
- (instancetype)initWithIdentifiers:(NSArray<NSString *> *)identifiers {
    if ((self = [super init])) _identifiers = [identifiers copy];
    return self;
}
PUSHED_METHODS(AVPlayerItemMetadataOutputPushDelegate)
@end

@implementation AVPlayerItemRenderedLegibleOutput PUSHED(AVPlayerItemRenderedLegibleOutputPushDelegate)
    CGSize _size;
}
- (instancetype)initWithVideoDisplaySize:(CGSize)videoDisplaySize {
    if ((self = [super init])) _size = videoDisplaySize;
    return self;
}
PUSHED_METHODS(AVPlayerItemRenderedLegibleOutputPushDelegate)
- (CGSize)videoDisplaySize { return _size; }
- (void)setVideoDisplaySize:(CGSize)value { _size = value; }
@end
