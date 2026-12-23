#import "Internal.h"

@implementation NSURLSessionTask {
    NSUInteger _taskIdentifier;
    NSURLSession *_session;
    NSURLRequest *_originalRequest;
    NSProgress *_progress, *_sending, *_receiving;
    NSUUID *_uuid;
    // On CFNQueue.
    BOOL _hasBegun, _isFinished, _hasToldMetrics;
    NSDate *_started;
    /// What the delegate has yet to take.
    NSUInteger _undelivered;
    BOOL _isCongested;
}
@synthesize currentRequest = _currentRequest, response = _response, error = _error, state = _state, countOfBytesSent = _countOfBytesSent, countOfBytesReceived = _countOfBytesReceived,
    countOfBytesExpectedToSend = _countOfBytesExpectedToSend, countOfBytesExpectedToReceive = _countOfBytesExpectedToReceive, delegate = _delegate, earliestBeginDate = _earliestBeginDate,
    countOfBytesClientExpectsToSend = _countOfBytesClientExpectsToSend, countOfBytesClientExpectsToReceive = _countOfBytesClientExpectsToReceive, taskDescription = _taskDescription,
    priority = _priority, prefersIncrementalDelivery = _prefersIncrementalDelivery, cfn_load = _load;

- (instancetype)cfn_initWithSession:(NSURLSession *)session identifier:(NSUInteger)identifier request:(NSURLRequest *)request {
    if (!(self = [super init])) return nil;
    _session = session;
    _taskIdentifier = identifier;
    _originalRequest = [request copy];
    _currentRequest = _originalRequest;
    _state = NSURLSessionTaskStateSuspended;
    _priority = NSURLSessionTaskPriorityDefault;
    _prefersIncrementalDelivery = YES;
    _countOfBytesClientExpectsToSend = _countOfBytesClientExpectsToReceive = NSURLSessionTransferSizeUnknown;
    _uuid = NSUUID.UUID;
    // QUIRK: of the progress, 95 parts are for receiving and 5 for sending. Observed on macOS 27.0; the public test pins it.
    _progress = [NSProgress discreteProgressWithTotalUnitCount:100];
    _receiving = [NSProgress progressWithTotalUnitCount:-1 parent:_progress pendingUnitCount:95];
    _sending = [NSProgress progressWithTotalUnitCount:-1 parent:_progress pendingUnitCount:5];
    __weak NSURLSessionTask *weakSelf = self;
    _progress.cancellable = _progress.pausable = YES;
    _progress.cancellationHandler = ^{ [weakSelf cancel]; };
    _progress.pausingHandler = ^{ [weakSelf suspend]; };
    _progress.resumingHandler = ^{ [weakSelf resume]; };
    return self;
}
/// Tasks come from sessions; one made alone does nothing.
- (instancetype)init { return [super init]; }
+ (instancetype)new { return [[self alloc] init]; }
- (id)copyWithZone:(NSZone *)zone { return self; }

- (NSUInteger)taskIdentifier { return _taskIdentifier; }
- (NSURLSession *)cfn_session { return _session; }
- (NSURLRequest *)originalRequest { return _originalRequest; }
- (NSProgress *)progress { return _progress; }
- (BOOL)cfn_isFinished { return _isFinished; }
- (NSString *)cfn_kind { return @"Task"; }
- (NSString *)description { return [NSString stringWithFormat:@"Local%@ <%@>.<%lu>", self.cfn_kind, _uuid.UUIDString, (unsigned long)_taskIdentifier]; }

// MARK: What the program asks for

- (void)resume {
    @synchronized (self) {
        if (_state != NSURLSessionTaskStateSuspended) return;
        self.state = NSURLSessionTaskStateRunning;
    }
    dispatch_async(CFNQueue(), ^{ [self cfn_continue]; });
}
- (void)suspend {
    @synchronized (self) {
        if (_state != NSURLSessionTaskStateRunning) return;
        self.state = NSURLSessionTaskStateSuspended;
    }
    dispatch_async(CFNQueue(), ^{ [self cfn_updateSuspension]; });
}
- (void)cancel {
    @synchronized (self) {
        if (_state != NSURLSessionTaskStateRunning && _state != NSURLSessionTaskStateSuspended) return;
        self.state = NSURLSessionTaskStateCanceling;
    }
    dispatch_async(CFNQueue(), ^{ if (!self->_isFinished) [self cfn_stopWithError:CFNError(NSURLErrorCancelled, self.currentRequest.URL, nil)]; });
}

