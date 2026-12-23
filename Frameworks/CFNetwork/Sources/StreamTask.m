#import "Internal.h"

/// A read or a write that waits for its turn.
HIDDEN @interface CFNStreamStep : NSObject
@property NSUInteger least, most;
@property (copy) NSData *data;
@property (copy) void (^readHandler)(NSData *, BOOL, NSError *);
@property (copy) void (^writeHandler)(NSError *);
@property BOOL isDone;
@end
@implementation CFNStreamStep
@end

/// A connection for the program to read and write. Its steps are on CFNQueue. It is made when the task starts, and made
/// anew if it is to be encrypted.
@implementation NSURLSessionStreamTask {
    NSString *_host;
    NSInteger _port;
    CFNTransport *_transport;
    BOOL _hasStarted, _isUsed, _isOpen, _isSecure, _isReading, _isWriting, _isAtEnd, _readIsClosed, _writeIsClosed, _isSuspended, _isCaptured;
    NSMutableData *_received;
    NSMutableArray<CFNStreamStep *> *_reads, *_writes;
    /// Why later reads and writes fail.
    NSError *_failure;
}
- (instancetype)init { return [super init]; }
+ (instancetype)new { return [[self alloc] init]; }
- (NSString *)cfn_kind { return @"StreamTask"; }

/// QUIRK: the request's URL is https with the host and port, encrypted or not. Observed on macOS 27.0; the public test pins it.
- (instancetype)cfn_initWithSession:(NSURLSession *)session identifier:(NSUInteger)identifier host:(NSString *)host port:(NSInteger)port {
    NSURLComponents *parts = [NSURLComponents new];
    parts.scheme = @"https";
    parts.host = host;
    parts.port = @(port);
    if ((self = [self cfn_initWithSession:session identifier:identifier request:parts.URL ? [NSURLRequest requestWithURL:parts.URL] : nil])) {
        _host = [host copy];
        _port = port;
        _received = [NSMutableData data];
        _reads = [NSMutableArray array];
        _writes = [NSMutableArray array];
    }
    return self;
}

- (void)cfn_begin {
    _hasStarted = YES;
    [self goOn];
}
- (void)cfn_suspensionChanged:(BOOL)isSuspended {
    _isSuspended = isSuspended;
    [self goOn];
}

- (void)connect {
    NSURLSession *session = self.cfn_session;
    NSURL *url = self.currentRequest.URL;
    CFNTransport *transport = [[CFNTransport alloc] initWithHost:_host port:_port isSecure:_isSecure request:nil context:session.cfn_context];
    _transport = transport;
    __weak NSURLSessionStreamTask *weakSelf = self;
    transport.waitingHandler = ^{ [weakSelf loadIsWaiting:(CFNLoad *_Nonnull)nil]; };
    if (url) CFNSetChallenges(transport, url, _port, NSURLErrorCancelled, ^(NSURLProtectionSpace *space, CFNChallengeAnswer answer) {
        NSURLSessionStreamTask *self = weakSelf;
        if (!self) { answer(NSURLSessionAuthChallengeCancelAuthenticationChallenge, nil); return; }
        CFNChallengeAnswer onQueue = ^(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential) { dispatch_async(CFNQueue(), ^{ answer(disposition, credential); }); };
        [self cfn_challenge:[[NSURLAuthenticationChallenge alloc] initWithProtectionSpace:space proposedCredential:nil previousFailureCount:0 failureResponse:nil error:nil sender:[[CFNChallengeSender alloc] initWithHandler:onQueue]] answer:onQueue];
    });
    [transport openWithHandler:^(NSError *error) {
        if (self->_transport != transport) return;
        if (error) {
            // QUIRK: a stream fails with the system's own error. Observed on macOS 27.0; the public test pins it.
            NSError *cause = CFNCause(error);
            [self end:[cause.domain isEqual:NSPOSIXErrorDomain] ? CFNPOSIXError((int)cause.code, nil) : error];
            return;
        }
        self->_isOpen = YES;
        [self goOn];
    }];
}

