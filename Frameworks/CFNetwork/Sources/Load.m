#import "Internal.h"

/// The thread the programs' own protocols run on. Some use timers or an NSURLConnection, so it has a run loop.
static NSThread *ProtocolThread(void);

HIDDEN @interface CFNProtocolThread : NSThread
@end
@implementation CFNProtocolThread
- (void)main {
    [[NSRunLoop currentRunLoop] addPort:[NSPort port] forMode:NSDefaultRunLoopMode];
    while (true) @autoreleasepool { [[NSRunLoop currentRunLoop] runMode:NSDefaultRunLoopMode beforeDate:NSDate.distantFuture]; }
}
- (void)run:(dispatch_block_t)block { block(); }
@end
static NSThread *ProtocolThread(void) {
    static CFNProtocolThread *thread;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        thread = [CFNProtocolThread new];
        thread.name = @"URL protocols";
        [thread start];
    });
    return thread;
}

static BOOL IsBuiltIn(Class class) { return [class isSubclassOfClass:CFNProtocol.class]; }
/// Runs a block where the protocols of a class run.
static void Run(BOOL isBuiltIn, dispatch_block_t block) {
    if (isBuiltIn) dispatch_async(CFNQueue(), block);
    else [ProtocolThread() performSelector:@selector(run:) onThread:ProtocolThread() withObject:[block copy] waitUntilDone:NO];
}

@implementation CFNLoad {
    __weak NSURLSessionTask *_task;
    BOOL _isForTask;
    NSURLProtocol *_protocol;
    /// What the owner hasn't been told yet.
    NSMutableArray<dispatch_block_t> *_events;
    BOOL _isWaitingForAnswer, _isTelling, _isFinished, _isStarted;
    NSURLResponse *_response;
    NSURLCacheStoragePolicy _storagePolicy;
    /// The body so far, while it may still go in the cache.
    NSMutableData *_body;
    NSDate *_received;
}

static NSMutableSet<CFNLoad *> *Running;

- (instancetype)initWithRequest:(NSURLRequest *)request context:(CFNContext *)context task:(NSURLSessionTask *)task owner:(id<CFNLoadOwner>)owner {
    if ((self = [super init])) {
        _request = [request copy];
        _context = context;
        _task = task;
        _isForTask = task != nil;
        _owner = owner;
        _events = [NSMutableArray array];
        _transactions = [NSMutableArray array];
        _cancelledChallengeCode = NSURLErrorCancelled;
    }
    return self;
}

- (void)start {
    if (_isStarted || _isFinished) return;
    _isStarted = YES;
    if (!Running) Running = [NSMutableSet set];
    [Running addObject:self];
    [self load:_request];
}

/// Finds the protocol for a request and starts it.
- (void)load:(NSURLRequest *)request {
    _request = request;
    NSString *scheme = request.URL.scheme.lowercaseString;
    if ([scheme isEqual:@"http"] || [scheme isEqual:@"https"]) {
        // The configuration's fields are for those the request doesn't have.
        NSMutableURLRequest *filled = nil;
        for (NSString *name in _context.configuration.HTTPAdditionalHeaders) {
            if ([request valueForHTTPHeaderField:name]) continue;
            if (!filled) filled = [request mutableCopy];
            [filled setValue:[_context.configuration.HTTPAdditionalHeaders[name] description] forHTTPHeaderField:name];
        }
        if (filled) _request = request = [filled copy];
    }
    // QUIRK: the classes here are asked last, whether the configuration lists them or not. Observed on macOS 27.0; the public test pins it.
    NSArray<Class> *classes = [_context.configuration.protocolClasses ?: @[] arrayByAddingObjectsFromArray:CFNBuiltInClasses()];
    [_owner load:self didChangeRequest:request];
    if (_context.usesRegisteredClasses) classes = [CFNRegisteredClasses() arrayByAddingObjectsFromArray:classes];
    BOOL areBuiltIn = YES;
    for (Class class in classes) areBuiltIn = areBuiltIn && IsBuiltIn(class);
    NSURLSessionTask *task = _task;
    Run(areBuiltIn, ^{
        for (Class class in classes) {
            if (!(self->_isForTask && task && !IsBuiltIn(class) ? [class canInitWithTask:task] : [class canInitWithRequest:request])) continue;
            NSURLRequest *canonical = [[class canonicalRequestForRequest:request] copy] ?: request;
            NSURLProtocol *protocol = task && !IsBuiltIn(class) ? [[class alloc] initWithTask:task cachedResponse:nil client:self] : [[class alloc] initWithRequest:canonical cachedResponse:nil client:self];
            dispatch_async(CFNQueue(), ^{
                if (self->_isFinished) return;
                self->_request = canonical;
                if (canonical != request) [self->_owner load:self didChangeRequest:canonical];
                self->_protocol = protocol;
                Run(IsBuiltIn(class), ^{ [protocol startLoading]; });
            });
            return;
        }
        dispatch_async(CFNQueue(), ^{ [self finishWithError:CFNError(NSURLErrorUnsupportedURL, request.URL, nil)]; });
    });
}

