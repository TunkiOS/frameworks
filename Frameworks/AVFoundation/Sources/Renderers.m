#import "Internal.h"

#define CHANGE(key, ...) do { [self willChangeValueForKey:key]; __VA_ARGS__; [self didChangeValueForKey:key]; } while (0)

static CMTimebaseRef MakeTimebase(void) {
    CMTimebaseRef clock = NULL;
    CMTimebaseCreateWithSourceClock(NULL, CMClockGetHostTimeClock(), &clock);
    CMTimebaseSetTime(clock, CMTimeMake(0, 1));
    return clock;
}

@implementation AVSampleBufferAudioRenderer {
    AVFXHeard *_sound;
    AVFXFeeder *_feeder;
    CMTimebaseRef _own, _leader;
    AVQueuedSampleBufferRenderingStatus _state;
    NSError *_fault;
    float _level;
    BOOL _isMuted;
    dispatch_source_t _timer;
}
@synthesize synchronizer = _leaderOwner;
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _sound = [AVFXHeard new], _own = MakeTimebase(), _level = 1;
    _audioTimePitchAlgorithm = AVAudioTimePitchAlgorithmTimeDomain, _allowedAudioSpatializationFormats = AVAudioSpatializationFormatMultichannel;
    __weak AVSampleBufferAudioRenderer *weak = self;
    _feeder = [[AVFXFeeder alloc] initWithRoom:^{ return weak.readyForMoreMediaData; }];
    return self;
}
- (void)dealloc {
    [_sound follow:nil];
    if (_timer) dispatch_source_cancel(_timer);
    if (_leader) CFRelease(_leader);
    CFRelease(_own);
}
- (AVQueuedSampleBufferRenderingStatus)status { return _state; }
- (NSError *)error { return _fault; }
- (CMTimebaseRef)timebase { return _leader ?: _own; }
- (CMTimebaseRef)followed { return _leader; }
- (void)setFollowed:(CMTimebaseRef)value {
    if (value) CFRetain(value);
    if (_leader) CFRelease(_leader);
    _leader = value;
    if (!value) return [_sound follow:nil];
    id clock = (__bridge id)value;
    [_sound follow:^(double *rate) {
        CMTimebaseRef timebase = (__bridge CMTimebaseRef)clock;
        *rate = CMTimebaseGetRate(timebase);
        return CMTimebaseGetTime(timebase);
    }];
}
- (void)enqueueSampleBuffer:(CMSampleBufferRef)sampleBuffer {
    if (!sampleBuffer) REFUSE("invalid parameter not satisfying: sampleBuffer != ((void*)0)");
    if (_state == AVQueuedSampleBufferRenderingStatusFailed || !CMSampleBufferGetNumSamples(sampleBuffer)) return;
    AVFXSample *sample = AVFXSampleOf(sampleBuffer);
    BOOL isFit = sample && [_sound add:sample];
    if (!isFit) {
        CHANGE(@"error", _fault = AVFXError(AVErrorDecodeFailed, 0, nil));
        CHANGE(@"status", _state = AVQueuedSampleBufferRenderingStatusFailed);
        return;
    }
    if (!_state) CHANGE(@"status", _state = AVQueuedSampleBufferRenderingStatusRendering);
}
- (void)flush {
    [_sound flush];
    if (_state == AVQueuedSampleBufferRenderingStatusFailed) {
        CHANGE(@"error", _fault = nil);
        CHANGE(@"status", _state = AVQueuedSampleBufferRenderingStatusUnknown);
    }
    [_feeder wake];
}
- (void)flushFromSourceTime:(CMTime)time completionHandler:(void (^)(BOOL))completionHandler {
    BOOL isThere = CMTIME_IS_NUMERIC(time);
    if (isThere) [_sound flushFrom:time];
    [_feeder wake];
    if (completionHandler) AVFXAsync(^{ completionHandler(isThere); });
}
- (double)ahead { return [_sound lengthAfter:CMTimebaseGetTime(self.timebase)]; }
// Two seconds are enough for a clock that runs.
- (BOOL)isReadyForMoreMediaData { return _state != AVQueuedSampleBufferRenderingStatusFailed && self.ahead < 2; }
- (BOOL)hasSufficientMediaDataForReliablePlaybackStart { return self.ahead >= 0.5; }
- (void)requestMediaDataWhenReadyOnQueue:(dispatch_queue_t)queue usingBlock:(void (^)(void))block {
    if (!queue || !block) REFUSE("invalid parameter not satisfying: queue != nil && block != nil");
    [_feeder stop];
    [_feeder ask:block on:queue];
    if (_timer) dispatch_source_cancel(_timer);
    // There is room again when some of the sound was heard.
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0));
    dispatch_source_set_timer(_timer, DISPATCH_TIME_NOW, 50 * NSEC_PER_MSEC, 10 * NSEC_PER_MSEC);
    AVFXFeeder *feeder = _feeder;
    dispatch_source_set_event_handler(_timer, ^{ [feeder wake]; });
    dispatch_resume(_timer);
}
- (void)stopRequestingMediaData {
    [_feeder stop];
    if (_timer) dispatch_source_cancel(_timer);
    _timer = nil;
}
- (void)applyVolume { _sound.volume = _isMuted ? 0 : fminf(fmaxf(_level, 0), 1); }
- (float)volume { return _level; }
- (void)setVolume:(float)value {
    _level = value;
    [self applyVolume];
}
- (BOOL)isMuted { return _isMuted; }
- (void)setMuted:(BOOL)value {
    _isMuted = value;
    [self applyVolume];
}
@end

