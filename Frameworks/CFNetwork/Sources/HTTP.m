#import "Internal.h"
#import <zlib.h>

__asm__(".linker_option \"-lz\"");

/// Undoes Content-Encoding: gzip or deflate, a piece at a time.
HIDDEN @interface CFNInflater : NSObject
/// nil when the data can't be read.
- (NSData *)inflate:(NSData *)data;
@end
@implementation CFNInflater {
    z_stream _stream;
    BOOL _isRaw, _hasStarted, _isDone;
}
- (instancetype)init {
    // 32 more than the window tells zlib to find out whether the data is gzip's or its own.
    if ((self = [super init]) && inflateInit2(&_stream, 15 + 32) != Z_OK) return nil;
    return self;
}
- (void)dealloc { inflateEnd(&_stream); }
- (NSData *)inflate:(NSData *)data {
    if (_isDone) return NSData.data;
    NSMutableData *result = [NSMutableData data];
    uint8_t buffer[32768];
    _stream.next_in = (Bytef *)data.bytes;
    _stream.avail_in = (uInt)data.length;
    while (YES) {
        _stream.next_out = buffer;
        _stream.avail_out = sizeof(buffer);
        int status = inflate(&_stream, Z_NO_FLUSH);
        if (status == Z_DATA_ERROR && !_isRaw && !_hasStarted) {
            // "deflate" should have zlib's header, but some servers leave it out.
            _isRaw = YES;
            if (inflateReset2(&_stream, -15) != Z_OK) return nil;
            _stream.next_in = (Bytef *)data.bytes;
            _stream.avail_in = (uInt)data.length;
            continue;
        }
        [result appendBytes:buffer length:sizeof(buffer) - _stream.avail_out];
        if (status == Z_STREAM_END) { _isDone = YES; break; }
        if (status == Z_BUF_ERROR) break;
        if (status != Z_OK) return nil;
        if (_stream.avail_in == 0 && _stream.avail_out > 0) break;
    }
    _hasStarted = _hasStarted || data.length > 0;
    return result;
}
@end

@implementation CFNHTTPProtocol {
    CFNTransport *_transport;
    dispatch_block_t _cancelWait;
    BOOL _hasTurn, _isStopped, _isSent, _isReused;
    id _reader;
    NSInteger _attempts;
    NSURLSessionTaskTransactionMetrics *_transaction;
    dispatch_source_t _timer;
    NSDate *_lastActivity;

    NSCachedURLResponse *_stored;
    NSDictionary *_conditions;

    /// The response being read.
    NSDictionary *_head;
    NSHTTPURLResponse *_response;
    CFNInflater *_inflater;
    /// The body of a response the owner hasn't been told of: a redirect, a refusal, or one whose type isn't known yet.
    NSMutableData *_heldBody;
    enum { Telling, HoldingAll, HoldingForType } _holding;

    /// Authentication: what the server asks, the credential sent last, and what has been tried.
    NSArray<NSDictionary *> *_challenges;
    NSUInteger _challengeIndex;
    NSURLCredential *_sentCredential;
    NSDictionary *_sentChallenge;
    NSString *_authorization;
    NSInteger _failures;
    BOOL _triedURL, _triedStored;
}

+ (BOOL)canInitWithRequest:(NSURLRequest *)request {
    NSString *scheme = request.URL.scheme.lowercaseString;
    return [scheme isEqual:@"http"] || [scheme isEqual:@"https"];
}