- (void)cfn_updateSuspension {
    BOOL isSuspended = self.state == NSURLSessionTaskStateSuspended || _isCongested;
    [self cfn_suspensionChanged:isSuspended];
}
- (void)cfn_suspensionChanged:(BOOL)isSuspended { self.cfn_load.isSuspended = isSuspended; }

/// Begins if it hasn't, else goes on.
- (void)cfn_continue {
    if (_isFinished || self.state != NSURLSessionTaskStateRunning) return;
    if (_hasBegun) { [self cfn_updateSuspension]; return; }
    _hasBegun = YES;
    _started = NSDate.date;
    NSTimeInterval limit = _session.cfn_context.configuration.timeoutIntervalForResource;
    __weak NSURLSessionTask *weakSelf = self;
    if (limit > 0) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(MIN(limit, 1e9) * NSEC_PER_SEC)), CFNQueue(), ^{
        NSURLSessionTask *self = weakSelf;
        if (self && !self->_isFinished) [self cfn_stopWithError:CFNError(NSURLErrorTimedOut, self.currentRequest.URL, nil)];
    });
    NSTimeInterval delay = self.earliestBeginDate.timeIntervalSinceNow;
    if (!self.earliestBeginDate || delay <= 0) { [self cfn_begin]; return; }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), CFNQueue(), ^{ if (!self->_isFinished) [self cfn_beginLate]; });
}
/// The time has come: the delegate may change the request, or its mind.
- (void)cfn_beginLate {
    id receiver = [self cfn_receiver:@selector(URLSession:task:willBeginDelayedRequest:completionHandler:)];
    if (!receiver) { [self cfn_begin]; return; }
    [_session cfn_perform:^{
        [receiver URLSession:self->_session task:self willBeginDelayedRequest:self->_originalRequest completionHandler:^(NSURLSessionDelayedRequestDisposition disposition, NSURLRequest *request) {
            dispatch_async(CFNQueue(), ^{
                if (self->_isFinished) return;
                if (disposition == NSURLSessionDelayedRequestCancel) { [self cancel]; return; }
                if (disposition == NSURLSessionDelayedRequestUseNewRequest && request) self.currentRequest = request;
                [self cfn_begin];
            });
        }];
    }];
}
- (void)cfn_begin { [self cfn_startLoad:self.currentRequest]; }
- (void)cfn_startLoad:(NSURLRequest *)request {
    CFNLoad *load = [[CFNLoad alloc] initWithRequest:request context:_session.cfn_context task:self owner:self];
    self.cfn_load = load;
    [self cfn_updateSuspension];
    [load start];
}

- (void)cfn_stopWithError:(NSError *)error {
    if (self.cfn_load) [self.cfn_load cancelWithError:error]; else [self cfn_finishWithError:error telling:nil];
}

// MARK: The end

/// The error, naming the task as well.
- (NSError *)cfn_named:(NSError *)error {
    if (!error) return nil;
    NSMutableDictionary *info = [error.userInfo mutableCopy] ?: [NSMutableDictionary dictionary];
    info[@"_NSURLErrorFailingURLSessionTaskErrorKey"] = self.description;
    info[@"_NSURLErrorRelatedURLSessionTaskErrorKey"] = @[self.description];
    return [NSError errorWithDomain:error.domain code:error.code userInfo:info];
}
- (NSArray<NSURLSessionTaskTransactionMetrics *> *)cfn_transactions { return self.cfn_load.transactions ?: @[]; }