@implementation AVSampleBufferVideoRenderer {
    AVFXSeen *_pictures;
    AVFXFeeder *_feeder;
    AVFXPicture *_picture;
    CMTimebaseRef _own, _leader;
    AVQueuedSampleBufferRenderingStatus _state;
    NSError *_fault;
    dispatch_source_t _timer;
    void (^_show)(AVFXPicture *);
}
@synthesize synchronizer = _leaderOwner;
- (instancetype)init {
    if (!(self = [super init])) return nil;
    // Without another clock, times are those of the host.
    _pictures = [AVFXSeen new], _own = MakeTimebase();
    CMTimebaseSetTime(_own, CMClockGetTime(CMClockGetHostTimeClock()));
    CMTimebaseSetRate(_own, 1);
    __weak AVSampleBufferVideoRenderer *weak = self;
    _feeder = [[AVFXFeeder alloc] initWithRoom:^{ return weak.readyForMoreMediaData; }];
    return self;
}
- (void)dealloc {
    if (_timer) dispatch_source_cancel(_timer);
    if (_leader) CFRelease(_leader);
    CFRelease(_own);
}
- (AVQueuedSampleBufferRenderingStatus)status { return _state; }
- (NSError *)error { return _fault; }
- (CMTimebaseRef)timebase { return _leader ?: _own; }
- (CMTimebaseRef)followed { return _leader; }
- (void)setFollowed:(CMTimebaseRef)value {
    if (value) CFRetain(value);
    if (_leader) CFRelease(_leader);
    _leader = value;
}
- (void (^)(AVFXPicture *))show { return _show; }
- (void)setShow:(void (^)(AVFXPicture *))value { _show = [value copy]; }
- (AVFXPicture *)shownPicture { return _picture; }

