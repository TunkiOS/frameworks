#import "Objects.h"

@implementation CFNClient {
    void (*_release)(void *);
}
- (instancetype)initWithContext:(const void *)context {
    if ((self = [super init]) && context) {
        const CFStreamClientContext *given = context;
        _info = given->info;
        // What the function returns is what the callbacks get.
        if (_info && given->retain) _info = given->retain(_info);
        _release = given->release;
    }
    return self;
}
- (void)dealloc { if (_info && _release) _release(_info); }
@end

@implementation CFNMailbox {
    NSMutableArray<dispatch_block_t> *_blocks;
    /// Pairs of a run loop and a mode.
    NSMutableArray<NSArray *> *_places;
    CFRunLoopSourceRef _source;
}
static void Deliver(void *info) {
    CFNMailbox *mailbox = (__bridge CFNMailbox *)info;
    NSArray<dispatch_block_t> *blocks;
    @synchronized (mailbox) {
        blocks = mailbox->_blocks;
        mailbox->_blocks = [NSMutableArray array];
    }
    for (dispatch_block_t block in blocks) block();
}
- (instancetype)init {
    if ((self = [super init])) {
        _blocks = [NSMutableArray array];
        _places = [NSMutableArray array];
        CFRunLoopSourceContext context = {.info = (__bridge void *)self, .retain = CFRetain, .release = CFRelease, .perform = Deliver};
        _source = CFRunLoopSourceCreate(NULL, 0, &context);
    }
    return self;
}
- (void)dealloc { CFRelease(_source); }
- (void)close { CFRunLoopSourceInvalidate(_source); }
- (void)addTo:(CFRunLoopRef)loop mode:(CFRunLoopMode)mode {
    NSArray *place = @[(__bridge id)loop, (__bridge NSString *)mode];
    @synchronized (self) { if (![_places containsObject:place]) [_places addObject:place]; }
    CFRunLoopAddSource(loop, _source, mode);
    CFRunLoopWakeUp(loop);
}
- (void)removeFrom:(CFRunLoopRef)loop mode:(CFRunLoopMode)mode {
    @synchronized (self) { [_places removeObject:@[(__bridge id)loop, (__bridge NSString *)mode]]; }
    CFRunLoopRemoveSource(loop, _source, mode);
}
- (void)scheduleIfNeeded {
    @synchronized (self) { if (_places.count) return; }
    [self addTo:CFRunLoopGetCurrent() mode:kCFRunLoopDefaultMode];
}
- (void)post:(dispatch_block_t)block {
    NSArray<NSArray *> *places;
    @synchronized (self) {
        [_blocks addObject:block];
        places = [_places copy];
    }
    CFRunLoopSourceSignal(_source);
    for (NSArray *place in places) CFRunLoopWakeUp((__bridge CFRunLoopRef)place[0]);
}
@end
