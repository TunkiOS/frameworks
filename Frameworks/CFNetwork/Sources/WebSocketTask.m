#import "Internal.h"

@implementation NSURLSessionWebSocketMessage {
    NSURLSessionWebSocketMessageType _type;
    NSData *_data;
    NSString *_string;
}
- (instancetype)initWithData:(NSData *)data {
    if ((self = [super init])) { _type = NSURLSessionWebSocketMessageTypeData; _data = [data copy]; }
    return self;
}
- (instancetype)initWithString:(NSString *)string {
    if ((self = [super init])) { _type = NSURLSessionWebSocketMessageTypeString; _string = [string copy]; }
    return self;
}
- (NSURLSessionWebSocketMessageType)type { return _type; }
- (NSData *)data { return _data; }
- (NSString *)string { return _string; }
@end

/// A socket over a connection of its own. Its steps are on CFNQueue.
@implementation NSURLSessionWebSocketTask {
    CFNTransport *_transport;
    NSURLSessionTaskTransactionMetrics *_transaction;
    NSString *_key;
    BOOL _isOpen, _isClosing, _isReading, _isSuspended;
    id _reader;
    /// Messages no one has asked for yet, and askers without a message.
    NSMutableArray<NSURLSessionWebSocketMessage *> *_messages;
    NSMutableArray<void (^)(NSURLSessionWebSocketMessage *, NSError *)> *_receivers;
    /// What was sent before the socket was open.
    NSMutableArray<dispatch_block_t> *_early;
    NSMutableArray<void (^)(NSError *)> *_pongs;
}
@synthesize maximumMessageSize = _maximumMessageSize, closeCode = _closeCode, closeReason = _closeReason;

/// The request that opens a socket.
+ (NSURLRequest *)cfn_requestFor:(NSURLRequest *)request protocols:(NSArray<NSString *> *)protocols {
    NSMutableURLRequest *handshake = [request mutableCopy];
    handshake.HTTPMethod = @"GET";
    [handshake setValue:@"websocket" forHTTPHeaderField:@"Upgrade"];
    [handshake setValue:@"Upgrade" forHTTPHeaderField:@"Connection"];
    [handshake setValue:@"13" forHTTPHeaderField:@"Sec-WebSocket-Version"];
    [handshake setValue:CFNSocketKey() forHTTPHeaderField:@"Sec-WebSocket-Key"];
    if (protocols.count) [handshake setValue:[protocols componentsJoinedByString:@", "] forHTTPHeaderField:@"Sec-WebSocket-Protocol"];
    return handshake;
}
- (instancetype)cfn_initWithSession:(NSURLSession *)session identifier:(NSUInteger)identifier request:(NSURLRequest *)request {
    if ((self = [super cfn_initWithSession:session identifier:identifier request:request])) {
        // QUIRK: messages can be a megabyte long unless the program says more. Observed on macOS 27.0; the public test pins it.
        _maximumMessageSize = 1 << 20;
        _key = [request valueForHTTPHeaderField:@"Sec-WebSocket-Key"];
        _messages = [NSMutableArray array];
        _receivers = [NSMutableArray array];
        _early = [NSMutableArray array];
        _pongs = [NSMutableArray array];
    }
    return self;
}
- (NSString *)cfn_kind { return @"WebSocketTask"; }
- (NSURLSessionWebSocketCloseCode)closeCode { @synchronized (self) { return _closeCode; } }
- (NSData *)closeReason { @synchronized (self) { return _closeReason; } }
- (NSArray<NSURLSessionTaskTransactionMetrics *> *)cfn_transactions { return _transaction ? @[_transaction] : @[]; }

// MARK: Opening