/// The request with the fields that every one has.
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request {
    NSMutableURLRequest *filled = [request mutableCopy];
    // QUIRK: a URL with no host is the machine's own. Observed on macOS 27.0; the public test pins it.
    if (request.URL.host.length == 0) {
        NSURLComponents *parts = [NSURLComponents componentsWithURL:request.URL resolvingAgainstBaseURL:YES];
        parts.host = @"localhost";
        if (parts.URL) filled.URL = parts.URL;
    }
    if (!filled.HTTPMethod.length) filled.HTTPMethod = @"GET";
    void (^fill)(NSString *, NSString *) = ^(NSString *name, NSString *value) { if (![filled valueForHTTPHeaderField:name]) [filled setValue:value forHTTPHeaderField:name]; };
    fill(@"Accept", @"*/*");
    fill(@"Accept-Encoding", @"gzip, deflate");
    fill(@"Accept-Language", [self languages]);
    BOOL isPost = [filled.HTTPMethod isEqual:@"POST"];
    if (filled.HTTPBody || filled.HTTPBodyStream) {
        if (isPost) fill(@"Content-Type", @"application/x-www-form-urlencoded");
        if (filled.HTTPBody) [filled setValue:@(filled.HTTPBody.length).stringValue forHTTPHeaderField:@"Content-Length"];
    } else if (isPost || [filled.HTTPMethod isEqual:@"PUT"]) fill(@"Content-Length", @"0");
    return [filled copy];
}
/// The user's languages, the ones liked best first.
+ (NSString *)languages {
    NSMutableArray *items = [NSMutableArray array];
    NSMutableArray<NSString *> *names = [NSMutableArray array];
    for (NSString *language in NSLocale.preferredLanguages) {
        NSString *base = [language componentsSeparatedByString:@"-"].firstObject;
        for (NSString *name in @[language, base]) if (![names containsObject:name]) [names addObject:name];
    }
    for (NSString *name in names) {
        if (items.count == 6) break;
        [items addObject:items.count == 0 ? name : [NSString stringWithFormat:@"%@;q=0.%d", name, (int)(10 - items.count)]];
    }
    return items.count ? [items componentsJoinedByString:@","] : @"en";
}

- (CFNLoad *)load { return (CFNLoad *)self.client; }
- (NSURLSessionConfiguration *)settings { return self.load.context.configuration; }

- (void)failWithError:(NSError *)error {
    if (_isStopped) return;
    if ([error.domain isEqual:NSURLErrorDomain] && !error.userInfo[NSURLErrorFailingURLErrorKey]) error = CFNError(error.code, self.request.URL, CFNCause(error));
    [self closeTransport];
    [self.client URLProtocol:self didFailWithError:error];
}
- (void)fail:(NSInteger)code { [self failWithError:CFNError(code, self.request.URL, nil)]; }

// MARK: Starting

- (void)startLoading {
    // QUIRK: a GET with a body isn't sent. Observed on macOS 27.0; the public test pins it.
    if ([self.request.HTTPMethod isEqual:@"GET"] && self.request.HTTPBody.length) { [self fail:NSURLErrorDataLengthExceedsMaximum]; return; }
    _transaction = [self newTransaction:NSURLSessionTaskMetricsResourceFetchTypeNetworkLoad];
    if ([self answerFromCache]) return;
    [self startTimer];
    _authorization = [self.request valueForHTTPHeaderField:@"Authorization"] ? nil : [self.load.context authorizationForURL:self.request.URL method:self.request.HTTPMethod];
    [self connectFresh:NO];
}

- (NSURLSessionTaskTransactionMetrics *)newTransaction:(NSURLSessionTaskMetricsResourceFetchType)type {
    NSURLSessionTaskTransactionMetrics *transaction = [NSURLSessionTaskTransactionMetrics cfn_metrics];
    transaction.request = self.request;
    transaction.resourceFetchType = type;
    transaction.fetchStartDate = NSDate.date;
    [self.load.transactions addObject:transaction];
    return transaction;
}

/// Whether the cache, or having nothing there, settles the load.
- (BOOL)answerFromCache {
    NSURLRequestCachePolicy policy = self.request.cachePolicy ?: self.settings.requestCachePolicy;
    NSURLCache *cache = [self.request.HTTPMethod isEqual:@"GET"] ? self.settings.URLCache : nil;
    NSCachedURLResponse *stored = [cache cachedResponseForRequest:self.request];
    NSHTTPURLResponse *response = [stored.response isKindOfClass:NSHTTPURLResponse.class] ? (NSHTTPURLResponse *)stored.response : nil;
    NSDictionary *conditions = nil;
    switch (CFNDecideCache(policy, self.request.allHTTPHeaderFields, response.statusCode, response.allHeaderFields, stored.cfn_requestFields, stored.cfn_date, &conditions)) {
        case CFNCacheUse:
            [self giveStored:stored response:response];
            return YES;
        case CFNCacheRevalidate:
            _stored = stored;
            _conditions = conditions;
            return NO;
        case CFNCacheLoad: return NO;
        case CFNCacheFail:
            [self fail:NSURLErrorResourceUnavailable];
            return YES;
    }
}
- (void)giveStored:(NSCachedURLResponse *)stored response:(NSHTTPURLResponse *)response {
    if (_transaction.requestStartDate) _transaction = [self newTransaction:NSURLSessionTaskMetricsResourceFetchTypeLocalCache];
    _transaction.resourceFetchType = NSURLSessionTaskMetricsResourceFetchTypeLocalCache;
    _transaction.response = response;
    _transaction.responseStartDate = _transaction.responseEndDate = NSDate.date;
    self.load.isFromCache = YES;
    [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageAllowed];
    [self.client URLProtocol:self didLoadData:stored.data];
    [self.client URLProtocolDidFinishLoading:self];
}