- (void)stopProtocol {
    NSURLProtocol *protocol = _protocol;
    _protocol = nil;
    if (protocol) Run(IsBuiltIn(protocol.class), ^{ [protocol stopLoading]; });
}

// MARK: Telling the owner

- (void)enqueue:(dispatch_block_t)event {
    if (_isFinished) return;
    [_events addObject:event];
    [self tell];
}
- (void)tell {
    if (_isTelling) return;
    _isTelling = YES;
    while (!_isWaitingForAnswer && !_isSuspended && !_isFinished && _events.count) {
        dispatch_block_t event = _events.firstObject;
        [_events removeObjectAtIndex:0];
        event();
    }
    _isTelling = NO;
}
/// Holds back the events until the block it gives has been called, on any thread. The block works once.
- (void (^)(dispatch_block_t))waitForAnswer {
    _isWaitingForAnswer = YES;
    __block BOOL isAnswered = NO;
    return ^(dispatch_block_t then) {
        dispatch_async(CFNQueue(), ^{
            if (isAnswered) return;
            isAnswered = YES;
            self->_isWaitingForAnswer = NO;
            if (self->_isFinished) return;
            then();
            [self tell];
        });
    };
}
- (void)setIsSuspended:(BOOL)isSuspended {
    _isSuspended = isSuspended;
    [self tell];
}
- (BOOL)isHeld { return _isWaitingForAnswer || _isSuspended; }
- (void)whenReady:(dispatch_block_t)block { [self enqueue:block]; }

- (void)finishWithError:(NSError *)error {
    if (_isFinished) return;
    _isFinished = YES;
    [_events removeAllObjects];
    [self stopProtocol];
    _body = nil;
    id<CFNLoadOwner> owner = _owner;
    _owner = nil;
    [owner load:self didFinishWithError:error];
    [Running removeObject:self];
}
- (void)cancelWithError:(NSError *)error { [self finishWithError:error]; }

/// Runs a block for what a protocol says, unless the protocol isn't the one that loads any more.
- (void)from:(NSURLProtocol *)protocol do:(dispatch_block_t)block {
    dispatch_async(CFNQueue(), ^{ if (protocol == self->_protocol) [self enqueue:block]; });
}

// MARK: The client of protocols

- (void)URLProtocol:(NSURLProtocol *)protocol wasRedirectedToRequest:(NSURLRequest *)request redirectResponse:(NSURLResponse *)redirectResponse {
    request = [request copy];
    [self from:protocol do:^{
        if (self->_redirects >= CFNRedirectLimit()) { [self finishWithError:CFNError(NSURLErrorHTTPTooManyRedirects, self->_request.URL, nil)]; return; }
        void (^answered)(dispatch_block_t) = [self waitForAnswer];
        [self->_owner load:self willRedirect:redirectResponse toRequest:request answer:^(NSURLRequest *chosen) {
            answered(^{
                if (chosen) {
                    self->_redirects++;
                    [self stopProtocol];
                    [self load:[chosen copy]];
                } else if ([protocol isKindOfClass:CFNProtocol.class]) [(CFNProtocol *)protocol refuseRedirect];
                else {
                    [self URLProtocol:protocol didReceiveResponse:redirectResponse cacheStoragePolicy:NSURLCacheStorageNotAllowed];
                    [self URLProtocolDidFinishLoading:protocol];
                }
            });
        }];
    }];
}