- (void)cfn_begin {
    NSURLRequest *request = self.currentRequest;
    NSURL *url = request.URL;
    CFNContext *context = self.cfn_session.cfn_context;
    NSURLSessionConfiguration *settings = context.configuration;
    _transaction = [NSURLSessionTaskTransactionMetrics cfn_metrics];
    _transaction.request = request;
    _transaction.fetchStartDate = NSDate.date;
    _transaction.resourceFetchType = NSURLSessionTaskMetricsResourceFetchTypeNetworkLoad;
    CFNTransport *transport = [[CFNTransport alloc] initWithHost:url.host ?: @"localhost" port:CFNPort(url) isSecure:[url.scheme.lowercaseString isEqual:@"wss"] request:request context:context];
    _transport = transport;
    __weak NSURLSessionWebSocketTask *weakSelf = self;
    transport.waitingHandler = ^{ [weakSelf loadIsWaiting:(CFNLoad *_Nonnull)nil]; };
    CFNSetChallenges(transport, url, CFNPort(url), NSURLErrorCancelled, ^(NSURLProtectionSpace *space, CFNChallengeAnswer answer) {
        NSURLSessionWebSocketTask *self = weakSelf;
        if (!self) { answer(NSURLSessionAuthChallengeCancelAuthenticationChallenge, nil); return; }
        CFNChallengeAnswer onQueue = ^(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential) { dispatch_async(CFNQueue(), ^{ answer(disposition, credential); }); };
        [self cfn_challenge:[[NSURLAuthenticationChallenge alloc] initWithProtectionSpace:space proposedCredential:nil previousFailureCount:0 failureResponse:nil error:nil sender:[[CFNChallengeSender alloc] initWithHandler:onQueue]] answer:onQueue];
    });
    NSTimeInterval limit = request.timeoutInterval == 60 ? settings.timeoutIntervalForRequest : request.timeoutInterval;
    if (limit > 0) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(MIN(limit, 1e9) * NSEC_PER_SEC)), CFNQueue(), ^{
        NSURLSessionWebSocketTask *self = weakSelf;
        if (self && !self->_isOpen && !self.cfn_isFinished) [self cfn_stopWithError:CFNError(NSURLErrorTimedOut, url, nil)];
    });
    [transport openWithHandler:^(NSError *error) {
        if (self->_transport != transport) return;
        if (error) { [self end:CFNError(error.code, url, CFNCause(error)) receivers:nil]; return; }
        [self shakeHands];
    }];
}
- (void)shakeHands {
    NSURLRequest *request = self.currentRequest;
    CFNTransport *transport = _transport;
    NSURLSessionConfiguration *settings = self.cfn_session.cfn_context.configuration;
    NSMutableArray *fields = [NSMutableArray arrayWithObject:@[@"Host", CFNHostField(request.URL)]];
    NSMutableDictionary *given = [settings.HTTPAdditionalHeaders mutableCopy] ?: [NSMutableDictionary dictionary];
    [given addEntriesFromDictionary:request.allHTTPHeaderFields ?: @{}];
    if (request.HTTPShouldHandleCookies && settings.HTTPShouldSetCookies && !given[@"Cookie"]) {
        given[@"Cookie"] = [NSHTTPCookie requestHeaderFieldsWithCookies:[settings.HTTPCookieStorage cookiesForURL:request.URL] ?: @[]][@"Cookie"];
    }
    if (!given[@"User-Agent"]) given[@"User-Agent"] = CFNUserAgent();
    for (NSString *name in given) if (![name isEqual:@"Host"]) [fields addObject:@[name, [given[name] description]]];
    NSData *head = CFNRequestHead(@"GET", request.URL, fields);
    _transaction.requestStartDate = NSDate.date;
    _transaction.countOfRequestHeaderBytesSent = (int64_t)head.length;
    _transaction.networkProtocolName = @"http/1.1";
    _transaction.connectStartDate = transport.started;
    _transaction.connectEndDate = transport.ready;
    _transaction.localAddress = transport.localAddress;
    _transaction.localPort = transport.localPort;
    _transaction.remoteAddress = transport.remoteAddress;
    _transaction.remotePort = transport.remotePort;
    [transport send:head isLast:NO handler:^(NSError *error) {}];
    [self readAnswer:CFNReaderMake(@"GET") from:transport];
}
- (void)readAnswer:(id)reader from:(CFNTransport *)transport {
    [transport receiveWithHandler:^(NSData *data, NSError *error) {
        if (self->_transport != transport || self.cfn_isFinished) return;
        NSInteger code = 0;
        NSArray<NSArray *> *events = error ? nil : CFNReaderRead(reader, data, &code);
        NSDictionary *head = nil;
        NSData *rest = nil;
        for (NSArray *event in events) {
            if ([event[0] integerValue] == CFNReadHead) head = event[1];
            if ([event[0] integerValue] == CFNReadEnd) rest = event[1];
        }
        if (!head) {
            if (events && data) [self readAnswer:reader from:transport];
            else [self end:CFNError(NSURLErrorNetworkConnectionLost, self.currentRequest.URL, CFNCause(error)) receivers:nil];
            return;
        }
        NSHTTPURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:self.currentRequest.URL statusCode:[head[@"status"] integerValue] HTTPVersion:head[@"version"] headerFields:head[@"headers"]];
        self.response = response;
        self->_transaction.response = response;
        self->_transaction.responseStartDate = NSDate.date;
        self->_transaction.countOfResponseHeaderBytesReceived = [head[@"size"] longLongValue];
        if (!CFNSocketAccepts(response.statusCode, response.allHeaderFields, self->_key)) { [self end:CFNError(NSURLErrorBadServerResponse, self.currentRequest.URL, nil) receivers:nil]; return; }
        [self opened:rest];
    }];
}
- (void)opened:(NSData *)rest {
    _isOpen = YES;
    _reader = CFNSocketReaderMake(self.maximumMessageSize);
    [self cfn_tellMetrics];
    id receiver = [self cfn_receiver:@selector(URLSession:webSocketTask:didOpenWithProtocol:)];
    NSString *protocol = [(NSHTTPURLResponse *)self.response valueForHTTPHeaderField:@"Sec-WebSocket-Protocol"];
    NSURLSession *session = self.cfn_session;
    if (receiver) [session cfn_perform:^{ [receiver URLSession:session webSocketTask:self didOpenWithProtocol:protocol]; }];
    NSArray<dispatch_block_t> *early = _early;
    _early = nil;
    for (dispatch_block_t block in early) block();
    if (rest.length) [self read:rest];
    [self readMore];
}