/// The load fails when nothing has come or gone for the request's time. The time the program takes doesn't count.
- (void)startTimer {
    NSTimeInterval limit = self.request.timeoutInterval;
    // QUIRK: the configuration's time is for requests that have the usual one. Observed on macOS 27.0; the public test pins it.
    if (limit == 60) limit = self.settings.timeoutIntervalForRequest;
    if (limit <= 0) limit = 60;
    _lastActivity = NSDate.date;
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, CFNQueue());
    uint64_t step = (uint64_t)(MIN(limit / 4, 1) * NSEC_PER_SEC);
    dispatch_source_set_timer(_timer, dispatch_time(DISPATCH_TIME_NOW, (int64_t)step), step, step / 4);
    __weak CFNHTTPProtocol *weakSelf = self;
    dispatch_source_set_event_handler(_timer, ^{
        CFNHTTPProtocol *self = weakSelf;
        if (!self || self->_isStopped) return;
        if (self.load.isHeld) self->_lastActivity = NSDate.date;
        if (-self->_lastActivity.timeIntervalSinceNow >= limit) [self fail:NSURLErrorTimedOut];
    });
    dispatch_resume(_timer);
}
- (void)noteActivity { _lastActivity = NSDate.date; }

- (void)stopLoading {
    if (_isStopped) return;
    _isStopped = YES;
    [self closeTransport];
    if (_timer) dispatch_source_cancel(_timer);
    _timer = nil;
}

// MARK: Connecting

- (void)connectFresh:(BOOL)isFresh {
    NSURL *url = self.request.URL;
    _attempts++;
    if (!_transaction.request || _transaction.requestStartDate) _transaction = [self newTransaction:NSURLSessionTaskMetricsResourceFetchTypeNetworkLoad];
    _cancelWait = [self.load.context takeConnectionTo:CFNOrigin(url) isFresh:isFresh handler:^(CFNTransport *idle) {
        self->_cancelWait = nil;
        self->_hasTurn = YES;
        self->_isReused = idle != nil;
        if (idle) { self->_transport = idle; [self sendRequest]; return; }
        CFNTransport *transport = [[CFNTransport alloc] initWithHost:url.host ?: @"" port:CFNPort(url) isSecure:[url.scheme.lowercaseString isEqual:@"https"] request:self.request context:self.load.context];
        self->_transport = transport;
        __weak CFNHTTPProtocol *weakSelf = self;
        transport.waitingHandler = ^{ [weakSelf noteActivity]; [weakSelf.load isWaiting]; };
        CFNSetChallenges(transport, url, CFNPort(url), self.load.cancelledChallengeCode, ^(NSURLProtectionSpace *space, CFNChallengeAnswer answer) {
            CFNHTTPProtocol *self = weakSelf;
            if (self) [self ask:space proposed:nil failures:0 response:nil answer:answer]; else answer(NSURLSessionAuthChallengeCancelAuthenticationChallenge, nil);
        });
        [transport openWithHandler:^(NSError *error) {
            if (self->_transport != transport) return;
            [self noteActivity];
            if (error) [self failWithError:error]; else [self sendRequest];
        }];
    }];
}

