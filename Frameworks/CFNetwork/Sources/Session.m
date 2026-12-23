#import "Internal.h"

@implementation NSURLSession {
    /// The settings in use, and a copy for the program, which it may change without effect.
    NSURLSessionConfiguration *_configuration, *_shownConfiguration;
    NSOperationQueue *_delegateQueue;
    id<NSURLSessionDelegate> _delegate;
    CFNContext *_context;
    NSMutableDictionary<NSNumber *, NSURLSessionTask *> *_tasks;
    NSUInteger _lastIdentifier;
    BOOL _isShared, _isInvalid;
}
@synthesize sessionDescription = _sessionDescription;

+ (NSURLSession *)sharedSession {
    static NSURLSession *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        shared = [[NSURLSession alloc] cfn_initWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration delegate:nil queue:nil];
        shared->_isShared = YES;
        // QUIRK: the classes a program registers are asked only by this session and by NSURLConnection. Observed on macOS 27.0; the
        // public test pins it.
        shared->_context.usesRegisteredClasses = YES;
    });
    return shared;
}
+ (NSURLSession *)sessionWithConfiguration:(NSURLSessionConfiguration *)configuration { return [self sessionWithConfiguration:configuration delegate:nil delegateQueue:nil]; }
+ (NSURLSession *)sessionWithConfiguration:(NSURLSessionConfiguration *)configuration delegate:(id<NSURLSessionDelegate>)delegate delegateQueue:(NSOperationQueue *)queue {
    return [[self alloc] cfn_initWithConfiguration:configuration delegate:delegate queue:queue];
}
- (instancetype)cfn_initWithConfiguration:(NSURLSessionConfiguration *)configuration delegate:(id<NSURLSessionDelegate>)delegate queue:(NSOperationQueue *)queue {
    if (!(self = [super init])) return nil;
    _configuration = [configuration copy];
    _shownConfiguration = [configuration copy];
    _delegate = delegate;
    _delegateQueue = queue;
    if (!queue) {
        _delegateQueue = [NSOperationQueue new];
        _delegateQueue.maxConcurrentOperationCount = 1;
        _delegateQueue.name = @"NSURLSession delegate";
    }
    _context = [[CFNContext alloc] initWithConfiguration:_configuration];
    _tasks = [NSMutableDictionary dictionary];
    return self;
}
- (instancetype)init { return [self cfn_initWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration delegate:nil queue:nil]; }
+ (instancetype)new { return [[self alloc] init]; }

- (NSOperationQueue *)delegateQueue { return _delegateQueue; }
- (id<NSURLSessionDelegate>)delegate { @synchronized (self) { return _delegate; } }
- (NSURLSessionConfiguration *)configuration { return _shownConfiguration; }
- (CFNContext *)cfn_context { return _context; }
- (void)cfn_perform:(dispatch_block_t)block { [_delegateQueue addOperationWithBlock:block]; }

// MARK: The end of a session

/// Lets go of the delegate once no task needs it. The shared session doesn't end.
- (void)cfn_endIfDone {
    id<NSURLSessionDelegate> delegate;
    @synchronized (self) {
        if (!_isInvalid || _tasks.count || !_context) return;
        delegate = _delegate;
    }
    CFNContext *context = _context;
    dispatch_async(CFNQueue(), ^{ [context closeConnections]; });
    [self cfn_perform:^{
        @synchronized (self) {
            if (!self->_delegate && delegate) return;
            self->_delegate = nil;
        }
        if ([delegate respondsToSelector:@selector(URLSession:didBecomeInvalidWithError:)]) [delegate URLSession:self didBecomeInvalidWithError:nil];
    }];
}
- (void)finishTasksAndInvalidate {
    @synchronized (self) {
        if (_isShared || _isInvalid) return;
        _isInvalid = YES;
    }
    [self cfn_endIfDone];
}
- (void)invalidateAndCancel {
    NSArray<NSURLSessionTask *> *tasks;
    @synchronized (self) {
        if (_isShared) return;
        if (_isInvalid && _tasks.count == 0) return;
        _isInvalid = YES;
        tasks = _tasks.allValues;
    }
    for (NSURLSessionTask *task in tasks) [task cancel];
    if (tasks.count == 0) [self cfn_endIfDone];
}