- (void)cfn_tellMetrics {
    if (_hasToldMetrics) return;
    _hasToldMetrics = YES;
    NSURLSessionTaskMetrics *metrics = [NSURLSessionTaskMetrics cfn_metrics];
    metrics.transactionMetrics = [self cfn_transactions];
    // QUIRK: a load that made no requests has one all the same, with nothing filled in. Observed on macOS 27.0; the public test pins it.
    if (metrics.transactionMetrics.count == 0 && self.cfn_load) {
        NSURLSessionTaskTransactionMetrics *transaction = [NSURLSessionTaskTransactionMetrics cfn_metrics];
        transaction.request = self.currentRequest;
        metrics.transactionMetrics = @[transaction];
    }
    metrics.redirectCount = (NSUInteger)self.cfn_load.redirects;
    metrics.taskInterval = [[NSDateInterval alloc] initWithStartDate:_started ?: NSDate.date endDate:NSDate.date];
    id receiver = [self cfn_receiver:@selector(URLSession:task:didFinishCollectingMetrics:)];
    if (receiver) [_session cfn_perform:^{ [receiver URLSession:self->_session task:self didFinishCollectingMetrics:metrics]; }];
}

- (void)cfn_finishWithError:(NSError *)error telling:(dispatch_block_t)last {
    if (_isFinished) return;
    _isFinished = YES;
    error = [self cfn_named:error];
    [self cfn_tellMetrics];
    self.cfn_load = nil;
    if (last) [_session cfn_perform:last];
    [_session cfn_perform:^{
        self.error = error;
        @synchronized (self) { self.state = NSURLSessionTaskStateCompleted; }
        if (!error) for (NSProgress *part in @[self->_sending, self->_receiving]) {
            if (part.totalUnitCount <= 0) part.totalUnitCount = MAX(1, part.completedUnitCount);
            part.completedUnitCount = part.totalUnitCount;
        }
        [self cfn_completeWithError:error];
        // QUIRK: a task lets go of its delegate at the end. Observed on macOS 27.0; the public test pins it.
        self.delegate = nil;
        [self->_session cfn_taskEnded:self];
    }];
}
- (void)cfn_completeWithError:(NSError *)error {
    id receiver = [self cfn_receiver:@selector(URLSession:task:didCompleteWithError:)];
    [receiver URLSession:_session task:self didCompleteWithError:error];
}

// MARK: Telling the delegate

- (id)cfn_receiver:(SEL)selector {
    id own = self.delegate, session = _session.delegate;
    return [own respondsToSelector:selector] ? own : [session respondsToSelector:selector] ? session : nil;
}

/// Gives data to the delegate. The load waits while there is too much that it hasn't taken.
- (void)cfn_deliver:(NSUInteger)length with:(dispatch_block_t)block {
    _undelivered += length;
    if (_undelivered > 1 << 20 && !_isCongested) { _isCongested = YES; [self cfn_updateSuspension]; }
    [_session cfn_perform:^{
        block();
        dispatch_async(CFNQueue(), ^{
            self->_undelivered -= length;
            if (self->_undelivered <= 1 << 19 && self->_isCongested) { self->_isCongested = NO; [self cfn_updateSuspension]; }
        });
    }];
}

/// The challenges about a connection go to the session's method, and the others to the task's.
/// QUIRK: without the task's method the others get the default handling. Observed on macOS 27.0; the public test pins it.
- (void)cfn_challenge:(NSURLAuthenticationChallenge *)challenge answer:(CFNChallengeAnswer)answer {
    BOOL isAboutConnection = [@[NSURLAuthenticationMethodServerTrust, NSURLAuthenticationMethodClientCertificate, NSURLAuthenticationMethodNTLM, NSURLAuthenticationMethodNegotiate]
        containsObject:challenge.protectionSpace.authenticationMethod];
    id<NSURLSessionDelegate> delegate = _session.delegate;
    BOOL asksSession = isAboutConnection && [delegate respondsToSelector:@selector(URLSession:didReceiveChallenge:completionHandler:)];
    id receiver = [self cfn_receiver:@selector(URLSession:task:didReceiveChallenge:completionHandler:)];
    if (!asksSession && !receiver) { answer(NSURLSessionAuthChallengePerformDefaultHandling, nil); return; }
    [_session cfn_perform:^{
        if (asksSession) [delegate URLSession:self->_session didReceiveChallenge:challenge completionHandler:answer];
        else [receiver URLSession:self->_session task:self didReceiveChallenge:challenge completionHandler:answer];
    }];
}

