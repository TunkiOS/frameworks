// CVDisplayLink: calls a program in time for each picture that a display shows.
#import "Internal.h"
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#import <CoreGraphics/CoreGraphics.h>
#import <OpenGL/OpenGL.h>
#import <mach/mach_time.h>
#import <pthread.h>

// Display links are the subject here, whatever newer systems offer.
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

/// One time that a link runs. Its thread keeps it, and the link stops it at last.
HIDDEN @interface CVXRun : NSObject
@end

@implementation CVXRun {
    @public
    pthread_mutex_t _calling;
    pthread_t _thread;
    CVDisplayLinkOutputCallback _callback;
    CVDisplayLinkOutputHandler _handler;
    void *_context;
    CVXClock *_clock;
    __unsafe_unretained id _link;
    _Atomic(BOOL) _isStopped;
}

- (void)dealloc { pthread_mutex_destroy(&_calling); }

static CVTimeStamp Stamp(uint64_t time, int64_t period) {
    CVTimeStamp stamp = {0};
    stamp.videoTimeScale = (int32_t)CVGetHostClockFrequency();
    stamp.videoTime = (int64_t)time;
    stamp.hostTime = time;
    stamp.rateScalar = 1;
    stamp.videoRefreshPeriod = period;
    stamp.flags = kCVTimeStampVideoHostTimeValid | kCVTimeStampVideoRefreshPeriodValid | kCVTimeStampRateScalarValid;
    return stamp;
}

static void *Run(void *argument) {
    CVXRun *run = CFBridgingRelease(argument);
    pthread_setname_np("CVDisplayLink");
    while (!run->_isStopped) @autoreleasepool {
        mach_wait_until([run->_clock refreshAfter:mach_absolute_time()]);
        pthread_mutex_lock(&run->_calling);
        if (!run->_isStopped) {
            // The thread may wake late: the picture is for the refresh after now, not after the one it waited for.
            uint64_t time = mach_absolute_time();
            CVTimeStamp now = Stamp(time, run->_clock.period), output = Stamp([run->_clock refreshAfter:time], run->_clock.period);
            CVOptionFlags flags = 0;
            CVDisplayLinkRef link = (__bridge CVDisplayLinkRef)run->_link;
            if (run->_handler) run->_handler(link, &now, &output, 0, &flags);
            else run->_callback(link, &now, &output, 0, &flags, run->_context);
        }
        pthread_mutex_unlock(&run->_calling);
    }
    return NULL;
}

- (BOOL)start {
    pthread_mutex_init(&_calling, NULL);
    pthread_attr_t attributes;
    pthread_attr_init(&attributes);
    pthread_attr_setdetachstate(&attributes, PTHREAD_CREATE_DETACHED);
    pthread_attr_set_qos_class_np(&attributes, QOS_CLASS_USER_INTERACTIVE, 0);
    void *kept = (void *)CFBridgingRetain(self);
    // The thread waits until its number is written.
    pthread_mutex_lock(&_calling);
    BOOL isRunning = pthread_create(&_thread, &attributes, Run, kept) == 0;
    pthread_mutex_unlock(&_calling);
    if (!isRunning) CFRelease(kept);
    pthread_attr_destroy(&attributes);
    return isRunning;
}

/// Returns when the program is no longer called, unless it is the call itself that stops.
- (void)stop {
    _isStopped = YES;
    if (pthread_equal(pthread_self(), _thread)) return;
    pthread_mutex_lock(&_calling);
    pthread_mutex_unlock(&_calling);
}
@end

HIDDEN @interface CVXDisplayLink : NSObject
@end

@implementation CVXDisplayLink {
    @public
    os_unfair_lock _lock;
    CGDirectDisplayID _display;
    CVXClock *_clock;
    CVXRun *_run;
    CVDisplayLinkOutputCallback _callback;
    CVDisplayLinkOutputHandler _handler;
    void *_context;
}

- (CFTypeID)_cfTypeID { return CVDisplayLinkGetTypeID(); }

- (instancetype)initWithDisplay:(CGDirectDisplayID)display {
    if ((self = [super init])) {
        _lock = OS_UNFAIR_LOCK_INIT;
        [self setDisplay:display];
    }
    return self;
}

- (void)dealloc { [_run stop]; }

- (void)setDisplay:(CGDirectDisplayID)display {
    CGDisplayModeRef mode = CGDisplayCopyDisplayMode(display ?: CGMainDisplayID());
    CVXClock *clock = [[CVXClock alloc] initWithRate:mode ? CGDisplayModeGetRefreshRate(mode) : 0 frequency:CVGetHostClockFrequency()];
    if (mode) CGDisplayModeRelease(mode);
    os_unfair_lock_lock(&_lock);
    _display = display;
    _clock = clock;
    os_unfair_lock_unlock(&_lock);
}