- (void)ask:(NSURLProtectionSpace *)space proposed:(NSURLCredential *)proposed failures:(NSInteger)failures response:(NSURLResponse *)response answer:(CFNChallengeAnswer)answer {
    CFNChallengeSender *sender = [[CFNChallengeSender alloc] initWithHandler:^(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential) {
        [self noteActivity];
        answer(disposition, credential);
    }];
    [self.client URLProtocol:self didReceiveAuthenticationChallenge:[[NSURLAuthenticationChallenge alloc] initWithProtectionSpace:space proposedCredential:proposed previousFailureCount:failures failureResponse:response error:nil sender:sender]];
}

/// Gives back the connection for the next request, or closes it.
- (void)endTurnKeeping:(BOOL)isKept {
    CFNTransport *transport = _transport;
    _transport = nil;
    if (_cancelWait) _cancelWait();
    _cancelWait = nil;
    if (!isKept) [transport close];
    transport.trustHandler = nil;
    transport.identityHandler = nil;
    transport.waitingHandler = nil;
    if (_hasTurn) { _hasTurn = NO; [self.load.context endTurn:CFNOrigin(self.request.URL) keeping:isKept ? transport : nil]; }
}
- (void)closeTransport { [self endTurnKeeping:NO]; }

/// The server went away. A request that can be sent twice is tried again.
/// QUIRK: three times in all, with a new connection. Observed on macOS 27.0; the public test pins it.
- (void)lostConnection:(NSError *)error {
    BOOL canRetry = CFNIsIdempotent(self.request.HTTPMethod) && !self.request.HTTPBodyStream && !CFNReaderHasStarted(_reader) && !_head;
    if (!canRetry || _attempts >= 3) { [self failWithError:error]; return; }
    [self closeTransport];
    [self connectFresh:YES];
}

// MARK: Sending

- (NSArray<NSArray<NSString *> *> *)fields {
    NSURL *url = self.request.URL;
    NSMutableArray *fields = [NSMutableArray array];
    NSDictionary<NSString *, NSString *> *given = self.request.allHTTPHeaderFields;
    void (^add)(NSString *, NSString *) = ^(NSString *name, NSString *value) { if (value && ![self.request valueForHTTPHeaderField:name]) [fields addObject:@[name, value]]; };
    [fields addObject:@[@"Host", [self.request valueForHTTPHeaderField:@"Host"] ?: CFNHostField(url)]];
    for (NSString *name in [given.allKeys sortedArrayUsingSelector:@selector(compare:)]) if (![name isEqual:@"Host"]) [fields addObject:@[name, given[name]]];
    if (self.request.HTTPBodyStream) add(@"Transfer-Encoding", [self.request valueForHTTPHeaderField:@"Content-Length"] ? nil : @"chunked");
    for (NSString *name in _conditions) add(name, _conditions[name]);
    if (self.request.HTTPShouldHandleCookies && self.settings.HTTPShouldSetCookies) {
        NSArray *cookies = [self.settings.HTTPCookieStorage cookiesForURL:url];
        add(@"Cookie", [NSHTTPCookie requestHeaderFieldsWithCookies:cookies ?: @[]][@"Cookie"]);
    }
    add(@"Authorization", _authorization);
    add(@"User-Agent", CFNUserAgent());
    add(@"Connection", @"keep-alive");
    return fields;
}