/// Looks for the next picture as long as some wait.
- (void)look {
    AVFXPicture *next = [_pictures pictureAt:CMTimebaseGetTime(self.timebase)];
    if (next) {
        _picture = next;
        if (_show) _show(next);
        [_feeder wake];
    }
    BOOL isNeeded = _pictures.count > 0;
    if (isNeeded == (_timer != nil)) return;
    if (!isNeeded) {
        dispatch_source_cancel(_timer);
        _timer = nil;
        return;
    }
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(_timer, DISPATCH_TIME_NOW, 8 * NSEC_PER_MSEC, NSEC_PER_MSEC);
    __weak AVSampleBufferVideoRenderer *weak = self;
    dispatch_source_set_event_handler(_timer, ^{ [weak look]; });
    dispatch_resume(_timer);
}
- (void)enqueueSampleBuffer:(CMSampleBufferRef)sampleBuffer {
    if (!sampleBuffer) REFUSE("invalid parameter not satisfying: sampleBuffer != ((void*)0)");
    if (_state == AVQueuedSampleBufferRenderingStatusFailed) return;
    CFArrayRef notes = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, false);
    NSDictionary *note = notes && CFArrayGetCount(notes) ? (__bridge NSDictionary *)CFArrayGetValueAtIndex(notes, 0) : nil;
    BOOL atOnce = [note[(__bridge NSString *)kCMSampleAttachmentKey_DisplayImmediately] boolValue], isFit = YES;
    CVPixelBufferRef pixels = CMSampleBufferGetImageBuffer(sampleBuffer);
    if (pixels) {
        AVFXPicture *picture = AVFXPictureOf(pixels);
        if (picture) [_pictures show:picture at:atOnce ? kCMTimeInvalid : CMSampleBufferGetPresentationTimeStamp(sampleBuffer)];
        else isFit = NO;
    } else if (CMSampleBufferGetNumSamples(sampleBuffer)) {
        AVFXSample *sample = AVFXSampleOf(sampleBuffer);
        isFit = sample && [_pictures add:sample atOnce:atOnce];
    }
    if (!isFit) {
        CHANGE(@"error", _fault = AVFXError(AVErrorDecodeFailed, 0, nil));
        CHANGE(@"requiresFlushToResumeDecoding", CHANGE(@"status", _state = AVQueuedSampleBufferRenderingStatusFailed));
        [NSNotificationCenter.defaultCenter postNotificationName:AVSampleBufferVideoRendererDidFailToDecodeNotification object:self
                                                        userInfo:@{AVSampleBufferVideoRendererDidFailToDecodeNotificationErrorKey: _fault}];
        return;
    }
    if (!_state) CHANGE(@"status", _state = AVQueuedSampleBufferRenderingStatusRendering);
    dispatch_async(dispatch_get_main_queue(), ^{ [self look]; });
}
- (BOOL)requiresFlushToResumeDecoding { return _state == AVQueuedSampleBufferRenderingStatusFailed; }
- (void)flush { [self flushWithRemovalOfDisplayedImage:NO completionHandler:nil]; }
- (void)flushWithRemovalOfDisplayedImage:(BOOL)removeDisplayedImage completionHandler:(void (^)(void))handler {
    [_pictures flush];
    if (_state == AVQueuedSampleBufferRenderingStatusFailed) {
        CHANGE(@"error", _fault = nil);
        CHANGE(@"requiresFlushToResumeDecoding", CHANGE(@"status", _state = AVQueuedSampleBufferRenderingStatusUnknown));
    }
    [_feeder wake];
    dispatch_block_t clear = ^{
        if (removeDisplayedImage) {
            self->_picture = nil;
            if (self->_show) self->_show(nil);
        }
        if (handler) handler();
    };
    if (NSThread.isMainThread && !handler) clear(); else dispatch_async(dispatch_get_main_queue(), clear);
}
- (BOOL)isReadyForMoreMediaData { return _state != AVQueuedSampleBufferRenderingStatusFailed && _pictures.count < 30; }
- (BOOL)hasSufficientMediaDataForReliablePlaybackStart { return _pictures.count >= 3; }
- (void)requestMediaDataWhenReadyOnQueue:(dispatch_queue_t)queue usingBlock:(void (^)(void))block {
    if (!queue || !block) REFUSE("invalid parameter not satisfying: queue != nil && block != nil");
    [_feeder stop];
    [_feeder ask:block on:queue];
}
- (void)stopRequestingMediaData { [_feeder stop]; }
- (CVPixelBufferRef)copyDisplayedPixelBuffer { return _picture ? AVFXCopyPixels(_picture, nil) : NULL; }
// What is said about the times to come would only save power.
- (void)expectMinimumUpcomingSampleBufferPresentationTime:(CMTime)minimumUpcomingPresentationTime {}
- (void)expectMonotonicallyIncreasingUpcomingSampleBufferPresentationTimes {}
- (void)resetUpcomingSampleBufferPresentationTimeExpectations {}
- (NSDictionary<NSString *, id> *)recommendedPixelBufferAttributes { return @{(__bridge NSString *)kCVPixelBufferIOSurfacePropertiesKey: @{}}; }
- (void)loadVideoPerformanceMetricsWithCompletionHandler:(void (^)(AVVideoPerformanceMetrics *))completionHandler {
    AVVideoPerformanceMetrics *metrics = [AVVideoPerformanceMetrics total:_pictures.total dropped:_pictures.late];
    AVFXAsync(^{ completionHandler(metrics); });
}
@end

@implementation AVVideoPerformanceMetrics {
    NSInteger _total, _dropped;
}
+ (AVVideoPerformanceMetrics *)total:(NSInteger)total dropped:(NSInteger)dropped {
    AVVideoPerformanceMetrics *metrics = [self new];
    metrics->_total = total, metrics->_dropped = dropped;
    return metrics;
}
- (NSInteger)totalNumberOfFrames { return _total; }
- (NSInteger)numberOfDroppedFrames { return _dropped; }
- (NSInteger)numberOfCorruptedFrames { return 0; }
- (NSInteger)numberOfFramesDisplayedUsingOptimizedCompositing { return 0; }
- (NSTimeInterval)totalAccumulatedFrameDelay { return 0; }
@end

