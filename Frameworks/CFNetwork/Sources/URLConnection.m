#import "Internal.h"

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

/// What a connection holds: its load, and where its delegate is told.
HIDDEN @interface NSURLConnectionInternal : NSObject <CFNLoadOwner> {
@public
    /// Kept until the connection is over, as is its delegate.
    NSURLConnection *_connection;
    id _delegate;
    NSURLRequest *_original;
    CFNLoad *_load;
    BOOL _isStarted, _isOver;
    NSOperationQueue *_queue;
    /// Each run loop, with its modes.
    NSMapTable<NSRunLoop *, NSMutableSet<NSRunLoopMode> *> *_loops;
    NSMutableArray<dispatch_block_t> *_pending;
}
@property (copy) NSURLRequest *current;
@end

@implementation NSURLConnectionInternal
- (instancetype)init {
    if ((self = [super init])) {
        _loops = [NSMapTable strongToStrongObjectsMapTable];
        _pending = [NSMutableArray array];
    }
    return self;
}

// MARK: Where the delegate is told

- (void)perform:(dispatch_block_t)block {
    NSOperationQueue *queue;
    @synchronized (self) {
        if (_isOver) return;
        queue = _queue;
        if (!queue) [_pending addObject:block];
    }
    if (queue) { [queue addOperationWithBlock:^{ if (![self isOver]) block(); }]; return; }
    [self wake];
}
/// Has the run loops do what is pending; the first to come round does it.
- (void)wake {
    @synchronized (self) {
        if (_pending.count == 0) return;
        for (NSRunLoop *loop in _loops) {
            CFRunLoopRef reference = loop.getCFRunLoop;
            CFRunLoopPerformBlock(reference, (__bridge CFArrayRef)[_loops objectForKey:loop].allObjects, ^{ [self performPending]; });
            CFRunLoopWakeUp(reference);
        }
    }
}
- (void)performPending {
    while (YES) {
        dispatch_block_t block;
        @synchronized (self) {
            block = _isOver ? nil : _pending.firstObject;
            if (!block) return;
            [_pending removeObjectAtIndex:0];
        }
        block();
    }
}
- (BOOL)isOver { @synchronized (self) { return _isOver; } }
/// Nothing more is told, and the delegate is let go.
- (void)over {
    @synchronized (self) {
        _isOver = YES;
        [_pending removeAllObjects];
        [_loops removeAllObjects];
        _delegate = nil;
        _connection = nil;
    }
}

- (BOOL)asks:(SEL)selector { return [_delegate respondsToSelector:selector]; }

// MARK: The load

/// QUIRK: the delegate is asked about the first request too, with no response. Observed on macOS 27.0; the public test pins it.
- (void)start {
    @synchronized (self) {
        if (_isStarted || _isOver) return;
        _isStarted = YES;
        if (_loops.count == 0 && !_queue) [_loops setObject:[NSMutableSet setWithObject:NSDefaultRunLoopMode] forKey:NSRunLoop.currentRunLoop];
    }
    if (![self asks:@selector(connection:willSendRequest:redirectResponse:)]) { [self load:_original]; return; }
    NSURLRequest *request = _original;
    [self perform:^{
        NSURLRequest *chosen = [self->_delegate connection:self->_connection willSendRequest:request redirectResponse:nil];
        if (chosen) [self load:chosen]; else [self over];
    }];
}
- (void)load:(NSURLRequest *)request {
    dispatch_async(CFNQueue(), ^{
        if ([self isOver]) return;
        self->_load = [[CFNLoad alloc] initWithRequest:request context:CFNContext.sharedContext task:nil owner:self];
        // QUIRK: here a cancelled challenge has an error of its own. Observed on macOS 27.0; the public test pins it.
        self->_load.cancelledChallengeCode = NSURLErrorUserCancelledAuthentication;
        [self->_load start];
    });
}
- (void)cancel {
    [self over];
    dispatch_async(CFNQueue(), ^{ [self->_load cancelWithError:CFNError(NSURLErrorCancelled, nil, nil)]; self->_load = nil; });
}