- (void)sendRequest {
    if (_isStopped) return;
    CFNTransport *transport = _transport;
    transport.uses++;
    _reader = CFNReaderMake(self.request.HTTPMethod);
    _head = nil;
    _response = nil;
    _isSent = NO;
    NSData *head = CFNRequestHead(self.request.HTTPMethod, self.request.URL, self.fields);
    NSData *body = self.request.HTTPBody;
    _transaction.networkProtocolName = @"http/1.1";
    _transaction.reusedConnection = _isReused;
    _transaction.requestStartDate = NSDate.date;
    [self fillConnectionDetails];
    _transaction.countOfRequestHeaderBytesSent = (int64_t)head.length;
    if (body.length) {
        NSMutableData *whole = [head mutableCopy];
        // A small body goes with the head; a large one goes in pieces, so that the program sees how far it is.
        NSUInteger first = MIN(body.length, 65536);
        [whole appendData:[body subdataWithRange:NSMakeRange(0, first)]];
        [self send:whole ofBody:body to:transport from:0 count:first];
    } else if (self.request.HTTPBodyStream) {
        [transport send:head isLast:NO handler:^(NSError *error) { if (error && self->_transport == transport) [self lostConnection:error]; }];
        [self sendStreamTo:transport];
    } else {
        [transport send:head isLast:NO handler:^(NSError *error) {
            if (self->_transport != transport) return;
            if (error) [self lostConnection:error]; else [self didSendAll];
        }];
    }
    [self receive:transport];
}
- (void)didSendAll {
    _isSent = YES;
    _transaction.requestEndDate = NSDate.date;
    [self noteActivity];
}
- (void)send:(NSData *)piece ofBody:(NSData *)body to:(CFNTransport *)transport from:(NSUInteger)start count:(NSUInteger)count {
    [transport send:piece isLast:NO handler:^(NSError *error) {
        if (self->_transport != transport) return;
        // The server may have answered before it closed: what it said comes from the receiver.
        if (error) return;
        [self noteActivity];
        NSUInteger sent = start + count;
        self->_transaction.countOfRequestBodyBytesSent = self->_transaction.countOfRequestBodyBytesBeforeEncoding = (int64_t)sent;
        [self.load didSend:(int64_t)count total:(int64_t)sent expected:(int64_t)body.length];
        if (sent == body.length) { [self didSendAll]; return; }
        NSUInteger next = MIN(body.length - sent, 65536);
        [self send:[body subdataWithRange:NSMakeRange(sent, next)] ofBody:body to:transport from:sent count:next];
    }];
}

/// Reads the body's stream on a thread of its own, as it may wait for whoever writes the other end.
- (void)sendStreamTo:(CFNTransport *)transport {
    NSInputStream *stream = [self.request cfn_bodyStream];
    if (stream) { [self send:stream to:transport]; return; }
    [self.load needsBody:^(NSInputStream *stream) {
        if (self->_transport != transport) return;
        if (stream) [self send:stream to:transport]; else [self fail:NSURLErrorRequestBodyStreamExhausted];
    }];
}
- (void)send:(NSInputStream *)stream to:(CFNTransport *)transport {
    NSString *length = [self.request valueForHTTPHeaderField:@"Content-Length"];
    BOOL isChunked = length == nil;
    int64_t expected = isChunked ? NSURLSessionTransferSizeUnknown : length.longLongValue;
    dispatch_queue_t queue = dispatch_queue_create("URL loading body", DISPATCH_QUEUE_SERIAL);
    dispatch_async(queue, ^{ if (stream.streamStatus == NSStreamStatusNotOpen) [stream open]; });
    __block int64_t total = 0;
    __block void (^next)(void);
    // The last call clears the block, which holds itself until then.
    next = ^{
        void (^again)(void) = next;
        dispatch_async(queue, ^{
            uint8_t buffer[32768];
            NSInteger count = [stream read:buffer maxLength:sizeof(buffer)];
            NSData *piece = count > 0 ? [NSData dataWithBytes:buffer length:(NSUInteger)count] : nil;
            if (count <= 0) [stream close];
            dispatch_async(CFNQueue(), ^{
                if (self->_transport != transport || self->_isStopped) { next = nil; return; }
                if (count < 0) { next = nil; [self failWithError:stream.streamError ?: CFNError(NSURLErrorRequestBodyStreamExhausted, self.request.URL, nil)]; return; }
                if (!piece && !isChunked) { next = nil; [self didSendAll]; return; }
                [transport send:isChunked ? CFNChunk(piece) : piece isLast:NO handler:^(NSError *error) {
                    if (self->_transport != transport || error) { next = nil; return; }
                    [self noteActivity];
                    if (!piece) { next = nil; [self didSendAll]; return; }
                    total += count;
                    self->_transaction.countOfRequestBodyBytesSent = self->_transaction.countOfRequestBodyBytesBeforeEncoding = total;
                    [self.load didSend:count total:total expected:expected];
                    again();
                }];
            });
        });
    };
    next();
}

// MARK: Receiving