/// Does what can be done now of the steps that wait.
- (void)goOn {
    if (!_hasStarted || _isSuspended || self.cfn_isFinished) return;
    if (!_transport) {
        if (_readIsClosed && _writeIsClosed && _reads.count == 0 && _writes.count == 0) [self end:nil]; else [self connect];
        return;
    }
    if (!_isOpen) return;
    if (_isCaptured) { if (_reads.count == 0 && _writes.count == 0 && !_isWriting) [self handOver]; }
    [self write];
    [self read];
    if (_readIsClosed && _writeIsClosed && _reads.count == 0 && _writes.count == 0 && !_isWriting) [self end:nil];
}

- (void)write {
    CFNTransport *transport = _transport;
    CFNStreamStep *step = _writes.firstObject;
    if (!step || _isWriting) return;
    [_writes removeObjectAtIndex:0];
    _isWriting = _isUsed = YES;
    // Closing the writing side is a step with no data.
    [transport send:step.data isLast:step.data == nil handler:^(NSError *error) {
        self->_isWriting = NO;
        if (!step.isDone) {
            step.isDone = YES;
            if (!error) self.countOfBytesSent += (int64_t)step.data.length;
            NSError *failure = error ? CFNPOSIXError(ENOTCONN, nil) : nil;
            if (step.writeHandler) [self.cfn_session cfn_perform:^{ step.writeHandler(failure); }];
        }
        if (self->_transport == transport) [self goOn];
    }];
}

/// Answers the first read if there is enough for it, else reads on.
- (void)read {
    while (_reads.count) {
        CFNStreamStep *step = _reads.firstObject;
        if (_received.length < MAX(step.least, 1) && !_isAtEnd) break;
        [_reads removeObjectAtIndex:0];
        NSUInteger count = MIN(step.most, _received.length);
        NSData *data = [_received subdataWithRange:NSMakeRange(0, count)];
        [_received replaceBytesInRange:NSMakeRange(0, count) withBytes:NULL length:0];
        BOOL isLast = _isAtEnd && _received.length == 0;
        step.isDone = YES;
        [self.cfn_session cfn_perform:^{ step.readHandler(data, isLast, nil); }];
    }
    if (_reads.count == 0 || _isReading || _isAtEnd) return;
    _isReading = _isUsed = YES;
    CFNTransport *transport = _transport;
    [transport receiveWithHandler:^(NSData *data, NSError *error) {
        self->_isReading = NO;
        if (self->_transport != transport) return;
        if (error) { [self end:CFNPOSIXError(ENOTCONN, nil)]; return; }
        if (data) { [self->_received appendData:data]; [self cfn_count:(int64_t)data.length]; } else self->_isAtEnd = YES;
        [self goOn];
    }];
}

/// Fails a step that wasn't done in time, and all later ones like it.
- (void)limit:(CFNStreamStep *)step to:(NSTimeInterval)timeout {
    if (timeout <= 0) return;
    __weak CFNStreamStep *weakStep = step;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(MIN(timeout, 1e9) * NSEC_PER_SEC)), CFNQueue(), ^{
        CFNStreamStep *step = weakStep;
        if (!step || step.isDone || self.cfn_isFinished) return;
        self->_failure = CFNPOSIXError(ETIMEDOUT, nil);
        [self fail:self->_failure];
    });
}
- (void)fail:(NSError *)error {
    NSArray<CFNStreamStep *> *steps = [_reads arrayByAddingObjectsFromArray:_writes];
    [_reads removeAllObjects];
    [_writes removeAllObjects];
    for (CFNStreamStep *step in steps) [self fail:step with:error];
}
- (void)fail:(CFNStreamStep *)step with:(NSError *)error {
    if (step.isDone) return;
    step.isDone = YES;
    if (step.readHandler) [self.cfn_session cfn_perform:^{ step.readHandler(nil, NO, error); }];
    if (step.writeHandler) [self.cfn_session cfn_perform:^{ step.writeHandler(error); }];
}

