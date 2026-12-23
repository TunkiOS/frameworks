#import "Internal.h"

@implementation AVFXWatch {
@package
    CMTime _interval;
    NSArray<NSValue *> *_times;
    dispatch_queue_t _queue;
    void (^_periodic)(CMTime);
    void (^_boundary)(void);
    /// Which interval the time was in when it was last looked at.
    double _place;
}
- (instancetype)initEvery:(CMTime)interval queue:(dispatch_queue_t)queue block:(void (^)(CMTime))block {
    if ((self = [super init])) _interval = interval, _queue = queue ?: dispatch_get_main_queue(), _periodic = [block copy], _place = NAN;
    return self;
}
- (instancetype)initAt:(NSArray<NSValue *> *)times queue:(dispatch_queue_t)queue block:(void (^)(void))block {
    if ((self = [super init])) _times = [times copy], _queue = queue ?: dispatch_get_main_queue(), _boundary = [block copy];
    return self;
}
- (void)tell:(CMTime)time {
    void (^periodic)(CMTime) = _periodic;
    if (periodic) dispatch_async(_queue, ^{ periodic(time); });
    else dispatch_async(_queue, _boundary);
}
/// Time went by from one moment to another.
- (void)from:(CMTime)start to:(CMTime)end {
    if (_periodic) {
        double length = CMTimeGetSeconds(_interval), place = length > 0 ? floor(CMTimeGetSeconds(end) / length) : NAN;
        if (place == _place) return;
        BOOL isFirst = isnan(_place);
        _place = place;
        if (!isFirst) [self tell:end];
        return;
    }
    for (NSValue *value in _times) {
        CMTime time = value.CMTimeValue;
        BOOL isPassed = CMTIME_COMPARE_INLINE(start, <=, end) ? CMTIME_COMPARE_INLINE(start, <, time) && CMTIME_COMPARE_INLINE(time, <=, end)
            : CMTIME_COMPARE_INLINE(end, <=, time) && CMTIME_COMPARE_INLINE(time, <, start);
        if (isPassed) return [self tell:end];
    }
}
@end

@implementation AVFXWatches {
    CMTime (^_time)(void);
    NSMutableArray<AVFXWatch *> *_watches;
    dispatch_queue_t _queue;
    dispatch_source_t _timer;
    CMTime _last;
    BOOL _isRunning;
}
- (instancetype)initWithTime:(CMTime (^)(void))time {
    if ((self = [super init])) _time = [time copy], _watches = [NSMutableArray array], _queue = dispatch_queue_create("AVFoundation.time", NULL), _last = kCMTimeInvalid;
    return self;
}
- (void)dealloc { if (_timer) dispatch_source_cancel(_timer); }
- (id)add:(AVFXWatch *)watch {
    dispatch_sync(_queue, ^{
        [self->_watches addObject:watch];
        [self schedule];
    });
    return watch;
}
- (BOOL)remove:(id)watch {
    __block BOOL isThere;
    dispatch_sync(_queue, ^{
        NSUInteger index = [self->_watches indexOfObjectIdenticalTo:watch];
        isThere = index != NSNotFound;
        if (isThere) [self->_watches removeObjectAtIndex:index];
        [self schedule];
    });
    return isThere;
}
/// Looks at the time as often as the watches need it, only while it runs and somebody watches.
- (void)schedule {
    BOOL isNeeded = _isRunning && _watches.count;
    if (isNeeded == (_timer != nil)) return;
    if (!isNeeded) {
        dispatch_source_cancel(_timer);
        _timer = nil;
        return;
    }
    _last = _time();
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, _queue);
    dispatch_source_set_timer(_timer, DISPATCH_TIME_NOW, 4 * NSEC_PER_MSEC, NSEC_PER_MSEC);
    __weak AVFXWatches *weak = self;
    dispatch_source_set_event_handler(_timer, ^{ [weak look]; });
    dispatch_resume(_timer);
}
- (void)look {
    CMTime now = _time(), last = _last;
    _last = now;
    if (!CMTIME_IS_NUMERIC(now) || !CMTIME_IS_NUMERIC(last)) return;
    for (AVFXWatch *watch in [_watches copy]) [watch from:last to:now];
}
- (void)run:(BOOL)isRunning {
    dispatch_async(_queue, ^{
        self->_isRunning = isRunning;
        [self schedule];
    });
}
- (void)jump {
    dispatch_async(_queue, ^{
        CMTime now = self->_time();
        self->_last = now;
        if (!CMTIME_IS_NUMERIC(now)) return;
        for (AVFXWatch *watch in [self->_watches copy]) {
            if (!watch->_periodic) continue;
            double length = CMTimeGetSeconds(watch->_interval);
            watch->_place = length > 0 ? floor(CMTimeGetSeconds(now) / length) : NAN;
            [watch tell:now];
        }
    });
}
@end

@implementation AVFXFeeder {
    BOOL (^_hasRoom)(void);
    dispatch_queue_t _queue;
    dispatch_block_t _block;
    BOOL _isAsking;
}
- (instancetype)initWithRoom:(BOOL (^)(void))hasRoom {
    if ((self = [super init])) _hasRoom = [hasRoom copy];
    return self;
}
- (BOOL)ask:(dispatch_block_t)block on:(dispatch_queue_t)queue {
    @synchronized (self) {
        if (_block) return NO;
        _queue = queue, _block = [block copy];
    }
    [self wake];
    return YES;
}
- (void)stop { @synchronized (self) { _block = nil; } }
- (void)wake {
    dispatch_queue_t queue;
    if (!_hasRoom()) return;
    @synchronized (self) {
        if (!_block || _isAsking) return;
        _isAsking = YES, queue = _queue;
    }
    dispatch_async(queue, ^{
        dispatch_block_t block;
        @synchronized (self) { block = self->_block; }
        if (block) block();
        @synchronized (self) { self->_isAsking = NO; }
        // One that had nothing yet though there is room is asked again a little later.
        if (block && self->_hasRoom()) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_MSEC), queue, ^{ [self wake]; });
    });
}
@end