- (void)load:(CFNLoad *)load didChangeRequest:(NSURLRequest *)request { self.currentRequest = request; }
- (void)load:(CFNLoad *)load willRedirect:(NSURLResponse *)response toRequest:(NSURLRequest *)request answer:(void (^)(NSURLRequest *))answer {
    id receiver = [self cfn_receiver:@selector(URLSession:task:willPerformHTTPRedirection:newRequest:completionHandler:)];
    if (!receiver) { answer(request); return; }
    [_session cfn_perform:^{ [receiver URLSession:self->_session task:self willPerformHTTPRedirection:(NSHTTPURLResponse *)response newRequest:request completionHandler:answer]; }];
}
- (void)load:(CFNLoad *)load didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge {
    [self cfn_challenge:challenge answer:^(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential) {
        id<NSURLAuthenticationChallengeSender> sender = challenge.sender;
        switch (disposition) {
            case NSURLSessionAuthChallengeUseCredential:
                if (credential) [sender useCredential:credential forAuthenticationChallenge:challenge]; else [sender continueWithoutCredentialForAuthenticationChallenge:challenge];
                break;
            case NSURLSessionAuthChallengePerformDefaultHandling:
                // A sender of the program's may not know the newer methods.
                if ([sender respondsToSelector:@selector(performDefaultHandlingForAuthenticationChallenge:)]) [sender performDefaultHandlingForAuthenticationChallenge:challenge];
                else [sender continueWithoutCredentialForAuthenticationChallenge:challenge];
                break;
            case NSURLSessionAuthChallengeCancelAuthenticationChallenge: [sender cancelAuthenticationChallenge:challenge]; break;
            case NSURLSessionAuthChallengeRejectProtectionSpace:
                if ([sender respondsToSelector:@selector(rejectProtectionSpaceAndContinueWithChallenge:)]) [sender rejectProtectionSpaceAndContinueWithChallenge:challenge];
                else [sender continueWithoutCredentialForAuthenticationChallenge:challenge];
                break;
        }
    }];
}
- (void)load:(CFNLoad *)load didReceiveResponse:(NSURLResponse *)response answer:(void (^)(NSURLSessionResponseDisposition))answer {
    [self cfn_took:response];
    answer(NSURLSessionResponseAllow);
}
- (void)cfn_took:(NSURLResponse *)response {
    self.response = response;
    self.countOfBytesReceived = 0;
    self.countOfBytesExpectedToReceive = response.expectedContentLength;
    if (response.expectedContentLength > 0) _receiving.totalUnitCount = response.expectedContentLength;
}
- (void)load:(CFNLoad *)load didReceiveData:(NSData *)data { [self cfn_count:(int64_t)data.length]; }
- (void)cfn_count:(int64_t)length {
    self.countOfBytesReceived += length;
    if (_receiving.totalUnitCount > 0) _receiving.completedUnitCount = MIN(self.countOfBytesReceived, _receiving.totalUnitCount);
}
- (void)load:(CFNLoad *)load willCache:(NSCachedURLResponse *)response answer:(void (^)(NSCachedURLResponse *))answer { answer(nil); }
- (void)load:(CFNLoad *)load didSend:(int64_t)count total:(int64_t)total expected:(int64_t)expected {
    self.countOfBytesSent = total;
    self.countOfBytesExpectedToSend = expected;
    if (expected > 0) { _sending.totalUnitCount = expected; _sending.completedUnitCount = total; }
    id receiver = [self cfn_receiver:@selector(URLSession:task:didSendBodyData:totalBytesSent:totalBytesExpectedToSend:)];
    if (receiver) [_session cfn_perform:^{ [receiver URLSession:self->_session task:self didSendBodyData:count totalBytesSent:total totalBytesExpectedToSend:expected]; }];
}
- (void)load:(CFNLoad *)load needsBody:(void (^)(NSInputStream *))answer {
    id receiver = [self cfn_receiver:@selector(URLSession:task:needNewBodyStream:)];
    if (!receiver) { answer(nil); return; }
    [_session cfn_perform:^{ [receiver URLSession:self->_session task:self needNewBodyStream:answer]; }];
}
- (void)load:(CFNLoad *)load didReceiveInformational:(NSHTTPURLResponse *)response {
    id receiver = [self cfn_receiver:@selector(URLSession:task:didReceiveInformationalResponse:)];
    if (receiver) [_session cfn_perform:^{ [receiver URLSession:self->_session task:self didReceiveInformationalResponse:response]; }];
}
- (void)loadIsWaiting:(CFNLoad *)load {
    id receiver = [self cfn_receiver:@selector(URLSession:taskIsWaitingForConnectivity:)];
    if (receiver) [_session cfn_perform:^{ [receiver URLSession:self->_session taskIsWaitingForConnectivity:self]; }];
}
- (void)load:(CFNLoad *)load didFinishWithError:(NSError *)error { [self cfn_finishWithError:error telling:nil]; }
@end