- (void)load:(CFNLoad *)load didChangeRequest:(NSURLRequest *)request { self.current = request; }
- (void)load:(CFNLoad *)load willRedirect:(NSURLResponse *)response toRequest:(NSURLRequest *)request answer:(void (^)(NSURLRequest *))answer {
    if (![self asks:@selector(connection:willSendRequest:redirectResponse:)]) { answer(request); return; }
    [self perform:^{ answer([self->_delegate connection:self->_connection willSendRequest:request redirectResponse:response]); }];
}
/// Asks with the newest method the delegate has.
- (void)load:(CFNLoad *)load didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge {
    id<NSURLAuthenticationChallengeSender> sender = challenge.sender;
    if ([self asks:@selector(connection:willSendRequestForAuthenticationChallenge:)]) {
        [self perform:^{ [self->_delegate connection:self->_connection willSendRequestForAuthenticationChallenge:challenge]; }];
        return;
    }
    if (![self asks:@selector(connection:didReceiveAuthenticationChallenge:)]) { [self performDefault:challenge]; return; }
    [self perform:^{
        BOOL isAsked = ![self asks:@selector(connection:canAuthenticateAgainstProtectionSpace:)] ? ![challenge.protectionSpace.authenticationMethod isEqual:NSURLAuthenticationMethodServerTrust]
            && ![challenge.protectionSpace.authenticationMethod isEqual:NSURLAuthenticationMethodClientCertificate] : [self->_delegate connection:self->_connection canAuthenticateAgainstProtectionSpace:challenge.protectionSpace];
        if (isAsked) [self->_delegate connection:self->_connection didReceiveAuthenticationChallenge:challenge]; else [sender performDefaultHandlingForAuthenticationChallenge:challenge];
    }];
}
- (void)performDefault:(NSURLAuthenticationChallenge *)challenge {
    id<NSURLAuthenticationChallengeSender> sender = challenge.sender;
    if ([sender respondsToSelector:@selector(performDefaultHandlingForAuthenticationChallenge:)]) [sender performDefaultHandlingForAuthenticationChallenge:challenge];
    else [sender continueWithoutCredentialForAuthenticationChallenge:challenge];
}
- (void)load:(CFNLoad *)load didReceiveResponse:(NSURLResponse *)response answer:(void (^)(NSURLSessionResponseDisposition))answer {
    [self perform:^{
        if ([self asks:@selector(connection:didReceiveResponse:)]) [self->_delegate connection:self->_connection didReceiveResponse:response];
        answer(NSURLSessionResponseAllow);
    }];
}
- (void)load:(CFNLoad *)load didReceiveData:(NSData *)data {
    if ([self asks:@selector(connection:didReceiveData:)]) [self perform:^{ [self->_delegate connection:self->_connection didReceiveData:data]; }];
}
- (void)load:(CFNLoad *)load willCache:(NSCachedURLResponse *)response answer:(void (^)(NSCachedURLResponse *))answer {
    if (![self asks:@selector(connection:willCacheResponse:)]) { answer(response); return; }
    [self perform:^{ answer([self->_delegate connection:self->_connection willCacheResponse:response]); }];
}
- (void)load:(CFNLoad *)load didSend:(int64_t)count total:(int64_t)total expected:(int64_t)expected {
    if (![self asks:@selector(connection:didSendBodyData:totalBytesWritten:totalBytesExpectedToWrite:)]) return;
    [self perform:^{ [self->_delegate connection:self->_connection didSendBodyData:(NSInteger)count totalBytesWritten:(NSInteger)total totalBytesExpectedToWrite:(NSInteger)expected]; }];
}
- (void)load:(CFNLoad *)load needsBody:(void (^)(NSInputStream *))answer {
    if (![self asks:@selector(connection:needNewBodyStream:)]) { answer(nil); return; }
    NSURLRequest *request = load.request;
    [self perform:^{ answer([self->_delegate connection:self->_connection needNewBodyStream:request]); }];
}
- (void)load:(CFNLoad *)load didReceiveInformational:(NSHTTPURLResponse *)response {}
- (void)loadIsWaiting:(CFNLoad *)load {}
- (void)load:(CFNLoad *)load didFinishWithError:(NSError *)error {
    _load = nil;
    [self perform:^{
        id delegate = self->_delegate;
        NSURLConnection *connection = self->_connection;
        [self over];
        if (error) { if ([delegate respondsToSelector:@selector(connection:didFailWithError:)]) [delegate connection:connection didFailWithError:error]; }
        else if ([delegate respondsToSelector:@selector(connectionDidFinishLoading:)]) [delegate connectionDidFinishLoading:connection];
    }];
}
@end

