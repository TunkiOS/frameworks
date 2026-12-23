#import "Internal.h"

/// Sets a variable between the calls that tell observers of a key.
#define CHANGE(key, ...) do { [self willChangeValueForKey:key]; __VA_ARGS__; [self didChangeValueForKey:key]; } while (0)

@interface AVPlayer ()
// What is kept for whoever asks, and changes nothing here: there are no other screens, and nothing that keeps the display from sleeping.
@property (nonatomic) BOOL automaticallyWaitsToMinimizeStalling;
@property (copy, nullable) NSString *audioOutputDeviceUniqueID;
@property BOOL allowsExternalPlayback;
@property (nonatomic) uint64_t preferredVideoDecoderGPURegistryID;
@property (nonatomic) BOOL preventsDisplaySleepDuringVideoPlayback;
@property (nonatomic) AVPlayerAudiovisualBackgroundPlaybackPolicy audiovisualBackgroundPlaybackPolicy;
@property (readwrite, nullable) AVPlayerVideoOutput *videoOutput;
@property (nonatomic) AVPlayerNetworkResourcePriority networkResourcePriority;
@property (nonatomic) BOOL allowsCaptureOfClearKeyVideo;
@property (getter=isClosedCaptionDisplayEnabled) BOOL closedCaptionDisplayEnabled;
@property (nonatomic) float defaultRate;
@property (retain, nullable) CMClockRef sourceClock __attribute__((NSObject));
@end

@implementation AVPlayer {
    AVPlayerItem *_current;
    AVPlayerStatus _state;
    float _speed, _volume;
    BOOL _isMuted, _keepsChoices;
    AVPlayerTimeControlStatus _control;
    NSString *_reason;
    AVPlayerActionAtItemEnd _action;
    AVFXWatches *_watches;
    NSHashTable<AVPlayerLayer *> *_layers;
    NSMutableDictionary<NSString *, AVPlayerMediaSelectionCriteria *> *_criteria;
    /// The number of the last change of the rate or the item, so that what was meant for an earlier one is left.
    NSInteger _turn, _preroll;
}
+ (BOOL)automaticallyNotifiesObserversForKey:(NSString *)key { return ![@[@"rate", @"currentItem", @"status"] containsObject:key] && [super automaticallyNotifiesObserversForKey:key]; }
+ (instancetype)playerWithURL:(NSURL *)URL { return [[self alloc] initWithURL:URL]; }
+ (instancetype)playerWithPlayerItem:(AVPlayerItem *)item { return [[self alloc] initWithPlayerItem:item]; }
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithPlayerItem:[AVPlayerItem playerItemWithURL:URL]]; }
- (instancetype)initWithPlayerItem:(AVPlayerItem *)item {
    if ((self = [self init]) && item) [self replaceCurrentItemWithPlayerItem:item];
    return self;
}
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _volume = 1, _defaultRate = 1, _action = AVPlayerActionAtItemEndPause, _automaticallyWaitsToMinimizeStalling = YES, _allowsExternalPlayback = YES;
    _preventsDisplaySleepDuringVideoPlayback = YES, _audiovisualBackgroundPlaybackPolicy = AVPlayerAudiovisualBackgroundPlaybackPolicyAutomatic;
    _layers = [NSHashTable weakObjectsHashTable], _criteria = [NSMutableDictionary dictionary];
    __weak AVPlayer *weak = self;
    _watches = [[AVFXWatches alloc] initWithTime:^{
        AVPlayer *player = weak;
        return player ? player.currentTime : kCMTimeInvalid;
    }];
    return self;
}
- (void)dealloc { [_current run:0]; }

- (AVPlayerStatus)status { return _state; }
- (NSError *)error { return nil; }

#pragma mark Items