- (CVXClock *)clock {
    os_unfair_lock_lock(&_lock);
    CVXClock *clock = _clock;
    os_unfair_lock_unlock(&_lock);
    return clock;
}

- (BOOL)isRunning {
    os_unfair_lock_lock(&_lock);
    BOOL isRunning = _run != nil;
    os_unfair_lock_unlock(&_lock);
    return isRunning;
}

- (void)setCallback:(CVDisplayLinkOutputCallback)callback context:(void *)context handler:(CVDisplayLinkOutputHandler)handler {
    os_unfair_lock_lock(&_lock);
    _callback = callback;
    _context = context;
    _handler = [handler copy];
    os_unfair_lock_unlock(&_lock);
}

- (CVReturn)start {
    CVReturn result = kCVReturnSuccess;
    os_unfair_lock_lock(&_lock);
    if (_run) result = kCVReturnDisplayLinkAlreadyRunning;
    else if (!_callback && !_handler) result = kCVReturnDisplayLinkCallbacksNotSet;
    else {
        CVXRun *run = [CVXRun new];
        run->_callback = _callback;
        run->_handler = _handler;
        run->_context = _context;
        run->_clock = _clock;
        run->_link = self;
        if ([run start]) _run = run;
        else result = kCVReturnError;
    }
    os_unfair_lock_unlock(&_lock);
    return result;
}

- (CVReturn)stop {
    os_unfair_lock_lock(&_lock);
    CVXRun *run = _run;
    _run = nil;
    os_unfair_lock_unlock(&_lock);
    [run stop];
    return run ? kCVReturnSuccess : kCVReturnDisplayLinkNotRunning;
}

- (NSString *)description { return [NSString stringWithFormat:@"<CVDisplayLink %p currentDisplayID=%u>", self, _display]; }
@end

/// A time in ticks of the host's clock.
static CVTime Time(int64_t value) { return (CVTime){value, (int32_t)CVGetHostClockFrequency(), 0}; }

NS_RETURNS_RETAINED static CVXDisplayLink *Link(CVDisplayLinkRef link) { return CVXObject(link, CVXDisplayLink.class); }

/// Whether there is such a display. 0 stands for the main one, whichever it is.
static BOOL IsDisplay(CGDirectDisplayID display) {
    if (!display || display == CGMainDisplayID()) return YES;
    CGDirectDisplayID displays[64];
    uint32_t count = 0;
    if (CGGetOnlineDisplayList(64, displays, &count) != kCGErrorSuccess) return NO;
    for (uint32_t index = 0; index < count; index++) if (displays[index] == display) return YES;
    return NO;
}

CFTypeID CVDisplayLinkGetTypeID(void) {
    static CFTypeID type;
    return CVXType("CVDisplayLink", &type);
}
CVDisplayLinkRef CVDisplayLinkRetain(CVDisplayLinkRef link) { return link ? (CVDisplayLinkRef)CFRetain(link) : NULL; }

void CVDisplayLinkRelease(CVDisplayLinkRef link) {
    if (link) CFRelease(link);
}

CVReturn CVDisplayLinkCreateWithCGDisplay(CGDirectDisplayID display, CVDisplayLinkRef *out) {
    if (!out) return kCVReturnInvalidArgument;
    *out = NULL;
    if (!IsDisplay(display)) return kCVReturnInvalidDisplay;
    *out = (CVDisplayLinkRef)CFBridgingRetain([[CVXDisplayLink alloc] initWithDisplay:display]);
    return kCVReturnSuccess;
}

CVReturn CVDisplayLinkCreateWithActiveCGDisplays(CVDisplayLinkRef *out) { return CVDisplayLinkCreateWithCGDisplay(CGMainDisplayID(), out); }

CVReturn CVDisplayLinkCreateWithCGDisplays(CGDirectDisplayID *displays, CFIndex count, CVDisplayLinkRef *out) {
    return displays && count > 0 ? CVDisplayLinkCreateWithCGDisplay(displays[0], out) : kCVReturnInvalidArgument;
}

CVReturn CVDisplayLinkCreateWithOpenGLDisplayMask(CGOpenGLDisplayMask mask, CVDisplayLinkRef *out) {
    CGDirectDisplayID display = mask ? CGOpenGLDisplayMaskToDisplayID(mask) : kCGNullDirectDisplay;
    return display ? CVDisplayLinkCreateWithCGDisplay(display, out) : kCVReturnInvalidArgument;
}

CVReturn CVDisplayLinkSetCurrentCGDisplay(CVDisplayLinkRef link, CGDirectDisplayID display) {
    CVXDisplayLink *object = Link(link);
    if (!object) return kCVReturnInvalidArgument;
    if (!IsDisplay(display)) return kCVReturnInvalidDisplay;
    [object setDisplay:display];
    return kCVReturnSuccess;
}