/// Gathers a whole load for a block.
HIDDEN @interface CFNCollector : NSObject <CFNLoadOwner>
+ (void)load:(NSURLRequest *)request then:(void (^)(NSData *data, NSURLResponse *_Nullable response, NSError *_Nullable error))handler;
@end
@implementation CFNCollector {
    void (^_handler)(NSData *, NSURLResponse *, NSError *);
    NSMutableData *_data;
    NSURLResponse *_response;
}
+ (void)load:(NSURLRequest *)request then:(void (^)(NSData *, NSURLResponse *, NSError *))handler {
    CFNCollector *collector = [CFNCollector new];
    collector->_handler = [handler copy];
    collector->_data = [NSMutableData data];
    request = [request copy];
    dispatch_async(CFNQueue(), ^{ [[[CFNLoad alloc] initWithRequest:request context:CFNContext.sharedContext task:nil owner:collector] start]; });
}
- (void)load:(CFNLoad *)load didChangeRequest:(NSURLRequest *)request {}
- (void)load:(CFNLoad *)load willRedirect:(NSURLResponse *)response toRequest:(NSURLRequest *)request answer:(void (^)(NSURLRequest *))answer { answer(request); }
- (void)load:(CFNLoad *)load didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge {
    id<NSURLAuthenticationChallengeSender> sender = challenge.sender;
    if ([sender respondsToSelector:@selector(performDefaultHandlingForAuthenticationChallenge:)]) [sender performDefaultHandlingForAuthenticationChallenge:challenge];
    else [sender continueWithoutCredentialForAuthenticationChallenge:challenge];
}
- (void)load:(CFNLoad *)load didReceiveResponse:(NSURLResponse *)response answer:(void (^)(NSURLSessionResponseDisposition))answer { _response = response; answer(NSURLSessionResponseAllow); }
- (void)load:(CFNLoad *)load didReceiveData:(NSData *)data { [_data appendData:data]; }
- (void)load:(CFNLoad *)load willCache:(NSCachedURLResponse *)response answer:(void (^)(NSCachedURLResponse *))answer { answer(response); }
- (void)load:(CFNLoad *)load didSend:(int64_t)count total:(int64_t)total expected:(int64_t)expected {}
- (void)load:(CFNLoad *)load needsBody:(void (^)(NSInputStream *))answer { answer(nil); }
- (void)load:(CFNLoad *)load didReceiveInformational:(NSHTTPURLResponse *)response {}
- (void)loadIsWaiting:(CFNLoad *)load {}
/// QUIRK: a refusal for want of a password is an error here, which comes with the page but no response. Observed on macOS 27.0; the
/// public test pins it.
- (void)load:(CFNLoad *)load didFinishWithError:(NSError *)error {
    if (!error && [_response isKindOfClass:NSHTTPURLResponse.class] && ((NSHTTPURLResponse *)_response).statusCode == 401) {
        error = CFNError(NSURLErrorUserCancelledAuthentication, load.request.URL, nil);
        _response = nil;
    }
    _handler(_data, _response, error);
    _handler = nil;
}
@end