- (AVPlayerItem *)currentItem { @synchronized (self) { return _current; } }
/// Throws for an item that another player has.
- (void)claim:(AVPlayerItem *)item {
    AVPlayer *owner = item.player;
    if (owner && owner != self) [NSException raise:NSInvalidArgumentException format:@"An AVPlayerItem cannot be associated with more than one instance of AVPlayer"];
}
- (void)replaceCurrentItemWithPlayerItem:(AVPlayerItem *)item {
    [self claim:item];
    if (item == self.currentItem) return;
    [self take:item];
}
- (void)take:(AVPlayerItem *)item {
    AVPlayerItem *old = self.currentItem;
    [old run:0];
    _turn++;
    CHANGE(@"currentItem", @synchronized (self) { _current = item; });
    if (old != item) old.player = nil;
    item.player = self;
    [item updateVolume];
    [self wait];
    [item load];
    for (AVPlayerLayer *layer in _layers.allObjects) [layer refresh];
    [_watches jump];
    if (item.status == AVPlayerItemStatusReadyToPlay) [self itemIsReady:item];
}
- (void)itemIsReady:(AVPlayerItem *)item {
    if (item != self.currentItem) return;
    if (!_state) CHANGE(@"status", _state = AVPlayerStatusReadyToPlay);
    [item updateVolume];
    [self start];
}
- (void)itemFailed:(AVPlayerItem *)item {
    if (item == self.currentItem) [_watches run:NO];
}
- (void)itemJumped:(AVPlayerItem *)item {
    if (item == self.currentItem) [_watches jump];
}
- (void)itemHasPicture:(AVPlayerItem *)item {
    if (item == self.currentItem) for (AVPlayerLayer *layer in _layers.allObjects) [layer refresh];
}
- (void)addLayer:(id)layer { [_layers addObject:layer]; }
- (void)removeLayer:(id)layer { [_layers removeObject:layer]; }

- (AVPlayerActionAtItemEnd)actionAtItemEnd { return _action; }
- (void)setActionAtItemEnd:(AVPlayerActionAtItemEnd)value {
    if (value == AVPlayerActionAtItemEndAdvance && ![self isKindOfClass:AVQueuePlayer.class]) {
        [NSException raise:NSInvalidArgumentException format:@"AVPlayerActionAtItemEndAdvance is not allowed for a player of class %@", self.class];
    }
    _action = value;
}
- (void)advance {}
- (void)item:(AVPlayerItem *)item ended:(BOOL)isForward {
    if (item != self.currentItem) return;
    [_watches jump];
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    if (isForward && _action != AVPlayerActionAtItemEndPause) {
        if (_action == AVPlayerActionAtItemEndNone) [item overrun:_speed];
        [center postNotificationName:AVPlayerItemDidPlayToEndTimeNotification object:item];
        if (_action == AVPlayerActionAtItemEndAdvance && item == self.currentItem) [self advance];
        return;
    }
    [self halt:item isEnd:isForward];
}
/// Stops at one end of an item.
- (void)halt:(AVPlayerItem *)item isEnd:(BOOL)isEnd {
    _turn++;
    [item run:0];
    [_watches run:NO];
    CHANGE(@"rate", _speed = 0);
    [NSNotificationCenter.defaultCenter postNotificationName:AVPlayerRateDidChangeNotification object:self];
    if (isEnd) [NSNotificationCenter.defaultCenter postNotificationName:AVPlayerItemDidPlayToEndTimeNotification object:item];
    [self control:AVPlayerTimeControlStatusPaused reason:nil];
}

#pragma mark Playing