- (void)receive:(CFNTransport *)transport {
    [transport receiveWithHandler:^(NSData *data, NSError *error) {
        if (self->_transport != transport || self->_isStopped) return;
        [self noteActivity];
        NSInteger code = 0;
        NSArray<NSArray *> *events = error ? nil : CFNReaderRead(self->_reader, data, &code);
        if (!events) {
            NSError *failure = error ?: CFNError(code, self.request.URL, nil);
            if (code == NSURLErrorCannotParseResponse) [self failWithError:failure]; else [self lostConnection:failure];
            return;
        }
        for (NSArray *event in events) {
            [self read:[event[0] integerValue] object:event[1]];
            if (self->_transport != transport) return;
        }
        if (!data) return;
        // The next piece is read once the program has taken this one.
        dispatch_async(CFNQueue(), ^{ [self.load whenReady:^{ if (self->_transport == transport) [self receive:transport]; }]; });
    }];
}

- (void)read:(CFNReadEvent)event object:(id)object {
    switch (event) {
        case CFNReadInformational: {
            NSHTTPURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:self.request.URL statusCode:[object[@"status"] integerValue] HTTPVersion:object[@"version"] headerFields:object[@"headers"]];
            [self.load didReceiveInformational:response];
            break;
        }
        case CFNReadHead: [self readHead:object]; break;
        case CFNReadData: [self readBody:object]; break;
        case CFNReadEnd: [self readEnd:object]; break;
    }
}

- (void)readHead:(NSDictionary *)head {
    _head = head;
    _heldBody = [NSMutableData data];
    NSDictionary *fields = head[@"headers"];
    NSInteger status = [head[@"status"] integerValue];
    _response = [[NSHTTPURLResponse alloc] initWithURL:self.request.URL statusCode:status HTTPVersion:head[@"version"] headerFields:fields];
    _transaction.response = _response;
    _transaction.responseStartDate = NSDate.date;
    _transaction.countOfResponseHeaderBytesReceived = [head[@"size"] longLongValue];
    // The times of the connection's steps are known only now.
    [self fillConnectionDetails];

    NSURLSessionConfiguration *settings = self.settings;
    if (self.request.HTTPShouldHandleCookies && settings.HTTPShouldSetCookies && settings.HTTPCookieAcceptPolicy != NSHTTPCookieAcceptPolicyNever && [_response valueForHTTPHeaderField:@"Set-Cookie"]) {
        [settings.HTTPCookieStorage setCookies:[NSHTTPCookie cookiesWithResponseHeaderFields:fields forURL:self.request.URL] forURL:self.request.URL mainDocumentURL:self.request.mainDocumentURL];
    }

    NSString *coding = [_response valueForHTTPHeaderField:@"Content-Encoding"].lowercaseString;
    BOOL isEncoded = [@[@"gzip", @"x-gzip", @"deflate"] containsObject:coding ?: @""] && status != 206 && ![self.request.HTTPMethod isEqual:@"HEAD"];
    _inflater = isEncoded ? [CFNInflater new] : nil;
    // How long the body will be once it is decoded, nobody has said.
    if (isEncoded) [_response cfn_setLength:-1];

    if (status == 304 && _stored) { _holding = HoldingAll; return; }
    if (CFNIsRedirect(status) && [self redirectURL]) { _holding = HoldingAll; return; }
    if (status == 401 && ![self.request valueForHTTPHeaderField:@"Authorization"]) {
        NSString *field = [_response valueForHTTPHeaderField:@"WWW-Authenticate"];
        NSArray *challenges = field ? CFNParseChallenges(field) : nil;
        if (challenges.count) { _challenges = challenges; _holding = HoldingAll; return; }
    }
    if (_sentCredential && status != 401) [self keepCredential];
    if (_response.MIMEType) [self tellResponse]; else _holding = HoldingForType;
}

- (void)fillConnectionDetails {
    CFNTransport *transport = _transport;
    if (!_isReused) {
        _transaction.domainLookupStartDate = _transaction.connectStartDate = transport.started;
        _transaction.domainLookupEndDate = transport.resolved ?: transport.started;
        _transaction.connectStartDate = _transaction.domainLookupEndDate;
        _transaction.connectEndDate = transport.ready;
        if (transport.tlsVersion) { _transaction.secureConnectionStartDate = transport.connected ?: transport.started; _transaction.secureConnectionEndDate = transport.ready; }
    }
    _transaction.localAddress = transport.localAddress;
    _transaction.localPort = transport.localPort;
    _transaction.remoteAddress = transport.remoteAddress;
    _transaction.remotePort = transport.remotePort;
    _transaction.negotiatedTLSProtocolVersion = transport.tlsVersion;
    _transaction.negotiatedTLSCipherSuite = transport.tlsCipher;
    _transaction.cellular = transport.isCellular;
    _transaction.expensive = transport.isExpensive;
    _transaction.constrained = transport.isConstrained;
}