// MARK: Receiving

/// Reads on, unless there are messages enough that no one asked for.
- (void)readMore {
    CFNTransport *transport = _transport;
    if (!_isOpen || _isReading || _isSuspended || self.cfn_isFinished || _messages.count >= 64) return;
    _isReading = YES;
    [transport receiveWithHandler:^(NSData *data, NSError *error) {
        self->_isReading = NO;
        if (self->_transport != transport || self.cfn_isFinished) return;
        if (!data) { [self end:self->_isClosing ? nil : CFNPOSIXError(ENOTCONN, self.currentRequest.URL) receivers:nil]; return; }
        [self read:data];
        [self readMore];
    }];
}
- (void)read:(NSData *)data {
    NSInteger code = 0;
    NSArray<NSArray *> *events = CFNSocketRead(_reader, data, self.maximumMessageSize, &code);
    if (!events) {
        // The server is told why, and the program that the message was too long, or not one.
        NSError *error = CFNPOSIXError(code == NSURLSessionWebSocketCloseCodeMessageTooBig ? EMSGSIZE : EPROTO, self.currentRequest.URL);
        [_transport send:CFNSocketFrame(CFNSocketClose, CFNSocketClosePayload(code, nil)) isLast:NO handler:^(NSError *failure) {}];
        [self end:error receivers:error];
        return;
    }
    for (NSArray *event in events) {
        if (self.cfn_isFinished) return;
        switch ((CFNSocketEvent)[event[0] integerValue]) {
            case CFNSocketText: [self got:[[NSURLSessionWebSocketMessage alloc] initWithString:event[1]]]; break;
            case CFNSocketBinary: [self got:[[NSURLSessionWebSocketMessage alloc] initWithData:event[1]]]; break;
            case CFNSocketPing: [_transport send:CFNSocketFrame(CFNSocketPong, event[1]) isLast:NO handler:^(NSError *error) {}]; break;
            case CFNSocketPong: {
                void (^pong)(NSError *) = _pongs.firstObject;
                if (!pong) break;
                [_pongs removeObjectAtIndex:0];
                [self.cfn_session cfn_perform:^{ pong(nil); }];
                break;
            }
            case CFNSocketClose: [self closed:[event[2] integerValue] reason:event[1]]; return;
        }
    }
}
- (void)got:(NSURLSessionWebSocketMessage *)message {
    void (^receiver)(NSURLSessionWebSocketMessage *, NSError *) = _receivers.firstObject;
    if (!receiver) { [_messages addObject:message]; return; }
    [_receivers removeObjectAtIndex:0];
    [self.cfn_session cfn_perform:^{ receiver(message, nil); }];
}
- (void)receiveMessageWithCompletionHandler:(void (^)(NSURLSessionWebSocketMessage *, NSError *))completionHandler {
    dispatch_async(CFNQueue(), ^{
        NSURLSessionWebSocketMessage *message = self->_messages.firstObject;
        if (message) {
            [self->_messages removeObjectAtIndex:0];
            [self.cfn_session cfn_perform:^{ completionHandler(message, nil); }];
            [self readMore];
        } else if (self.cfn_isFinished) {
            NSError *error = CFNPOSIXError(ENOTCONN, self.currentRequest.URL);
            [self.cfn_session cfn_perform:^{ completionHandler(nil, error); }];
        } else [self->_receivers addObject:completionHandler];
    });
}

// MARK: Sending