- (float)rate { return _speed; }
- (AVPlayerTimeControlStatus)timeControlStatus { return _control; }
- (AVPlayerWaitingReason)reasonForWaitingToPlay { return _reason; }
- (void)control:(AVPlayerTimeControlStatus)control reason:(NSString *)reason {
    CHANGE(@"timeControlStatus", _control = control);
    CHANGE(@"reasonForWaitingToPlay", _reason = reason);
}
/// Says what the player waits for, if it does.
- (void)wait {
    if (!_speed) [self control:AVPlayerTimeControlStatusPaused reason:nil];
    else [self control:AVPlayerTimeControlStatusWaitingToPlayAtSpecifiedRate reason:self.currentItem ? AVPlayerWaitingWhileEvaluatingBufferingRateReason : AVPlayerWaitingWithNoItemToPlayReason];
}
- (void)setRate:(float)rate {
    AVPlayerItem *item = self.currentItem;
    NSInteger turn = ++_turn;
    if (!rate) {
        [item run:0];
        [_watches run:NO];
    }
    CHANGE(@"rate", _speed = rate);
    [self wait];
    [NSNotificationCenter.defaultCenter postNotificationName:AVPlayerRateDidChangeNotification object:self
                                                    userInfo:@{AVPlayerRateDidChangeReasonKey: AVPlayerRateDidChangeReasonSetRateCalled}];
    if (!rate) return [_watches jump];
    dispatch_async(dispatch_get_main_queue(), ^{ if (turn == self->_turn) [self start]; });
}
/// Plays, if the item can.
- (void)start {
    AVPlayerItem *item = self.currentItem;
    if (!_speed || item.status != AVPlayerItemStatusReadyToPlay) return;
    [self control:AVPlayerTimeControlStatusPlaying reason:nil];
    if (_speed > 0 ? item.isAtEnd : item.isAtStart) {
        // There is nothing left. In a queue, the next one follows.
        if (_speed > 0 && _action == AVPlayerActionAtItemEndAdvance) return [self advance];
        if (_speed > 0 && _action == AVPlayerActionAtItemEndNone) {
            [item overrun:_speed];
            return [_watches run:YES];
        }
        return [self halt:item isEnd:NO];
    }
    [item run:_speed];
    [_watches jump];
    [_watches run:YES];
    [NSNotificationCenter.defaultCenter postNotificationName:AVPlayerItemTimeJumpedNotification object:item];
}
- (void)play { self.rate = _defaultRate; }
- (void)pause { self.rate = 0; }
- (void)playImmediatelyAtRate:(float)rate { self.rate = rate; }
- (void)setRate:(float)rate time:(CMTime)itemTime atHostTime:(CMTime)hostClockTime {
    if (_automaticallyWaitsToMinimizeStalling) REFUSE("cannot service a synchronized playback request via setRate:time:atHostTime: until automaticallyWaitsToMinimizeStalling has been set to NO");
    void (^begin)(BOOL) = ^(BOOL isThere) {
        double delay = CMTIME_IS_NUMERIC(hostClockTime) ? CMTimeGetSeconds(hostClockTime) - CACurrentMediaTime() : 0;
        if (delay <= 0) self.rate = rate;
        else dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ self.rate = rate; });
    };
    if (CMTIME_IS_NUMERIC(itemTime) && self.currentItem) [self seekToTime:itemTime completionHandler:begin];
    else begin(YES);
}
- (void)prerollAtRate:(float)rate completionHandler:(void (^)(BOOL))completionHandler {
    if (_state != AVPlayerStatusReadyToPlay) THROW(NSInvalidArgumentException, "AVPlayer cannot service a preroll request until its status is AVPlayerStatusReadyToPlay.");
    NSInteger preroll = ++_preroll;
    BOOL isResting = !_speed && self.currentItem;
    if (completionHandler) dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(isResting && preroll == self->_preroll); });
}
- (void)cancelPendingPrerolls { _preroll++; }

#pragma mark Time

/// For those who don't ask to be told.
static void (^Nobody)(BOOL) = nil;

- (CMTime)currentTime {
    AVPlayerItem *item = self.currentItem;
    return item ? item.currentTime : kCMTimeInvalid;
}
- (void)seekToDate:(NSDate *)date { [self seekToDate:date completionHandler:Nobody]; }
- (void)seekToDate:(NSDate *)date completionHandler:(void (^)(BOOL))completionHandler {
    if (completionHandler) dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(NO); });
}
- (void)seekToTime:(CMTime)time { [self seekToTime:time completionHandler:Nobody]; }
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter {
    [self seekToTime:time toleranceBefore:toleranceBefore toleranceAfter:toleranceAfter completionHandler:Nobody];
}
- (void)seekToTime:(CMTime)time completionHandler:(void (^)(BOOL))completionHandler {
    [self seekToTime:time toleranceBefore:kCMTimePositiveInfinity toleranceAfter:kCMTimePositiveInfinity completionHandler:completionHandler];
}
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(void (^)(BOOL))completionHandler {
    AVPlayerItem *item = self.currentItem;
    if (item) [item seekToTime:time toleranceBefore:toleranceBefore toleranceAfter:toleranceAfter completionHandler:completionHandler];
    else if (completionHandler) dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(NO); });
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
    if (![_watches remove:observer]) {
        [NSException raise:NSInvalidArgumentException format:@"You did not supply a reference to an object returned by either -addPeriodicTimeObserverForInterval:queue:usingBlock: or -addBoundaryTimeObserverForTimes:queue:usingBlock:"];
    }
}
- (CMClockRef)masterClock { return self.sourceClock; }
- (void)setMasterClock:(CMClockRef)value { self.sourceClock = value; }