- (void)URLProtocol:(NSURLProtocol *)protocol cachedResponseIsValid:(NSCachedURLResponse *)cachedResponse {
    [self URLProtocol:protocol didReceiveResponse:cachedResponse.response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    [self URLProtocol:protocol didLoadData:cachedResponse.data];
    [self URLProtocolDidFinishLoading:protocol];
}

- (void)URLProtocol:(NSURLProtocol *)protocol didReceiveResponse:(NSURLResponse *)response cacheStoragePolicy:(NSURLCacheStoragePolicy)policy {
    [self from:protocol do:^{
        self->_response = response;
        self->_storagePolicy = policy;
        self->_received = NSDate.date;
        self->_body = [self isOfferedToCache] ? [NSMutableData data] : nil;
        void (^answered)(dispatch_block_t) = [self waitForAnswer];
        [self->_owner load:self didReceiveResponse:response answer:^(NSURLSessionResponseDisposition disposition) {
            answered(^{
                if (disposition == NSURLSessionResponseCancel || disposition == NSURLSessionResponseBecomeStream) [self finishWithError:CFNError(NSURLErrorCancelled, self->_request.URL, nil)];
            });
        }];
    }];
}

- (void)URLProtocol:(NSURLProtocol *)protocol didLoadData:(NSData *)data {
    data = [data copy];
    if (data.length == 0) return;
    [self from:protocol do:^{
        if (self->_body.length + data.length > MAX(self.cache.memoryCapacity, self.cache.diskCapacity) / 20) self->_body = nil;
        [self->_body appendData:data];
        [self->_owner load:self didReceiveData:data];
    }];
}

- (void)URLProtocolDidFinishLoading:(NSURLProtocol *)protocol {
    [self from:protocol do:^{
        if (!self->_body) { [self finishWithError:nil]; return; }
        NSCachedURLResponse *made = [[NSCachedURLResponse alloc] initWithResponse:self->_response data:self->_body userInfo:nil storagePolicy:self->_storagePolicy];
        NSURLRequest *request = self->_request;
        void (^answered)(dispatch_block_t) = [self waitForAnswer];
        [self->_owner load:self willCache:made answer:^(NSCachedURLResponse *chosen) {
            answered(^{
                NSHTTPURLResponse *response = (NSHTTPURLResponse *)self->_response;
                if (chosen && !self.isFromCache && CFNCacheOffers(request.HTTPMethod, response.statusCode, request.allHTTPHeaderFields, response.allHeaderFields, YES)) {
                    chosen.cfn_date = self->_received;
                    chosen.cfn_requestFields = request.allHTTPHeaderFields;
                    [self.cache storeCachedResponse:chosen forRequest:request];
                }
                [self finishWithError:nil];
            });
        }];
    }];
}

- (void)URLProtocol:(NSURLProtocol *)protocol didFailWithError:(NSError *)error {
    [self from:protocol do:^{ [self finishWithError:error ?: CFNError(NSURLErrorUnknown, self->_request.URL, nil)]; }];
}

- (void)URLProtocol:(NSURLProtocol *)protocol didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge {
    [self from:protocol do:^{ [self->_owner load:self didReceiveChallenge:challenge]; }];
}
- (void)URLProtocol:(NSURLProtocol *)protocol didCancelAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge {
    [self from:protocol do:^{ [self finishWithError:CFNError(self.cancelledChallengeCode, self->_request.URL, nil)]; }];
}

- (NSURLCache *)cache { return _context.configuration.URLCache; }
/// Only what HTTP gives is stored, and the owner is asked first.
- (BOOL)isOfferedToCache {
    if (!self.cache || _storagePolicy == NSURLCacheStorageNotAllowed || ![_response isKindOfClass:NSHTTPURLResponse.class]) return NO;
    NSHTTPURLResponse *response = (NSHTTPURLResponse *)_response;
    return CFNCacheOffers(_request.HTTPMethod, response.statusCode, _request.allHTTPHeaderFields, response.allHeaderFields, NO);
}

// MARK: For the protocols here

- (void)didSend:(int64_t)count total:(int64_t)total expected:(int64_t)expected { [self enqueue:^{ [self->_owner load:self didSend:count total:total expected:expected]; }]; }
- (void)needsBody:(void (^)(NSInputStream *))answer {
    [self enqueue:^{
        void (^answered)(dispatch_block_t) = [self waitForAnswer];
        [self->_owner load:self needsBody:^(NSInputStream *stream) { answered(^{ answer(stream); }); }];
    }];
}
- (void)didReceiveInformational:(NSHTTPURLResponse *)response { [self enqueue:^{ [self->_owner load:self didReceiveInformational:response]; }]; }
- (void)isWaiting { [self enqueue:^{ [self->_owner loadIsWaiting:self]; }]; }
@end