- (void)sendFrame:(CFNSocketEvent)kind payload:(NSData *)payload handler:(void (^)(NSError *))handler {
    dispatch_async(CFNQueue(), ^{
        dispatch_block_t send = ^{
            if (self.cfn_isFinished || self->_isClosing) {
                NSError *error = CFNPOSIXError(ENOTCONN, self.currentRequest.URL);
                [self.cfn_session cfn_perform:^{ handler(error); }];
                return;
            }
            if (kind == CFNSocketPing) [self->_pongs addObject:handler];
            NSData *frame = CFNSocketFrame(kind, payload);
            [self->_transport send:frame isLast:NO handler:^(NSError *error) {
                if (kind != CFNSocketPing) [self.cfn_session cfn_perform:^{ handler(error ? CFNPOSIXError(ENOTCONN, self.currentRequest.URL) : nil); }];
            }];
        };
        if (self->_early && !self.cfn_isFinished) [self->_early addObject:send]; else send();
    });
}
- (void)sendMessage:(NSURLSessionWebSocketMessage *)message completionHandler:(void (^)(NSError *))completionHandler {
    if (message.type == NSURLSessionWebSocketMessageTypeString) [self sendFrame:CFNSocketText payload:[message.string dataUsingEncoding:NSUTF8StringEncoding] ?: NSData.data handler:completionHandler];
    else [self sendFrame:CFNSocketBinary payload:message.data ?: NSData.data handler:completionHandler];
}
/// The ping carries four bytes nobody can guess.
- (void)sendPingWithPongReceiveHandler:(void (^)(NSError *))pongReceiveHandler {
    uint32_t bytes = arc4random();
    [self sendFrame:CFNSocketPing payload:[NSData dataWithBytes:&bytes length:sizeof(bytes)] handler:pongReceiveHandler];
}

// MARK: Closing

/// The server closed the socket, or answered that it was closed here.
- (void)closed:(NSInteger)code reason:(NSData *)reason {
    if (!_isClosing) {
        [_transport send:CFNSocketFrame(CFNSocketClose, CFNSocketClosePayload(code, nil)) isLast:YES handler:^(NSError *error) {}];
        [self tellClosed:code reason:reason];
    }
    [self end:nil receivers:nil];
}
- (void)tellClosed:(NSInteger)code reason:(NSData *)reason {
    @synchronized (self) { _closeCode = code; _closeReason = reason; }
    id receiver = [self cfn_receiver:@selector(URLSession:webSocketTask:didCloseWithCode:reason:)];
    NSURLSession *session = self.cfn_session;
    if (receiver) [session cfn_perform:^{ [receiver URLSession:session webSocketTask:self didCloseWithCode:code reason:reason]; }];
}
- (void)cancelWithCloseCode:(NSURLSessionWebSocketCloseCode)closeCode reason:(NSData *)reason {
    dispatch_async(CFNQueue(), ^{
        if (self.cfn_isFinished || self->_isClosing) return;
        if (!self->_isOpen) { [self cancel]; return; }
        self->_isClosing = YES;
        [self->_transport send:CFNSocketFrame(CFNSocketClose, CFNSocketClosePayload(closeCode, reason)) isLast:NO handler:^(NSError *error) {}];
        [self tellClosed:closeCode reason:reason];
        // The server should answer; it isn't waited for long.
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), CFNQueue(), ^{ [self end:nil receivers:nil]; });
        self->_isSuspended = NO;
        [self->_messages removeAllObjects];
        [self readMore];
    });
}
- (void)cfn_stopWithError:(NSError *)error {
    if (_isOpen && !_isClosing) [_transport send:CFNSocketFrame(CFNSocketClose, NSData.data) isLast:YES handler:^(NSError *failure) {}];
    [self end:error receivers:nil];
}
/// Whoever still waits is told that there is no connection, or the reason given.
- (void)end:(NSError *)error receivers:(NSError *)reason {
    if (self.cfn_isFinished) return;
    reason = reason ?: CFNPOSIXError(ENOTCONN, self.currentRequest.URL);
    CFNTransport *transport = _transport;
    _transport = nil;
    // What was just sent is on its way still.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), CFNQueue(), ^{ [transport close]; });
    NSArray *receivers = _receivers, *pongs = _pongs;
    _receivers = [NSMutableArray array];
    _pongs = [NSMutableArray array];
    NSArray<dispatch_block_t> *early = _early;
    _early = nil;
    [self cfn_finishWithError:error telling:^{
        for (void (^receiver)(NSURLSessionWebSocketMessage *, NSError *) in receivers) receiver(nil, reason);
        for (void (^pong)(NSError *) in pongs) pong(reason);
    }];
    for (dispatch_block_t block in early) block();
}
- (void)cfn_suspensionChanged:(BOOL)isSuspended {
    _isSuspended = isSuspended;
    [self readMore];
}
@end