#pragma mark Sound and choices

- (float)volume { return _volume; }
- (void)setVolume:(float)value {
    _volume = value;
    [self.currentItem updateVolume];
}
- (BOOL)isMuted { return _isMuted; }
- (void)setMuted:(BOOL)value {
    _isMuted = value;
    [self.currentItem updateVolume];
}
- (float)loudness { return _isMuted ? 0 : fminf(fmaxf(_volume, 0), 1); }

- (BOOL)appliesMediaSelectionCriteriaAutomatically { return !_keepsChoices; }
- (void)setAppliesMediaSelectionCriteriaAutomatically:(BOOL)value { _keepsChoices = !value; }
- (AVPlayerMediaSelectionCriteria *)mediaSelectionCriteriaForMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return _criteria[mediaCharacteristic]; }
- (void)setMediaSelectionCriteria:(AVPlayerMediaSelectionCriteria *)criteria forMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic {
    if (!mediaCharacteristic) REFUSE("invalid parameter not satisfying: mediaCharacteristic != nil");
    _criteria[mediaCharacteristic] = criteria;
    AVPlayerItem *item = self.currentItem;
    if (item.status == AVPlayerItemStatusReadyToPlay) [self applyCriteriaTo:item];
}
- (void)applyCriteriaTo:(AVPlayerItem *)item {
    if (_keepsChoices) return;
    for (NSString *characteristic in _criteria) {
        AVMediaSelectionGroup *group = [item.asset mediaSelectionGroupForMediaCharacteristic:characteristic];
        if (![item.currentMediaSelection mediaSelectionCriteriaCanBeAppliedAutomaticallyToMediaSelectionGroup:group]) continue;
        AVPlayerMediaSelectionCriteria *criteria = _criteria[characteristic];
        NSArray *options = group.options;
        if (criteria.principalMediaCharacteristics) options = [AVMediaSelectionGroup mediaSelectionOptionsFromArray:options withMediaCharacteristics:criteria.principalMediaCharacteristics];
        if (criteria.preferredLanguages.count) options = [AVMediaSelectionGroup mediaSelectionOptionsFromArray:options filteredAndSortedAccordingToPreferredLanguages:criteria.preferredLanguages];
        if (criteria.preferredMediaCharacteristics.count) {
            NSArray *better = [AVMediaSelectionGroup mediaSelectionOptionsFromArray:options withMediaCharacteristics:criteria.preferredMediaCharacteristics];
            if (better.count) options = better;
        }
        if (options.count) [item selectMediaOption:options.firstObject inMediaSelectionGroup:group];
    }
}

- (BOOL)isExternalPlaybackActive { return NO; }
- (BOOL)outputObscuredDueToInsufficientExternalProtection { return NO; }
+ (BOOL)eligibleForHDRPlayback { return NO; }
// Playing isn't coordinated with other devices.
- (AVPlayerPlaybackCoordinator *)playbackCoordinator { return nil; }
static BOOL isObserved;
+ (BOOL)isObservationEnabled { return isObserved; }
+ (void)setObservationEnabled:(BOOL)value { isObserved = value; }
@end