/// Empties the cookies, the cache and the passwords, and starts over with new connections.
- (void)resetWithCompletionHandler:(void (^)(void))completionHandler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
        [self->_configuration.HTTPCookieStorage removeCookiesSinceDate:NSDate.distantPast];
        [self->_configuration.URLCache removeAllCachedResponses];
        [self->_configuration.URLCredentialStorage cfn_removeAll];
        [self flushWithCompletionHandler:completionHandler];
    });
}
/// What is kept is written as it changes, so there are only the connections to let go of, and the passwords in use.
- (void)flushWithCompletionHandler:(void (^)(void))completionHandler {
    dispatch_async(CFNQueue(), ^{
        [self->_context closeConnections];
        [self->_context forgetPasswords];
        [self cfn_perform:completionHandler];
    });
}

// MARK: Tasks

- (NSArray<NSURLSessionTask *> *)cfn_tasks {
    @synchronized (self) { return [_tasks.allValues sortedArrayUsingComparator:^(NSURLSessionTask *a, NSURLSessionTask *b) { return [@(a.taskIdentifier) compare:@(b.taskIdentifier)]; }]; }
}
- (void)getAllTasksWithCompletionHandler:(void (^)(NSArray<__kindof NSURLSessionTask *> *))completionHandler {
    NSArray *tasks = [self cfn_tasks];
    [self cfn_perform:^{ completionHandler(tasks); }];
}
- (void)getTasksWithCompletionHandler:(void (^)(NSArray<NSURLSessionDataTask *> *, NSArray<NSURLSessionUploadTask *> *, NSArray<NSURLSessionDownloadTask *> *))completionHandler {
    NSMutableArray *data = [NSMutableArray array], *uploads = [NSMutableArray array], *downloads = [NSMutableArray array];
    for (NSURLSessionTask *task in [self cfn_tasks]) {
        if ([task isKindOfClass:NSURLSessionUploadTask.class]) [uploads addObject:task];
        else if ([task isKindOfClass:NSURLSessionDataTask.class]) [data addObject:task];
        else if ([task isKindOfClass:NSURLSessionDownloadTask.class]) [downloads addObject:task];
    }
    [self cfn_perform:^{ completionHandler(data, uploads, downloads); }];
}
- (void)cfn_taskEnded:(NSURLSessionTask *)task {
    @synchronized (self) { if (_tasks[@(task.taskIdentifier)] == task) [_tasks removeObjectForKey:@(task.taskIdentifier)]; }
    [self cfn_endIfDone];
}
- (void)cfn_replace:(NSURLSessionTask *)task with:(NSURLSessionTask *)other { @synchronized (self) { _tasks[@(task.taskIdentifier)] = other; } }

/// Numbers a new task and tells the delegate of it.
/// QUIRK: the delegate is told at once, on the caller's thread. Observed on macOS 27.0; the public test pins it.
- (id)cfn_add:(NSURLSessionTask *(^)(NSUInteger identifier))make {
    NSURLSessionTask *task;
    @synchronized (self) {
        if (_isInvalid) [NSException raise:NSGenericException format:@"Task created in a session that has been invalidated"];
        task = make(++_lastIdentifier);
        _tasks[@(task.taskIdentifier)] = task;
    }
    id delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(URLSession:didCreateTask:)]) [delegate URLSession:self didCreateTask:task];
    return task;
}
/// A request for a URL, with the configuration's settings.
- (NSURLRequest *)cfn_requestFor:(NSURL *)url { return [NSURLRequest requestWithURL:url cachePolicy:_configuration.requestCachePolicy timeoutInterval:_configuration.timeoutIntervalForRequest]; }

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request { return [self dataTaskWithRequest:request completionHandler:(id _Nonnull)nil]; }
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)url { return [self dataTaskWithRequest:[self cfn_requestFor:url]]; }
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)url completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler { return [self dataTaskWithRequest:[self cfn_requestFor:url] completionHandler:completionHandler]; }
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    return [self cfn_add:^(NSUInteger identifier) {
        NSURLSessionDataTask *task = [[NSURLSessionDataTask alloc] cfn_initWithSession:self identifier:identifier request:request];
        task.cfn_handler = completionHandler;
        return task;
    }];
}