// MARK: - Data

@implementation NSURLSessionDataTask {
    /// The body, for the completion handler.
    NSMutableData *_received;
}
@synthesize cfn_handler = _handler;
- (instancetype)init { return [super init]; }
+ (instancetype)new { return [[self alloc] init]; }
- (NSString *)cfn_kind { return @"DataTask"; }

- (void)load:(CFNLoad *)load didReceiveResponse:(NSURLResponse *)response answer:(void (^)(NSURLSessionResponseDisposition))answer {
    [self cfn_took:response];
    if (self.cfn_handler) { _received = [NSMutableData data]; answer(NSURLSessionResponseAllow); return; }
    id receiver = [self cfn_receiver:@selector(URLSession:dataTask:didReceiveResponse:completionHandler:)];
    if (!receiver) { answer(NSURLSessionResponseAllow); return; }
    NSURLSession *session = self.cfn_session;
    [session cfn_perform:^{
        [receiver URLSession:session dataTask:self didReceiveResponse:response completionHandler:^(NSURLSessionResponseDisposition disposition) {
            // The task that takes over has to be there before the load goes on.
            if (disposition == NSURLSessionResponseBecomeDownload) dispatch_async(CFNQueue(), ^{ if (!self.cfn_isFinished) [self cfn_becomeDownload]; });
            answer(disposition);
        }];
    }];
}
/// QUIRK: the download has the number of the task it was, which isn't told that it is over. Observed on macOS 27.0; the public test pins
/// it.
- (void)cfn_becomeDownload {
    NSURLSession *session = self.cfn_session;
    NSURLSessionDownloadTask *download = [[NSURLSessionDownloadTask alloc] cfn_initWithSession:session identifier:self.taskIdentifier request:self.originalRequest];
    [session cfn_replace:self with:download];
    [download cfn_takeOver:self];
    id receiver = [self cfn_receiver:@selector(URLSession:dataTask:didBecomeDownloadTask:)];
    if (receiver) [session cfn_perform:^{ [receiver URLSession:session dataTask:self didBecomeDownloadTask:download]; }];
}
- (void)load:(CFNLoad *)load didReceiveData:(NSData *)data {
    [self cfn_count:(int64_t)data.length];
    if (_handler) { [_received appendData:data]; return; }
    id receiver = [self cfn_receiver:@selector(URLSession:dataTask:didReceiveData:)];
    NSURLSession *session = self.cfn_session;
    if (receiver) [self cfn_deliver:data.length with:^{ [receiver URLSession:session dataTask:self didReceiveData:data]; }];
}
- (void)load:(CFNLoad *)load willCache:(NSCachedURLResponse *)response answer:(void (^)(NSCachedURLResponse *))answer {
    id receiver = _handler ? nil : [self cfn_receiver:@selector(URLSession:dataTask:willCacheResponse:completionHandler:)];
    if (!receiver) { answer(response); return; }
    NSURLSession *session = self.cfn_session;
    [session cfn_perform:^{ [receiver URLSession:session dataTask:self willCacheResponse:response completionHandler:answer]; }];
}
- (void)cfn_completeWithError:(NSError *)error {
    void (^handler)(NSData *, NSURLResponse *, NSError *) = self.cfn_handler;
    self.cfn_handler = nil;
    if (!handler) { [super cfn_completeWithError:error]; return; }
    // QUIRK: a failure gives neither the data nor the response. Observed on macOS 27.0; the public test pins it.
    if (error) handler(nil, nil, error); else handler(_received ?: [NSData data], self.response, nil);
    _received = nil;
}
@end