CVReturn CVDisplayLinkSetCurrentCGDisplayFromOpenGLContext(CVDisplayLinkRef link, CGLContextObj context, CGLPixelFormatObj format) {
    GLint screen = 0, mask = 0;
    if (!Link(link) || !context || !format) return kCVReturnInvalidArgument;
    if (CGLGetVirtualScreen(context, &screen) != kCGLNoError || CGLDescribePixelFormat(format, screen, kCGLPFADisplayMask, &mask) != kCGLNoError)
        return kCVReturnInvalidArgument;
    return CVDisplayLinkSetCurrentCGDisplay(link, CGOpenGLDisplayMaskToDisplayID((CGOpenGLDisplayMask)mask));
}

CGDirectDisplayID CVDisplayLinkGetCurrentCGDisplay(CVDisplayLinkRef link) {
    CVXDisplayLink *object = Link(link);
    return object ? object->_display : kCGNullDirectDisplay;
}

CVReturn CVDisplayLinkSetOutputCallback(CVDisplayLinkRef link, CVDisplayLinkOutputCallback callback, void *context) {
    if (!Link(link)) return kCVReturnInvalidArgument;
    [Link(link) setCallback:callback context:context handler:nil];
    return kCVReturnSuccess;
}

CVReturn CVDisplayLinkSetOutputHandler(CVDisplayLinkRef link, CVDisplayLinkOutputHandler handler) {
    if (!Link(link)) return kCVReturnInvalidArgument;
    [Link(link) setCallback:NULL context:NULL handler:handler];
    return kCVReturnSuccess;
}

CVReturn CVDisplayLinkStart(CVDisplayLinkRef link) { return Link(link) ? [Link(link) start] : kCVReturnInvalidArgument; }
CVReturn CVDisplayLinkStop(CVDisplayLinkRef link) { return Link(link) ? [Link(link) stop] : kCVReturnInvalidArgument; }
Boolean CVDisplayLinkIsRunning(CVDisplayLinkRef link) { return Link(link).isRunning; }

CVTime CVDisplayLinkGetNominalOutputVideoRefreshPeriod(CVDisplayLinkRef link) {
    CVXDisplayLink *object = Link(link);
    return object ? Time(object.clock.period) : kCVIndefiniteTime;
}

CVTime CVDisplayLinkGetOutputVideoLatency(CVDisplayLinkRef link) {
    return Link(link) ? kCVZeroTime : kCVIndefiniteTime;
}

double CVDisplayLinkGetActualOutputVideoRefreshPeriod(CVDisplayLinkRef link) {
    CVXDisplayLink *object = Link(link);
    return object.isRunning ? object.clock.period / CVGetHostClockFrequency() : 0;
}

CVReturn CVDisplayLinkGetCurrentTime(CVDisplayLinkRef link, CVTimeStamp *out) {
    CVXDisplayLink *object = Link(link);
    if (!object || !out) return kCVReturnInvalidArgument;
    if (!object.isRunning) return kCVReturnDisplayLinkNotRunning;
    *out = Stamp(mach_absolute_time(), object.clock.period);
    return kCVReturnSuccess;
}

// The two clocks of a link here are one: the time of a picture is the host's time when it is shown.
CVReturn CVDisplayLinkTranslateTime(CVDisplayLinkRef link, const CVTimeStamp *in, CVTimeStamp *out) {
    if (!Link(link) || !in || !out) return kCVReturnInvalidArgument;
    double frequency = CVGetHostClockFrequency();
    uint64_t time;
    if (in->flags & kCVTimeStampHostTimeValid) time = in->hostTime;
    else if (in->flags & kCVTimeStampVideoTimeValid && in->videoTimeScale > 0)
        time = in->videoTimeScale == (int32_t)frequency ? (uint64_t)in->videoTime : (uint64_t)(in->videoTime * (frequency / in->videoTimeScale));
    else return kCVReturnInvalidArgument;
    CVTimeStamp all = Stamp(time, [Link(link) clock].period);
    if (out->flags & kCVTimeStampVideoTimeValid) {
        out->videoTime = all.videoTime;
        out->videoTimeScale = all.videoTimeScale;
    }
    if (out->flags & kCVTimeStampHostTimeValid) out->hostTime = all.hostTime;
    if (out->flags & kCVTimeStampRateScalarValid) out->rateScalar = all.rateScalar;
    if (out->flags & kCVTimeStampVideoRefreshPeriodValid) out->videoRefreshPeriod = all.videoRefreshPeriod;
    return kCVReturnSuccess;
}
#endif