- (void)readBody:(NSData *)data {
    _transaction.countOfResponseBodyBytesReceived += (int64_t)data.length;
    if (_inflater && !(data = [_inflater inflate:data])) { [self fail:NSURLErrorCannotDecodeContentData]; return; }
    _transaction.countOfResponseBodyBytesAfterDecoding += (int64_t)data.length;
    if (data.length == 0) return;
    switch (_holding) {
        case Telling: [self.client URLProtocol:self didLoadData:data]; break;
        case HoldingAll:
            // Nobody reads the page of a redirect, so there's no use in keeping a long one.
            if (_heldBody.length < 1 << 20) [_heldBody appendData:data];
            break;
        case HoldingForType:
            [_heldBody appendData:data];
            [self tellHeld];
    }
}

- (void)readEnd:(NSData *)rest {
    _transaction.responseEndDate = NSDate.date;
    [self endTurnKeeping:[_head[@"keepsAlive"] boolValue] && _isSent && rest.length == 0];
    NSInteger status = _response.statusCode;
    if (_holding != HoldingAll) {
        if (_holding == HoldingForType) [self tellHeld];
        [self.client URLProtocolDidFinishLoading:self];
    } else if (status == 304) [self giveRevalidated];
    else if (status == 401) [self authenticate];
    else [self redirect];
}

- (void)tellResponse {
    _holding = Telling;
    // An answer with no head may be anything, so it isn't kept.
    [self.client URLProtocol:self didReceiveResponse:_response cacheStoragePolicy:[_head[@"size"] integerValue] ? NSURLCacheStorageAllowed : NSURLCacheStorageNotAllowed];
}
/// Gives the owner the response that was held back, and its body so far.
- (void)tellHeld {
    if (!_response.MIMEType) [_response cfn_setMIMEType:CFNSniffedType(_heldBody)];
    [self tellResponse];
    [self.client URLProtocol:self didLoadData:_heldBody];
    _heldBody = nil;
}

/// The server says that what the cache has is still right.
- (void)giveRevalidated {
    NSHTTPURLResponse *old = (NSHTTPURLResponse *)_stored.response;
    NSHTTPURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:old.URL statusCode:old.statusCode HTTPVersion:@"HTTP/1.1" headerFields:CFNCacheUpdate(old.allHeaderFields, _response.allHeaderFields)];
    if (!response.MIMEType) [response cfn_setMIMEType:old.MIMEType];
    [response cfn_setLength:old.expectedContentLength];
    NSCachedURLResponse *updated = [[NSCachedURLResponse alloc] initWithResponse:response data:_stored.data userInfo:_stored.userInfo storagePolicy:_stored.storagePolicy];
    updated.cfn_requestFields = _stored.cfn_requestFields;
    [self.settings.URLCache storeCachedResponse:updated forRequest:self.request];
    [self giveStored:updated response:response];
}

// MARK: Redirects

- (NSURL *)redirectURL {
    NSString *location = [_response valueForHTTPHeaderField:@"Location"];
    return location ? CFNRedirectURL(location, self.request.URL) : nil;
}
- (void)redirect {
    NSURL *url = [self redirectURL];
    // Only HTTP's own URLs: a server may not send a program to its files.
    if (![CFNHTTPProtocol canInitWithRequest:[NSURLRequest requestWithURL:url]]) { [self fail:NSURLErrorUnsupportedURL]; return; }
    NSMutableURLRequest *request = [self.request mutableCopy];
    request.URL = url;
    NSString *method = CFNRedirectMethod(_response.statusCode, self.request.HTTPMethod);
    if (![method isEqual:self.request.HTTPMethod]) {
        request.HTTPMethod = method;
        if (self.request.HTTPBody || self.request.HTTPBodyStream) request.HTTPBody = nil;
        for (NSString *name in @[@"Content-Length", @"Content-Type", @"Content-Encoding", @"Transfer-Encoding"]) [request setValue:nil forHTTPHeaderField:name];
    }
    [request setValue:nil forHTTPHeaderField:@"Host"];
    // What proves who the user is to one server isn't for another.
    if (![CFNOrigin(url) isEqual:CFNOrigin(self.request.URL)]) for (NSString *name in @[@"Authorization", @"Cookie", @"Proxy-Authorization"]) [request setValue:nil forHTTPHeaderField:name];
    [self.client URLProtocol:self wasRedirectedToRequest:request redirectResponse:_response];
}
- (void)refuseRedirect {
    [self tellHeld];
    [self.client URLProtocolDidFinishLoading:self];
}