@implementation AVQueuePlayer {
    /// The current item and those that follow it.
    NSMutableArray<AVPlayerItem *> *_line;
    void (^_itemLeft)(AVPlayerItem *);
}
+ (instancetype)queuePlayerWithItems:(NSArray<AVPlayerItem *> *)items { return [[self alloc] initWithItems:items]; }
- (instancetype)init {
    if ((self = [super init])) _line = [NSMutableArray array], self.actionAtItemEnd = AVPlayerActionAtItemEndAdvance;
    return self;
}
- (instancetype)initWithItems:(NSArray<AVPlayerItem *> *)items {
    if ((self = [self init])) for (AVPlayerItem *item in items) [self insertItem:item afterItem:nil];
    return self;
}
- (void (^)(AVPlayerItem *))itemLeft { return _itemLeft; }
- (void)setItemLeft:(void (^)(AVPlayerItem *))value { _itemLeft = [value copy]; }
- (NSArray<AVPlayerItem *> *)items { @synchronized (_line) { return [_line copy]; } }
/// Makes the first one play, and opens the one after it, so that it can follow at once.
- (void)settle {
    NSArray<AVPlayerItem *> *line = self.items;
    if (line.firstObject != self.currentItem) [self take:line.firstObject];
    if (line.count > 1) [line[1] load];
}
- (void)replaceCurrentItemWithPlayerItem:(AVPlayerItem *)item {
    AVPlayerItem *old = self.currentItem;
    if (item == old) return;
    [self claim:item];
    @synchronized (_line) {
        if (old) [_line removeObjectIdenticalTo:old];
        if (item) [_line removeObjectIdenticalTo:item], [_line insertObject:item atIndex:0];
    }
    if (item) [self settle]; else [self take:nil];
}
- (BOOL)canInsertItem:(AVPlayerItem *)item afterItem:(AVPlayerItem *)afterItem {
    AVPlayer *owner = item.player;
    if (!item || (owner && owner != self)) return NO;
    NSArray *line = self.items;
    return [line indexOfObjectIdenticalTo:item] == NSNotFound && (!afterItem || [line indexOfObjectIdenticalTo:afterItem] != NSNotFound);
}
- (void)insertItem:(AVPlayerItem *)item afterItem:(AVPlayerItem *)afterItem {
    if (!item) REFUSE("invalid parameter not satisfying: item != nil");
    [self claim:item];
    @synchronized (_line) {
        if ([_line indexOfObjectIdenticalTo:item] != NSNotFound) {
            [NSException raise:NSInvalidArgumentException format:@"An AVPlayerItem can occupy only one position in a player's queue at a time."];
        }
        NSUInteger place = afterItem ? [_line indexOfObjectIdenticalTo:afterItem] : NSNotFound;
        [_line insertObject:item atIndex:place == NSNotFound ? _line.count : place + 1];
    }
    item.player = self;
    [self settle];
}
- (void)removeItem:(AVPlayerItem *)item {
    @synchronized (_line) {
        if (!item || [_line indexOfObjectIdenticalTo:item] == NSNotFound) return;
        [_line removeObjectIdenticalTo:item];
    }
    if (item != self.currentItem) item.player = nil;
    [self settle];
}
- (void)removeAllItems {
    NSArray<AVPlayerItem *> *line = self.items;
    @synchronized (_line) { [_line removeAllObjects]; }
    for (AVPlayerItem *item in line) if (item != self.currentItem) item.player = nil;
    if (self.currentItem) [self take:nil];
}
- (void)advanceToNextItem { [self advance]; }
- (void)advance {
    AVPlayerItem *item = self.currentItem;
    if (!item) return;
    [self removeItem:item];
    if (_itemLeft) _itemLeft(item);
}
@end