- (NSURLSessionUploadTask *)cfn_upload:(NSURLRequest *)request file:(NSURL *)file data:(NSData *)data isStreamed:(BOOL)isStreamed handler:(void (^)(NSData *, NSURLResponse *, NSError *))handler {
    return [self cfn_add:^(NSUInteger identifier) {
        NSURLSessionUploadTask *task = [[NSURLSessionUploadTask alloc] cfn_initWithSession:self identifier:identifier request:request];
        task.cfn_file = file;
        task.cfn_body = data;
        task.cfn_isStreamed = isStreamed;
        task.cfn_handler = handler;
        return task;
    }];
}
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromFile:(NSURL *)fileURL { return [self cfn_upload:request file:fileURL data:nil isStreamed:NO handler:nil]; }
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromFile:(NSURL *)fileURL completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    return [self cfn_upload:request file:fileURL data:nil isStreamed:NO handler:completionHandler];
}
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)bodyData { return [self cfn_upload:request file:nil data:bodyData isStreamed:NO handler:nil]; }
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)bodyData completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    return [self cfn_upload:request file:nil data:bodyData isStreamed:NO handler:completionHandler];
}
- (NSURLSessionUploadTask *)uploadTaskWithStreamedRequest:(NSURLRequest *)request { return [self cfn_upload:request file:nil data:nil isStreamed:YES handler:nil]; }
/// No upload gives data to resume with, so there is nothing to go on with here: the task fails, having no URL.
- (NSURLSessionUploadTask *)uploadTaskWithResumeData:(NSData *)resumeData { return [self cfn_upload:[NSURLRequest new] file:nil data:nil isStreamed:NO handler:nil]; }
- (NSURLSessionUploadTask *)uploadTaskWithResumeData:(NSData *)resumeData completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    return [self cfn_upload:[NSURLRequest new] file:nil data:nil isStreamed:NO handler:completionHandler];
}

- (NSURLSessionDownloadTask *)downloadTaskWithRequest:(NSURLRequest *)request { return [self downloadTaskWithRequest:request completionHandler:(id _Nonnull)nil]; }
- (NSURLSessionDownloadTask *)downloadTaskWithURL:(NSURL *)url { return [self downloadTaskWithRequest:[self cfn_requestFor:url]]; }
- (NSURLSessionDownloadTask *)downloadTaskWithURL:(NSURL *)url completionHandler:(void (^)(NSURL *, NSURLResponse *, NSError *))completionHandler { return [self downloadTaskWithRequest:[self cfn_requestFor:url] completionHandler:completionHandler]; }
- (NSURLSessionDownloadTask *)downloadTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSURL *, NSURLResponse *, NSError *))completionHandler {
    return [self cfn_add:^(NSUInteger identifier) {
        NSURLSessionDownloadTask *task = [[NSURLSessionDownloadTask alloc] cfn_initWithSession:self identifier:identifier request:request];
        task.cfn_handler = completionHandler;
        return task;
    }];
}
- (NSURLSessionDownloadTask *)downloadTaskWithResumeData:(NSData *)resumeData { return [self downloadTaskWithResumeData:resumeData completionHandler:(id _Nonnull)nil]; }
- (NSURLSessionDownloadTask *)downloadTaskWithResumeData:(NSData *)resumeData completionHandler:(void (^)(NSURL *, NSURLResponse *, NSError *))completionHandler {
    return [self cfn_add:^(NSUInteger identifier) {
        NSURLSessionDownloadTask *task = [[NSURLSessionDownloadTask alloc] cfn_initWithSession:self identifier:identifier resumeData:resumeData];
        task.cfn_handler = completionHandler;
        return task;
    }];
}

- (NSURLSessionStreamTask *)streamTaskWithHostName:(NSString *)hostname port:(NSInteger)port {
    return [self cfn_add:^(NSUInteger identifier) { return [[NSURLSessionStreamTask alloc] cfn_initWithSession:self identifier:identifier host:hostname port:port]; }];
}
- (NSURLSessionStreamTask *)streamTaskWithNetService:(NSNetService *)service { return [self streamTaskWithHostName:service.hostName ?: @"" port:service.port]; }

- (NSURLSessionWebSocketTask *)webSocketTaskWithURL:(NSURL *)url { return [self webSocketTaskWithRequest:[self cfn_requestFor:url]]; }
- (NSURLSessionWebSocketTask *)webSocketTaskWithURL:(NSURL *)url protocols:(NSArray<NSString *> *)protocols { return [self cfn_webSocket:[self cfn_requestFor:url] protocols:protocols]; }
- (NSURLSessionWebSocketTask *)webSocketTaskWithRequest:(NSURLRequest *)request { return [self cfn_webSocket:request protocols:nil]; }
- (NSURLSessionWebSocketTask *)cfn_webSocket:(NSURLRequest *)request protocols:(NSArray<NSString *> *)protocols {
    if (![@[@"ws", @"wss"] containsObject:request.URL.scheme.lowercaseString ?: @""]) [NSException raise:NSGenericException format:@"WebSocket tasks can only be created with ws or wss schemes"];
    NSURLRequest *handshake = [NSURLSessionWebSocketTask cfn_requestFor:request protocols:protocols];
    return [self cfn_add:^(NSUInteger identifier) { return [[NSURLSessionWebSocketTask alloc] cfn_initWithSession:self identifier:identifier request:handshake]; }];
}
@end