@implementation NSURLSessionUploadTask
@synthesize cfn_body = _body, cfn_file = _file, cfn_isStreamed = _isStreamed;
- (instancetype)init { return [super init]; }
+ (instancetype)new { return [[self alloc] init]; }
- (NSString *)cfn_kind { return @"UploadTask"; }
- (void)cfn_begin {
    NSMutableURLRequest *request = [self.currentRequest mutableCopy];
    NSNumber *size = nil;
    if (_body) request.HTTPBody = _body;
    else if (_file) {
        // QUIRK: a file that isn't there is an empty body. Observed on macOS 27.0; the public test pins it.
        [_file getResourceValue:&size forKey:NSURLFileSizeKey error:NULL];
        if (size.unsignedLongLongValue > 0) request.HTTPBodyStream = [NSInputStream inputStreamWithURL:_file]; else request.HTTPBody = [NSData data];
        [request setValue:size.stringValue ?: @"0" forHTTPHeaderField:@"Content-Length"];
    } else if (_isStreamed) request.HTTPBodyStream = [NSInputStream inputStreamWithData:NSData.data];
    NSURLRequest *made = [request copy];
    // The stream is asked for when it is time to send it, so the one in the request counts as used.
    if (_isStreamed) [made cfn_bodyStream];
    [self cfn_startLoad:made];
}
- (void)load:(CFNLoad *)load needsBody:(void (^)(NSInputStream *))answer { if (_file) answer([NSInputStream inputStreamWithURL:_file]); else [super load:load needsBody:answer]; }
/// An upload can't be gone on with here, so there is no data.
- (void)cancelByProducingResumeData:(void (^)(NSData *))completionHandler {
    [self cancel];
    [self.cfn_session cfn_perform:^{ completionHandler(nil); }];
}
@end

// MARK: - Downloads

@implementation NSURLSessionDownloadTask {
    /// What resume data holds: `URL`, `Path`, `Offset` and `Validator`.
    NSDictionary *_resumed;
    BOOL _isUnreadable;
    NSString *_path;
    NSFileHandle *_file;
    int64_t _written;
    void (^_resumeHandler)(NSData *);
}
@synthesize cfn_handler = _handler;
- (instancetype)init { return [super init]; }
+ (instancetype)new { return [[self alloc] init]; }
- (NSString *)cfn_kind { return @"DownloadTask"; }

- (instancetype)cfn_initWithSession:(NSURLSession *)session identifier:(NSUInteger)identifier resumeData:(NSData *)data {
    NSDictionary *info = data ? [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL] : nil;
    BOOL isReadable = [info isKindOfClass:NSDictionary.class] && [info[@"URL"] isKindOfClass:NSString.class] && [info[@"Path"] isKindOfClass:NSString.class]
        && [info[@"Offset"] isKindOfClass:NSNumber.class] && [info[@"Validator"] isKindOfClass:NSString.class];
    // The file is one of this library's: resume data doesn't choose what is written to.
    isReadable = isReadable && [[info[@"Path"] lastPathComponent] hasPrefix:@"CFNetworkDownload_"];
    NSURL *url = isReadable ? [NSURL URLWithString:info[@"URL"]] : nil;
    NSMutableURLRequest *request = url ? [NSMutableURLRequest requestWithURL:url] : [NSMutableURLRequest new];
    if ([info isKindOfClass:NSDictionary.class] && isReadable && [info[@"Fields"] isKindOfClass:NSDictionary.class]) request.allHTTPHeaderFields = info[@"Fields"];
    if ((self = [self cfn_initWithSession:session identifier:identifier request:request])) {
        _resumed = isReadable ? info : nil;
        _isUnreadable = !isReadable;
    }
    return self;
}
- (void)cfn_begin {
    if (_isUnreadable) { [self cfn_finishWithError:CFNError(NSURLErrorUnsupportedURL, nil, nil) telling:nil]; return; }
    NSNumber *size = nil;
    // The file is in the program's own folder for temporary files, whatever the data says.
    NSString *path = _resumed ? [NSTemporaryDirectory() stringByAppendingPathComponent:[_resumed[@"Path"] lastPathComponent]] : nil;
    if (path) [[NSURL fileURLWithPath:path] getResourceValue:&size forKey:NSURLFileSizeKey error:NULL];
    if (!size || size.longLongValue < [_resumed[@"Offset"] longLongValue] || [_resumed[@"Offset"] longLongValue] <= 0) { _resumed = nil; [super cfn_begin]; return; }
    _path = path;
    NSMutableURLRequest *request = [self.currentRequest mutableCopy];
    [request setValue:[NSString stringWithFormat:@"bytes=%@-", _resumed[@"Offset"]] forHTTPHeaderField:@"Range"];
    [request setValue:_resumed[@"Validator"] forHTTPHeaderField:@"If-Range"];
    [self cfn_startLoad:request];
}
- (void)cfn_takeOver:(NSURLSessionDataTask *)task {
    CFNLoad *load = task.cfn_load;
    self.currentRequest = task.currentRequest;
    self.state = task.state;
    self.delegate = task.delegate;
    self.taskDescription = task.taskDescription;
    self.cfn_load = load;
    load.owner = self;
    task.cfn_load = nil;
    [self cfn_open:task.response];
}