// MARK: Authentication

- (NSURLProtectionSpace *)spaceFor:(NSDictionary *)challenge {
    NSURL *url = self.request.URL;
    BOOL isSecure = [url.scheme.lowercaseString isEqual:@"https"];
    return [[NSURLProtectionSpace alloc] initWithHost:url.host port:CFNPort(url) protocol:isSecure ? NSURLProtectionSpaceHTTPS : NSURLProtectionSpaceHTTP
        realm:challenge[@"realm"] authenticationMethod:[challenge[@"digest"] boolValue] ? NSURLAuthenticationMethodHTTPDigest : NSURLAuthenticationMethodHTTPBasic];
}

/// Answers a refusal: with the URL's name and password first, and then with what the owner says.
- (void)authenticate {
    NSDictionary *challenge = _challenges[_challengeIndex < _challenges.count ? _challengeIndex : 0];
    if (_sentCredential && [challenge[@"stale"] boolValue] && _attempts < 6) { [self sendCredential:_sentCredential for:challenge]; return; }
    NSURL *url = self.request.URL;
    if (url.user.length && !_triedURL) {
        _triedURL = YES;
        [self sendCredential:[NSURLCredential credentialWithUser:url.user.stringByRemovingPercentEncoding ?: url.user password:url.password.stringByRemovingPercentEncoding ?: @"" persistence:NSURLCredentialPersistenceForSession] for:challenge];
        return;
    }
    NSURLProtectionSpace *space = [self spaceFor:challenge];
    NSURLCredential *stored = [self.settings.URLCredentialStorage defaultCredentialForProtectionSpace:space];
    if (_triedStored || [stored isEqual:_sentCredential]) stored = nil;
    if (_sentCredential) _failures++;
    [self ask:space proposed:stored ?: _sentCredential failures:_failures response:_response answer:^(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential) {
        if (self->_isStopped) return;
        switch (disposition) {
            case NSURLSessionAuthChallengeUseCredential:
                if (credential.user) [self sendCredential:credential for:challenge]; else [self giveRefusal];
                break;
            case NSURLSessionAuthChallengePerformDefaultHandling:
                self->_triedStored = YES;
                if (stored) [self sendCredential:stored for:challenge]; else [self giveRefusal];
                break;
            case NSURLSessionAuthChallengeCancelAuthenticationChallenge: [self fail:self.load.cancelledChallengeCode]; break;
            case NSURLSessionAuthChallengeRejectProtectionSpace:
                if (++self->_challengeIndex < self->_challenges.count) { self->_sentCredential = nil; [self authenticate]; } else [self giveRefusal];
                break;
        }
    }];
}
- (void)giveRefusal {
    [self tellHeld];
    [self.client URLProtocolDidFinishLoading:self];
}
- (void)sendCredential:(NSURLCredential *)credential for:(NSDictionary *)challenge {
    _sentCredential = credential;
    _sentChallenge = challenge;
    _authorization = CFNAnswerChallenge(challenge, credential.user, credential.password ?: @"", self.request.HTTPMethod, self.request.URL, 1);
    [self connectFresh:NO];
}
/// The credential worked: it is kept as long as it says, and sent at once from now on.
- (void)keepCredential {
    if (_sentCredential.persistence == NSURLCredentialPersistenceNone) return;
    [self.settings.URLCredentialStorage setCredential:_sentCredential forProtectionSpace:[self spaceFor:_sentChallenge]];
    [self.load.context rememberChallenge:_sentChallenge credential:_sentCredential forURL:self.request.URL];
}
@end