@implementation AVPlayerLooper {
    AVQueuePlayer *_queue;
    NSMutableArray<AVPlayerItem *> *_copies;
    CMTimeRange _range;
    AVPlayerLooperStatus _state;
    NSInteger _count;
}
+ (instancetype)playerLooperWithPlayer:(AVQueuePlayer *)player templateItem:(AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange {
    return [[self alloc] initWithPlayer:player templateItem:itemToLoop timeRange:loopRange];
}
+ (instancetype)playerLooperWithPlayer:(AVQueuePlayer *)player templateItem:(AVPlayerItem *)itemToLoop { return [self playerLooperWithPlayer:player templateItem:itemToLoop timeRange:kCMTimeRangeInvalid]; }
- (instancetype)initWithPlayer:(AVQueuePlayer *)player templateItem:(AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange {
    return [self initWithPlayer:player templateItem:itemToLoop timeRange:loopRange existingItemsOrdering:AVPlayerLooperItemOrderingLoopingItemsPrecedeExistingItems];
}
- (instancetype)initWithPlayer:(AVQueuePlayer *)player templateItem:(AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange existingItemsOrdering:(AVPlayerLooperItemOrdering)itemOrdering {
    if (!player || !itemToLoop) REFUSE("invalid parameter not satisfying: player != nil && itemToLoop != nil");
    if (CMTIMERANGE_IS_VALID(loopRange) && CMTIMERANGE_IS_EMPTY(loopRange)) REFUSE("loopRange must have a duration greater than zero");
    if (!(self = [super init])) return nil;
    _queue = player, _copies = [NSMutableArray array], _range = loopRange;
    __weak AVPlayerLooper *weak = self;
    AVFXAsync(^{
        // The length has to be known before copies can follow each other.
        AVAsset *asset = itemToLoop.asset;
        (void)asset.tracks;
        dispatch_async(dispatch_get_main_queue(), ^{ [weak fill:itemToLoop first:itemOrdering == AVPlayerLooperItemOrderingLoopingItemsPrecedeExistingItems isUsable:asset.isUsable]; });
    });
    return self;
}
- (void)dealloc { _queue.itemLeft = nil; }
- (void)fill:(AVPlayerItem *)item first:(BOOL)isFirst isUsable:(BOOL)isUsable {
    if (_state != AVPlayerLooperStatusUnknown) return;
    if (!isUsable) {
        CHANGE(@"status", _state = AVPlayerLooperStatusFailed);
        return;
    }
    NSArray<AVPlayerItem *> *others = isFirst ? _queue.items : @[];
    for (AVPlayerItem *other in others) [_queue removeItem:other];
    for (NSInteger index = 0; index < 3; index++) {
        AVPlayerItem *copy = [item copy];
        if (CMTIMERANGE_IS_VALID(_range)) {
            copy.forwardPlaybackEndTime = CMTimeRangeGetEnd(_range);
            [copy seekToTime:_range.start completionHandler:nil];
        }
        [_copies addObject:copy];
        [_queue insertItem:copy afterItem:nil];
    }
    for (AVPlayerItem *other in others) if ([_queue canInsertItem:other afterItem:nil]) [_queue insertItem:other afterItem:nil];
    __weak AVPlayerLooper *weak = self;
    _queue.itemLeft = ^(AVPlayerItem *left) { [weak again:left]; };
    CHANGE(@"status", _state = AVPlayerLooperStatusReady);
}
/// Puts a copy that was played behind the others, at its start.
- (void)again:(AVPlayerItem *)item {
    if (_state != AVPlayerLooperStatusReady || [_copies indexOfObjectIdenticalTo:item] == NSNotFound) return;
    CHANGE(@"loopCount", _count++);
    [item seekToTime:CMTIMERANGE_IS_VALID(_range) ? _range.start : kCMTimeZero completionHandler:nil];
    AVPlayerItem *last;
    for (AVPlayerItem *other in _queue.items) if ([_copies indexOfObjectIdenticalTo:other] != NSNotFound) last = other;
    if ([_queue canInsertItem:item afterItem:last]) [_queue insertItem:item afterItem:last];
}
- (AVPlayerLooperStatus)status { return _state; }
- (NSError *)error { return _state == AVPlayerLooperStatusFailed ? AVFXError(AVErrorUnknown, 0, nil) : nil; }
- (void)disableLooping {
    if (_state == AVPlayerLooperStatusCancelled) return;
    CHANGE(@"status", _state = AVPlayerLooperStatusCancelled);
    _queue.itemLeft = nil;
}
- (NSInteger)loopCount { return _count; }
- (NSArray<AVPlayerItem *> *)loopingPlayerItems { return [_copies copy]; }
@end

@implementation AVPlayerMediaSelectionCriteria {
    NSArray *_languages, *_preferred, *_principal;
}
- (instancetype)initWithPreferredLanguages:(NSArray<NSString *> *)preferredLanguages preferredMediaCharacteristics:(NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics {
    return [self initWithPrincipalMediaCharacteristics:nil preferredLanguages:preferredLanguages preferredMediaCharacteristics:preferredMediaCharacteristics];
}
- (instancetype)initWithPrincipalMediaCharacteristics:(NSArray<AVMediaCharacteristic> *)principalMediaCharacteristics preferredLanguages:(NSArray<NSString *> *)preferredLanguages
                       preferredMediaCharacteristics:(NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics {
    if ((self = [super init])) _principal = [principalMediaCharacteristics copy], _languages = [preferredLanguages copy], _preferred = [preferredMediaCharacteristics copy];
    return self;
}
- (NSArray<NSString *> *)preferredLanguages { return _languages; }
- (NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics { return _preferred; }
- (NSArray<AVMediaCharacteristic> *)principalMediaCharacteristics { return _principal; }
@end

@implementation AVRouteDetector {
    BOOL _isOn;
}
// There is only the way through this device.
- (BOOL)isRouteDetectionEnabled { return _isOn; }
- (void)setRouteDetectionEnabled:(BOOL)value { _isOn = value; }
- (BOOL)multipleRoutesDetected { return NO; }
@end