- (void)readDataOfMinLength:(NSUInteger)minBytes maxLength:(NSUInteger)maxBytes timeout:(NSTimeInterval)timeout completionHandler:(void (^)(NSData *, BOOL, NSError *))completionHandler {
    CFNStreamStep *step = [CFNStreamStep new];
    step.most = maxBytes;
    step.least = MIN(minBytes, maxBytes);
    step.readHandler = completionHandler;
    dispatch_async(CFNQueue(), ^{ [self add:step to:self->_reads isClosed:self->_readIsClosed timeout:timeout]; });
}
- (void)writeData:(NSData *)data timeout:(NSTimeInterval)timeout completionHandler:(void (^)(NSError *))completionHandler {
    CFNStreamStep *step = [CFNStreamStep new];
    step.data = data;
    step.writeHandler = completionHandler;
    dispatch_async(CFNQueue(), ^{ [self add:step to:self->_writes isClosed:self->_writeIsClosed timeout:timeout]; });
}
- (void)add:(CFNStreamStep *)step to:(NSMutableArray<CFNStreamStep *> *)steps isClosed:(BOOL)isClosed timeout:(NSTimeInterval)timeout {
    if (_failure || isClosed || _isCaptured || self.cfn_isFinished) { [self fail:step with:_failure ?: CFNPOSIXError(ENOTCONN, nil)]; return; }
    [steps addObject:step];
    [self limit:step to:timeout];
    [self goOn];
}

- (void)closeWrite {
    dispatch_async(CFNQueue(), ^{
        if (self->_writeIsClosed || self.cfn_isFinished) return;
        self->_writeIsClosed = YES;
        if (self->_transport) [self->_writes addObject:[CFNStreamStep new]];
        [self goOn];
    });
}
- (void)closeRead {
    dispatch_async(CFNQueue(), ^{
        self->_readIsClosed = YES;
        [self goOn];
    });
}

/// Nothing is told of what a stream did.
- (void)cfn_tellMetrics {}

/// Encrypts the connection. A connection that has been used can't change here, so then the task fails.
- (void)startSecureConnection {
    dispatch_async(CFNQueue(), ^{
        if (self.cfn_isFinished || self->_isSecure) return;
        self->_isSecure = YES;
        if (self->_isUsed) [self end:CFNError(NSURLErrorSecureConnectionFailed, self.currentRequest.URL, nil)];
        else if (self->_transport) {
            // Nothing went over the plain connection, so another takes its place.
            CFNTransport *plain = self->_transport;
            self->_transport = nil;
            self->_isOpen = NO;
            [plain close];
            [self goOn];
        }
    });
}
/// Does nothing: what is encrypted stays so.
- (void)stopSecureConnection {}

// MARK: Streams