@implementation NSURLConnection
- (instancetype)initWithRequest:(NSURLRequest *)request delegate:(id)delegate startImmediately:(BOOL)startImmediately {
    if ((self = [super init])) {
        _internal = [NSURLConnectionInternal new];
        _internal->_connection = self;
        _internal->_delegate = delegate;
        _internal->_original = [request copy];
        _internal.current = request;
        // A connection that isn't started may never be, so it doesn't keep itself until then.
        if (startImmediately) [_internal start]; else _internal->_connection = nil;
    }
    return self;
}
- (instancetype)initWithRequest:(NSURLRequest *)request delegate:(id)delegate { return [self initWithRequest:request delegate:delegate startImmediately:YES]; }
+ (NSURLConnection *)connectionWithRequest:(NSURLRequest *)request delegate:(id)delegate { return [[self alloc] initWithRequest:request delegate:delegate]; }
- (NSURLRequest *)originalRequest { return _internal->_original; }
- (NSURLRequest *)currentRequest { return _internal.current; }
- (void)start {
    if (![_internal isOver]) _internal->_connection = self;
    [_internal start];
}
- (void)cancel { [_internal cancel]; }
- (void)scheduleInRunLoop:(NSRunLoop *)aRunLoop forMode:(NSRunLoopMode)mode {
    @synchronized (_internal) {
        if (_internal->_isOver) return;
        NSMutableSet *modes = [_internal->_loops objectForKey:aRunLoop];
        if (modes) [modes addObject:mode]; else [_internal->_loops setObject:[NSMutableSet setWithObject:mode] forKey:aRunLoop];
        _internal->_queue = nil;
    }
    [_internal wake];
}
- (void)unscheduleFromRunLoop:(NSRunLoop *)aRunLoop forMode:(NSRunLoopMode)mode {
    @synchronized (_internal) {
        NSMutableSet *modes = [_internal->_loops objectForKey:aRunLoop];
        [modes removeObject:mode];
        if (modes && modes.count == 0) [_internal->_loops removeObjectForKey:aRunLoop];
    }
}
- (void)setDelegateQueue:(NSOperationQueue *)queue {
    @synchronized (_internal) {
        _internal->_queue = queue;
        if (queue) [_internal->_loops removeAllObjects];
    }
}

/// Whether some protocol takes the request.
+ (BOOL)canHandleRequest:(NSURLRequest *)request {
    // QUIRK: ftp counts too, though it isn't loaded here. Observed on macOS 27.0; the public test pins it.
    if ([request.URL.scheme.lowercaseString isEqual:@"ftp"]) return YES;
    for (Class class in [CFNRegisteredClasses() arrayByAddingObjectsFromArray:CFNBuiltInClasses()]) if ([class canInitWithRequest:request]) return YES;
    return NO;
}

/// Loads a request and waits for the end.
+ (NSData *)sendSynchronousRequest:(NSURLRequest *)request returningResponse:(NSURLResponse **)response error:(NSError **)error {
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    __block NSData *loaded = nil;
    __block NSURLResponse *answer = nil;
    __block NSError *failure = nil;
    [CFNCollector load:request then:^(NSData *data, NSURLResponse *response, NSError *error) {
        loaded = error && error.code != NSURLErrorUserCancelledAuthentication ? nil : data;
        answer = response;
        failure = error;
        dispatch_semaphore_signal(done);
    }];
    dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
    if (response) *response = answer;
    // QUIRK: an error from before is left as it is. Observed on macOS 27.0; the public test pins it.
    if (error && failure) *error = failure;
    return loaded;
}
+ (void)sendAsynchronousRequest:(NSURLRequest *)request queue:(NSOperationQueue *)queue completionHandler:(void (^)(NSURLResponse *, NSData *, NSError *))handler {
    [CFNCollector load:request then:^(NSData *data, NSURLResponse *response, NSError *error) {
        [queue addOperationWithBlock:^{ handler(response, error ? nil : data, error); }];
    }];
}
@end