@implementation AVSampleBufferRenderSynchronizer {
    CMTimebaseRef _clock;
    float _speed;
    BOOL _startsAtOnce;
    NSMutableArray<id<AVFXRenderer>> *_renderers;
    AVFXWatches *_watches;
    NSInteger _turn;
}
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _clock = MakeTimebase(), _renderers = [NSMutableArray array];
    id clock = (__bridge id)_clock;
    _watches = [[AVFXWatches alloc] initWithTime:^{ return CMTimebaseGetTime((__bridge CMTimebaseRef)clock); }];
    return self;
}
- (void)dealloc {
    for (id<AVFXRenderer> renderer in _renderers) renderer.followed = NULL;
    CFRelease(_clock);
}
- (CMTimebaseRef)timebase { return _clock; }
- (CMTime)currentTime { return CMTimebaseGetTime(_clock); }
- (float)rate { return _speed; }
- (void)setRate:(float)value { [self setRate:value time:kCMTimeInvalid]; }
- (void)setRate:(float)rate time:(CMTime)time { [self setRate:rate time:time atHostTime:kCMTimeInvalid]; }
- (void)setRate:(float)rate time:(CMTime)time atHostTime:(CMTime)hostTime {
    NSInteger turn = ++_turn;
    BOOL isChanged = rate != _speed;
    [self willChangeValueForKey:@"rate"];
    _speed = rate;
    [self didChangeValueForKey:@"rate"];
    if (CMTIME_IS_NUMERIC(time)) CMTimebaseSetTime(_clock, time);
    void (^begin)(void) = ^{
        if (turn != self->_turn) return;
        CMTimebaseSetRate(self->_clock, rate);
        [self->_watches jump];
        [self->_watches run:rate != 0];
    };
    double delay = CMTIME_IS_NUMERIC(hostTime) ? CMTimeGetSeconds(hostTime) - CACurrentMediaTime() : 0;
    if (delay > 0) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), begin);
    else begin();
    if (isChanged) [NSNotificationCenter.defaultCenter postNotificationName:AVSampleBufferRenderSynchronizerRateDidChangeNotification object:self];
}
// The clock always starts at once.
- (BOOL)delaysRateChangeUntilHasSufficientMediaData { return !_startsAtOnce; }
- (void)setDelaysRateChangeUntilHasSufficientMediaData:(BOOL)value { _startsAtOnce = !value; }

- (NSArray<__kindof id<AVQueuedSampleBufferRendering>> *)renderers { @synchronized (_renderers) { return [_renderers copy]; } }
- (void)addRenderer:(id<AVQueuedSampleBufferRendering>)renderer {
    if (![renderer conformsToProtocol:@protocol(AVFXRenderer)]) REFUSE("%@ can't be synchronized", renderer);
    id<AVFXRenderer> added = (id<AVFXRenderer>)renderer;
    @synchronized (_renderers) {
        if (added.synchronizer == self) {
            THROW(NSInternalInconsistencyException, "Cannot add renderer %p : The SampleBufferRenderer cannot be added to a Synchronizer more than once.", added);
        }
        if (added.synchronizer) {
            THROW(NSInternalInconsistencyException, "Cannot add renderer %p : The %@ cannot be added to a Synchronizer when it has already been added to a Synchronizer.", added,
                  [(id)added isKindOfClass:AVSampleBufferAudioRenderer.class] ? @"AudioRenderer" : @"VideoRenderer");
        }
        [_renderers addObject:added];
        added.synchronizer = self, added.followed = _clock;
    }
}
- (void)removeRenderer:(id<AVQueuedSampleBufferRendering>)renderer atTime:(CMTime)time completionHandler:(void (^)(BOOL))completionHandler {
    BOOL isThere;
    @synchronized (_renderers) { isThere = [_renderers indexOfObjectIdenticalTo:(id)renderer] != NSNotFound; }
    void (^remove)(void) = ^{
        id<AVFXRenderer> removed = (id<AVFXRenderer>)renderer;
        if (isThere) @synchronized (self->_renderers) {
            [self->_renderers removeObjectIdenticalTo:removed];
            removed.synchronizer = nil, removed.followed = NULL;
        }
        if (completionHandler) completionHandler(isThere);
    };
    // One time that is still to come is waited for.
    if (isThere && _speed > 0 && CMTIME_IS_NUMERIC(time) && CMTIME_COMPARE_INLINE(time, >, self.currentTime)) {
        AVFXWatches *watches = _watches;
        __block id watch = [self addBoundaryTimeObserverForTimes:@[[NSValue valueWithCMTime:time]] queue:nil usingBlock:^{
            remove();
            [watches remove:watch];
            watch = nil;
        }];
    } else AVFXAsync(remove);
}
- (id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(dispatch_queue_t)queue usingBlock:(void (^)(CMTime))block {
    if (!block || !CMTIME_IS_NUMERIC(interval)) REFUSE("invalid parameter not satisfying: block != nil && CMTIME_IS_NUMERIC(interval)");
    return [_watches add:[[AVFXWatch alloc] initEvery:interval queue:queue block:block]];
}
- (id)addBoundaryTimeObserverForTimes:(NSArray<NSValue *> *)times queue:(dispatch_queue_t)queue usingBlock:(void (^)(void))block {
    if (!block || !times.count) REFUSE("invalid parameter not satisfying: block != nil && times.count > 0");
    return [_watches add:[[AVFXWatch alloc] initAt:times queue:queue block:block]];
}
- (void)removeTimeObserver:(id)observer {
    if (![_watches remove:observer]) REFUSE("the observer isn't one of the receiver");
}
@end