/// Makes the file, or goes on with the one from before if the server sends the rest of it.
- (void)cfn_open:(NSURLResponse *)response {
    [self cfn_took:response];
    NSHTTPURLResponse *http = [response isKindOfClass:NSHTTPURLResponse.class] ? (NSHTTPURLResponse *)response : nil;
    int64_t offset = [_resumed[@"Offset"] longLongValue];
    [_file closeFile];
    _written = 0;
    NSString *range = [http valueForHTTPHeaderField:@"Content-Range"];
    if (_resumed && http.statusCode == 206 && [range hasPrefix:[NSString stringWithFormat:@"bytes %lld-", offset]]) {
        _file = [NSFileHandle fileHandleForWritingAtPath:_path];
        [_file truncateFileAtOffset:(unsigned long long)offset];
        _written = offset;
        int64_t total = response.expectedContentLength >= 0 ? response.expectedContentLength + offset : NSURLSessionTransferSizeUnknown;
        self.countOfBytesReceived = offset;
        self.countOfBytesExpectedToReceive = total;
        NSURLSession *session = self.cfn_session;
        id receiver = [self cfn_receiver:@selector(URLSession:downloadTask:didResumeAtOffset:expectedTotalBytes:)];
        if (receiver) [session cfn_perform:^{ [receiver URLSession:session downloadTask:self didResumeAtOffset:offset expectedTotalBytes:total]; }];
        return;
    }
    if (_path) [NSFileManager.defaultManager removeItemAtPath:_path error:NULL];
    char *name = strdup([NSTemporaryDirectory() stringByAppendingPathComponent:@"CFNetworkDownload_XXXXXX.tmp"].fileSystemRepresentation);
    int descriptor = mkstemps(name, 4);
    _path = descriptor >= 0 ? [NSFileManager.defaultManager stringWithFileSystemRepresentation:name length:strlen(name)] : nil;
    _file = descriptor >= 0 ? [[NSFileHandle alloc] initWithFileDescriptor:descriptor closeOnDealloc:YES] : nil;
    free(name);
}
- (void)load:(CFNLoad *)load didReceiveResponse:(NSURLResponse *)response answer:(void (^)(NSURLSessionResponseDisposition))answer {
    [self cfn_open:response];
    answer(NSURLSessionResponseAllow);
}
- (void)load:(CFNLoad *)load didReceiveData:(NSData *)data {
    NSError *error = nil;
    if (!_file) { [load cancelWithError:CFNError(NSURLErrorCannotCreateFile, self.currentRequest.URL, nil)]; return; }
    if (![_file writeData:data error:&error]) { [load cancelWithError:CFNError(NSURLErrorCannotWriteToFile, self.currentRequest.URL, error)]; return; }
    [self cfn_count:(int64_t)data.length];
    int64_t count = (int64_t)data.length, total = _written += count, expected = self.countOfBytesExpectedToReceive;
    id receiver = _handler ? nil : [self cfn_receiver:@selector(URLSession:downloadTask:didWriteData:totalBytesWritten:totalBytesExpectedToWrite:)];
    NSURLSession *session = self.cfn_session;
    if (receiver) [self cfn_deliver:data.length with:^{ [receiver URLSession:session downloadTask:self didWriteData:count totalBytesWritten:total totalBytesExpectedToWrite:expected]; }];
}