/// Has the delegate take the connection as two streams, once the reads and writes before are done.
- (void)captureStreams {
    dispatch_async(CFNQueue(), ^{
        if (self->_isCaptured || self.cfn_isFinished) return;
        self->_isCaptured = YES;
        [self goOn];
    });
}
/// QUIRK: the streams aren't open yet. Observed on macOS 27.0; the public test pins it.
- (void)handOver {
    NSURLSession *session = self.cfn_session;
    NSInputStream *input, *toSend;
    NSOutputStream *output, *received;
    [NSStream getBoundStreamsWithBufferSize:65536 inputStream:&input outputStream:&received];
    [NSStream getBoundStreamsWithBufferSize:65536 inputStream:&toSend outputStream:&output];
    CFNTransport *transport = _transport;
    _transport = nil;
    // The queues keep the connection, which closes when both directions are done.
    dispatch_group_t group = dispatch_group_create();
    dispatch_group_enter(group);
    dispatch_group_enter(group);
    [NSURLSessionStreamTask pump:transport into:received first:[_received copy] queue:dispatch_queue_create("Stream task input", DISPATCH_QUEUE_SERIAL) group:group];
    [NSURLSessionStreamTask pump:toSend into:transport queue:dispatch_queue_create("Stream task output", DISPATCH_QUEUE_SERIAL) group:group];
    dispatch_group_notify(group, CFNQueue(), ^{ [transport close]; });
    id receiver = [self cfn_receiver:@selector(URLSession:streamTask:didBecomeInputStream:outputStream:)];
    [self cfn_finishWithError:nil telling:^{ [receiver URLSession:session streamTask:self didBecomeInputStream:input outputStream:output]; }];
}
/// Writes what the connection gives to a stream. Writing waits for the program to read, on the queue.
+ (void)pump:(CFNTransport *)transport into:(NSOutputStream *)stream first:(NSData *)data queue:(dispatch_queue_t)queue group:(dispatch_group_t)group {
    dispatch_async(queue, ^{
        if (stream.streamStatus == NSStreamStatusNotOpen) [stream open];
        NSUInteger start = 0;
        while (start < data.length) {
            NSInteger count = [stream write:(const uint8_t *)data.bytes + start maxLength:data.length - start];
            if (count <= 0) { [stream close]; dispatch_group_leave(group); return; }
            start += (NSUInteger)count;
        }
        dispatch_async(CFNQueue(), ^{
            [transport receiveWithHandler:^(NSData *next, NSError *error) {
                if (next) { [self pump:transport into:stream first:next queue:queue group:group]; return; }
                dispatch_async(queue, ^{ [stream close]; dispatch_group_leave(group); });
            }];
        });
    });
}
+ (void)pump:(NSInputStream *)stream into:(CFNTransport *)transport queue:(dispatch_queue_t)queue group:(dispatch_group_t)group {
    dispatch_async(queue, ^{
        if (stream.streamStatus == NSStreamStatusNotOpen) [stream open];
        uint8_t buffer[32768];
        NSInteger count = [stream read:buffer maxLength:sizeof(buffer)];
        NSData *data = count > 0 ? [NSData dataWithBytes:buffer length:(NSUInteger)count] : nil;
        dispatch_async(CFNQueue(), ^{
            [transport send:data isLast:data == nil handler:^(NSError *error) {
                if (data && !error) { [self pump:stream into:transport queue:queue group:group]; return; }
                dispatch_async(queue, ^{ [stream close]; dispatch_group_leave(group); });
            }];
        });
    });
}

// MARK: The end

- (void)cfn_stopWithError:(NSError *)error { [self end:error]; }
- (void)end:(NSError *)error {
    if (self.cfn_isFinished) return;
    _failure = error ?: CFNPOSIXError(ENOTCONN, nil);
    CFNTransport *transport = _transport;
    _transport = nil;
    [transport close];
    [self fail:_failure];
    [self cfn_finishWithError:error telling:nil];
}
@end

// MARK: - Streams to a host that is found later

void CFNMakeLateStreams(NSInputStream *__strong *input, NSOutputStream *__strong *output, void (^find)(void (^found)(NSString *host, NSInteger port))) {
    NSInputStream *toRead, *toSend;
    NSOutputStream *toWrite, *received;
    [NSStream getBoundStreamsWithBufferSize:65536 inputStream:&toRead outputStream:&received];
    [NSStream getBoundStreamsWithBufferSize:65536 inputStream:&toSend outputStream:&toWrite];
    *input = toRead;
    *output = toWrite;
    void (^giveUp)(void) = ^{ for (NSStream *stream in @[received, toSend]) { [stream open]; [stream close]; } };
    find(^(NSString *host, NSInteger port) {
        dispatch_async(CFNQueue(), ^{
            if (!host) { giveUp(); return; }
            CFNTransport *transport = [[CFNTransport alloc] initWithHost:host port:port isSecure:NO request:nil context:CFNContext.sharedContext];
            [transport openWithHandler:^(NSError *error) {
                if (error) { giveUp(); return; }
                dispatch_group_t group = dispatch_group_create();
                dispatch_group_enter(group);
                dispatch_group_enter(group);
                [NSURLSessionStreamTask pump:transport into:received first:[NSData data] queue:dispatch_queue_create("Service input", DISPATCH_QUEUE_SERIAL) group:group];
                [NSURLSessionStreamTask pump:toSend into:transport queue:dispatch_queue_create("Service output", DISPATCH_QUEUE_SERIAL) group:group];
                dispatch_group_notify(group, CFNQueue(), ^{ [transport close]; });
            }];
        });
    });
}