/// What another task needs to go on: nil unless the server says how to know that the file is still the same.
- (NSData *)cfn_resumeData {
    if (_resumed && !self.response) return [NSPropertyListSerialization dataWithPropertyList:_resumed format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL];
    NSHTTPURLResponse *response = [self.response isKindOfClass:NSHTTPURLResponse.class] ? (NSHTTPURLResponse *)self.response : nil;
    NSString *tag = [response valueForHTTPHeaderField:@"ETag"], *validator = tag && ![tag hasPrefix:@"W/"] ? tag : [response valueForHTTPHeaderField:@"Last-Modified"];
    if (_written == 0 || !_path || !validator || (response.statusCode != 200 && response.statusCode != 206)) return nil;
    if (![self.currentRequest.HTTPMethod isEqual:@"GET"] || [[response valueForHTTPHeaderField:@"Accept-Ranges"].lowercaseString isEqual:@"none"]) return nil;
    NSDictionary *info = @{@"URL": self.currentRequest.URL.absoluteString, @"Path": _path, @"Offset": @(_written), @"Validator": validator, @"Fields": self.originalRequest.allHTTPHeaderFields ?: @{}};
    return [NSPropertyListSerialization dataWithPropertyList:info format:NSPropertyListXMLFormat_v1_0 options:0 error:NULL];
}
- (void)cancelByProducingResumeData:(void (^)(NSData *))completionHandler {
    dispatch_async(CFNQueue(), ^{
        if (self.cfn_isFinished) { [self.cfn_session cfn_perform:^{ completionHandler(nil); }]; return; }
        self->_resumeHandler = completionHandler;
        [self cancel];
    });
}

- (void)load:(CFNLoad *)load didFinishWithError:(NSError *)error { [self cfn_finishWithError:error telling:nil]; }
- (void)cfn_finishWithError:(NSError *)error telling:(dispatch_block_t)last {
    if (self.cfn_isFinished) return;
    [_file closeFile];
    _file = nil;
    NSURLSession *session = self.cfn_session;
    NSString *path = _path;
    if (!error) {
        if (!path) [self cfn_open:self.response ?: [NSURLResponse new]];
        NSURL *location = [NSURL fileURLWithPath:_path ?: @"/dev/null"];
        if (_handler) { [super cfn_finishWithError:nil telling:nil]; return; }
        id receiver = [self cfn_receiver:@selector(URLSession:downloadTask:didFinishDownloadingToURL:)];
        // The file is the program's to move while it is told, and then it goes.
        [super cfn_finishWithError:nil telling:^{
            [receiver URLSession:session downloadTask:self didFinishDownloadingToURL:location];
            [NSFileManager.defaultManager removeItemAtURL:location error:NULL];
        }];
        return;
    }
    NSData *data = [self cfn_resumeData];
    void (^handler)(NSData *) = _resumeHandler;
    _resumeHandler = nil;
    if (data) {
        NSMutableDictionary *info = [error.userInfo mutableCopy];
        info[NSURLSessionDownloadTaskResumeData] = data;
        error = [NSError errorWithDomain:error.domain code:error.code userInfo:info];
    } else if (path) [NSFileManager.defaultManager removeItemAtPath:path error:NULL];
    if (handler) [session cfn_perform:^{ handler(data); }];
    [super cfn_finishWithError:error telling:nil];
}
- (void)cfn_completeWithError:(NSError *)error {
    void (^handler)(NSURL *, NSURLResponse *, NSError *) = self.cfn_handler;
    self.cfn_handler = nil;
    if (!handler) { [super cfn_completeWithError:error]; return; }
    if (error) { handler(nil, nil, error); return; }
    handler([NSURL fileURLWithPath:_path ?: @"/dev/null"], self.response, nil);
    if (_path) [NSFileManager.defaultManager removeItemAtPath:_path error:NULL];
}
@end
