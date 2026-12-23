#import "Objects.h"
#import <netdb.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

/// The error of a stream: the numbers of C, and the object.
typedef struct { CFStreamError numbers; NSString *domain; } CFNStreamFailure;
static CFNStreamFailure HTTPFailure(int code) { return (CFNStreamFailure){{kCFStreamErrorDomainHTTP, code}, (__bridge NSString *)kCFErrorDomainCFNetwork}; }

/// QUIRK: a connection that ends without an answer has a number that no header names. Observed on macOS 27.0; TestHTTPStreams pins it.
static const int ConnectionLost = -4;

/// What a transport's error is for a stream: the cause below it.
static CFNStreamFailure TransportFailure(NSError *error) {
    for (NSError *cause = error; cause; cause = cause.userInfo[NSUnderlyingErrorKey]) {
        if ([cause.domain isEqual:NSPOSIXErrorDomain]) return (CFNStreamFailure){{kCFStreamErrorDomainPOSIX, (SInt32)cause.code}, cause.domain};
        if ([cause.domain isEqual:NSOSStatusErrorDomain]) return (CFNStreamFailure){{kCFStreamErrorDomainSSL, (SInt32)cause.code}, cause.domain};
    }
    if ([error.domain isEqual:NSURLErrorDomain] && error.code == NSURLErrorCannotFindHost) return (CFNStreamFailure){{kCFStreamErrorDomainNetDB, EAI_NONAME}, (__bridge NSString *)kCFErrorDomainCFNetwork};
    if ([error.domain isEqual:NSURLErrorDomain] && error.code == NSURLErrorSecureConnectionFailed) return (CFNStreamFailure){{kCFStreamErrorDomainSSL, errSSLNegotiation}, NSOSStatusErrorDomain};
    return HTTPFailure(ConnectionLost);
}

/// The stream of a response's body. Core Foundation's functions for streams call the methods of a subclass of NSInputStream, so that it is
/// a CFReadStreamRef, too.
///
/// The network's part runs on CFNQueue; `_condition` guards what the program's part sees of it.
HIDDEN @interface CFNHTTPStream : NSInputStream
- (instancetype)initWithRequest:(CFHTTPMessageRef)request body:(nullable CFReadStreamRef)body INITIALIZER;
@end

/// How much is read before the program takes it.
static const NSUInteger LargestBacklog = 1 << 17;

@implementation CFNHTTPStream {
    NSCondition *_condition;
    /// The request as it was given, and as it is sent, and the response.
    CFHTTPMessageRef _given, _sent, _response;
    CFReadStreamRef _body;
    NSURL *_url;
    NSMutableDictionary<NSString *, id> *_properties;
    NSStreamStatus _status;
    CFNStreamFailure _failure;
    NSMutableData *_data;
    int64_t _written;
    /// Whether everything was received, the program was told that there are bytes, and reading goes on.
    BOOL _isOver, _wasTold, _isReceiving;
    __weak id<NSStreamDelegate> _receiver;
    CFNMailbox *_mailbox;

    // Only used on CFNQueue.
    CFNTransport *_transport;
    id _reader;
    NSInteger _redirects;
    NSURL *_next;
}

- (instancetype)initWithRequest:(CFHTTPMessageRef)request body:(CFReadStreamRef)body {
    if ((self = [super initWithData:[NSData data]])) {
        _condition = [NSCondition new];
        _given = CFHTTPMessageCreateCopy(NULL, request);
        _body = body ? (CFReadStreamRef)CFRetain(body) : NULL;
        _url = CFBridgingRelease(CFHTTPMessageCopyRequestURL(request));
        _properties = [NSMutableDictionary dictionary];
        _data = [NSMutableData data];
        _mailbox = [CFNMailbox new];
    }
    return self;
}
- (void)dealloc {
    [_mailbox close];
    CFNTransport *transport = _transport;
    if (transport) dispatch_async(CFNQueue(), ^{ [transport close]; });
    if (_given) CFRelease(_given);
    if (_sent) CFRelease(_sent);
    if (_response) CFRelease(_response);
    if (_body) CFRelease(_body);
}

// MARK: The program's part

- (void)open {
    [_condition lock];
    BOOL isNew = _status == NSStreamStatusNotOpen;
    if (isNew) _status = NSStreamStatusOpen;
    [_condition unlock];
    if (!isNew) return;
    [self post:NSStreamEventOpenCompleted];
    dispatch_async(CFNQueue(), ^{ [self load:self->_given url:self->_url]; });
}
/// A stream that failed stays so.
- (void)close {
    [_condition lock];
    if (_status != NSStreamStatusError) _status = NSStreamStatusClosed;
    [_data setLength:0];
    [_condition broadcast];
    [_condition unlock];
    dispatch_async(CFNQueue(), ^{ [self endTransport]; });
}
- (NSStreamStatus)streamStatus {
    [_condition lock];
    NSStreamStatus status = _status;
    [_condition unlock];
    return status;
}
- (NSError *)streamError {
    [_condition lock];
    CFNStreamFailure failure = _failure;
    [_condition unlock];
    return failure.domain ? [NSError errorWithDomain:failure.domain code:[failure.domain isEqual:(__bridge NSString *)kCFErrorDomainCFNetwork] && failure.numbers.domain == kCFStreamErrorDomainNetDB ? kCFHostErrorUnknown : failure.numbers.error userInfo:nil] : nil;
}
/// What CFReadStreamGetError() asks a stream for. The method is private, and NSInputStream has it: its type was read from the class.
- (CFStreamError)_cfStreamError {
    [_condition lock];
    CFStreamError error = _failure.numbers;
    [_condition unlock];
    return error;
}
- (BOOL)hasBytesAvailable {
    [_condition lock];
    BOOL has = _data.length > 0;
    [_condition unlock];
    return has;
}
- (BOOL)getBuffer:(uint8_t **)buffer length:(NSUInteger *)length { return NO; }

/// Waits until there is something to read.
- (NSInteger)read:(uint8_t *)buffer maxLength:(NSUInteger)length {
    [_condition lock];
    while (_status == NSStreamStatusOpen && _data.length == 0 && !_isOver) [_condition wait];
    if (_status == NSStreamStatusAtEnd) { [_condition unlock]; return 0; }
    if (_status != NSStreamStatusOpen) { [_condition unlock]; return -1; }
    NSUInteger count = MIN(length, _data.length);
    [_data getBytes:buffer length:count];
    [_data replaceBytesInRange:NSMakeRange(0, count) withBytes:NULL length:0];
    _wasTold = NO;
    BOOL goesOn = !_isReceiving && !_isOver && _data.length < LargestBacklog;
    [self tellState];
    [_condition unlock];
    if (goesOn) dispatch_async(CFNQueue(), ^{ [self receive]; });
    return (NSInteger)count;
}
/// Tells of bytes, once until they are read, or of the end. Called with the lock.
- (void)tellState {
    if (_status != NSStreamStatusOpen) return;
    if (_data.length) {
        if (!_wasTold) { _wasTold = YES; [self post:NSStreamEventHasBytesAvailable]; }
    } else if (_isOver) {
        _status = NSStreamStatusAtEnd;
        [self post:NSStreamEventEndEncountered];
    }
}

- (id)propertyForKey:(NSStreamPropertyKey)key {
    [_condition lock];
    id value;
    if ([key isEqual:(__bridge id)kCFStreamPropertyHTTPResponseHeader]) value = (__bridge id)_response;
    else if ([key isEqual:(__bridge id)kCFStreamPropertyHTTPFinalRequest]) value = (__bridge id)_sent;
    else if ([key isEqual:(__bridge id)kCFStreamPropertyHTTPFinalURL]) value = _url;
    else if ([key isEqual:(__bridge id)kCFStreamPropertyHTTPRequestBytesWrittenCount]) value = @(_written);
    else if ([key isEqual:(__bridge id)kCFStreamPropertyHTTPShouldAutoredirect]) value = @([_properties[key] boolValue]);
    else value = _properties[key];
    [_condition unlock];
    return value;
}
- (BOOL)setProperty:(id)value forKey:(NSStreamPropertyKey)key {
    for (id fixed in @[(__bridge id)kCFStreamPropertyHTTPResponseHeader, (__bridge id)kCFStreamPropertyHTTPFinalRequest, (__bridge id)kCFStreamPropertyHTTPFinalURL, (__bridge id)kCFStreamPropertyHTTPRequestBytesWrittenCount])
        if ([key isEqual:fixed]) return NO;
    [_condition lock];
    _properties[key] = value;
    [_condition unlock];
    return YES;
}

// The client of a CFReadStreamRef is a delegate that Core Foundation makes.
- (id<NSStreamDelegate>)delegate { return _receiver ?: (id<NSStreamDelegate>)self; }
- (void)setDelegate:(id<NSStreamDelegate>)delegate { _receiver = delegate; }
- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox addTo:loop.getCFRunLoop mode:(__bridge CFRunLoopMode)mode]; }
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox removeFrom:loop.getCFRunLoop mode:(__bridge CFRunLoopMode)mode]; }
- (void)post:(NSStreamEvent)event {
    __weak CFNHTTPStream *weakSelf = self;
    [_mailbox post:^{
        CFNHTTPStream *self = weakSelf;
        if (!self) return;
        [self->_condition lock];
        BOOL isClosed = self->_status == NSStreamStatusClosed;
        [self->_condition unlock];
        id<NSStreamDelegate> receiver = self->_receiver;
        if (!isClosed && [receiver respondsToSelector:@selector(stream:handleEvent:)]) [receiver stream:self handleEvent:event];
    }];
}

// MARK: The network's part

- (void)endTransport {
    [_transport close];
    _transport = nil;
}
- (void)fail:(CFNStreamFailure)failure {
    [self endTransport];
    [_condition lock];
    if (_status == NSStreamStatusOpen && !_isOver) {
        _status = NSStreamStatusError;
        _failure = failure;
        [self post:NSStreamEventErrorOccurred];
    }
    [_condition broadcast];
    [_condition unlock];
}
- (void)setResponse:(CFHTTPMessageRef CF_CONSUMED)response {
    CFNMessageSetOrigin(response, _url);
    [_condition lock];
    if (_response) CFRelease(_response);
    _response = response;
    [_condition unlock];
}

/// The request with the fields that every one has. A redirected one leaves out what is for another server.
static CFHTTPMessageRef CF_RETURNS_RETAINED Complete(CFHTTPMessageRef request, NSURL *url, BOOL hasStream) {
    CFHTTPMessageRef whole = CFHTTPMessageCreateCopy(NULL, request);
    NSData *body = CFBridgingRelease(CFHTTPMessageCopyBody(whole));
    void (^add)(CFStringRef, NSString *) = ^(CFStringRef name, NSString *value) {
        NSString *given = CFBridgingRelease(CFHTTPMessageCopyHeaderFieldValue(whole, name));
        if (!given) CFHTTPMessageSetHeaderFieldValue(whole, name, (__bridge CFStringRef)value);
    };
    add(CFSTR("Host"), CFNHostField(url));
    NSString *length = CFBridgingRelease(CFHTTPMessageCopyHeaderFieldValue(whole, CFSTR("Content-Length")));
    if (hasStream && !length) add(CFSTR("Transfer-Encoding"), @"Chunked");
    if (body.length) add(CFSTR("Content-Length"), [NSString stringWithFormat:@"%lu", (unsigned long)body.length]);
    add(CFSTR("Connection"), @"close");
    add(CFSTR("User-Agent"), CFNUserAgent());
    return whole;
}

- (void)load:(CFHTTPMessageRef)request url:(NSURL *)url {
    if (!url.host.length) { [self fail:HTTPFailure(kCFStreamErrorHTTPBadURL)]; return; }
    CFReadStreamRef body = _redirects == 0 ? _body : NULL;
    CFHTTPMessageRef sent = Complete(request, url, body != NULL);
    [_condition lock];
    if (_sent) CFRelease(_sent);
    _sent = sent;
    _url = url;
    _written = 0;
    NSDictionary *security = _properties[(__bridge id)kCFStreamPropertySSLSettings];
    BOOL isOpen = _status == NSStreamStatusOpen;
    [_condition unlock];
    if (!isOpen) return;

    BOOL isSecure = [url.scheme.lowercaseString isEqual:@"https"];
    CFNTransport *transport = [[CFNTransport alloc] initWithHost:url.host port:CFNPort(url) isSecure:isSecure request:nil context:CFNContext.sharedContext];
    if ([security isKindOfClass:NSDictionary.class] && [security[(__bridge id)kCFStreamSSLValidatesCertificateChain] isEqual:@NO]) transport.trustHandler = ^(SecTrustRef trust, void (^answer)(BOOL)) { answer(YES); };
    _transport = transport;
    _reader = CFNReaderMake(CFBridgingRelease(CFHTTPMessageCopyRequestMethod(sent)));
    __weak CFNHTTPStream *weakSelf = self;
    [transport openWithHandler:^(NSError *error) {
        CFNHTTPStream *self = weakSelf;
        if (!self || self->_transport != transport) return;
        if (error) { [self fail:TransportFailure(error)]; return; }
        [self send:sent body:body to:transport];
    }];
}

- (void)send:(CFHTTPMessageRef)message body:(CFReadStreamRef)body to:(CFNTransport *)transport {
    NSData *bytes = CFBridgingRelease(CFHTTPMessageCopySerializedMessage(message)), *own = CFBridgingRelease(CFHTTPMessageCopyBody(message));
    __weak CFNHTTPStream *weakSelf = self;
    [transport send:bytes isLast:NO handler:^(NSError *error) { if (!error) [weakSelf didWrite:(int64_t)own.length]; }];
    if (body) {
        NSString *coding = CFBridgingRelease(CFHTTPMessageCopyHeaderFieldValue(message, CFSTR("Transfer-Encoding")));
        BOOL isChunked = [coding.lowercaseString isEqual:@"chunked"];
        id source = (__bridge id)body;
        // Reading may take long, so that it has a queue of its own.
        dispatch_async(dispatch_queue_create("Request body", DISPATCH_QUEUE_SERIAL), ^{ [CFNHTTPStream sendStream:(__bridge CFReadStreamRef)source to:transport isChunked:isChunked for:weakSelf]; });
    }
    [self receive];
}
- (void)didWrite:(int64_t)count {
    [_condition lock];
    _written += count;
    [_condition unlock];
}
+ (void)sendStream:(CFReadStreamRef)body to:(CFNTransport *)transport isChunked:(BOOL)isChunked for:(CFNHTTPStream *)stream {
    __weak CFNHTTPStream *weakStream = stream;
    stream = nil;
    uint8_t buffer[16384];
    if (CFReadStreamGetStatus(body) == kCFStreamStatusNotOpen) CFReadStreamOpen(body);
    CFIndex count;
    dispatch_semaphore_t isSent = dispatch_semaphore_create(0);
    __block BOOL works = YES;
    while (works && (count = CFReadStreamRead(body, buffer, sizeof buffer)) > 0) {
        NSData *piece = [NSData dataWithBytes:buffer length:(NSUInteger)count];
        dispatch_async(CFNQueue(), ^{
            [transport send:isChunked ? CFNChunk(piece) : piece isLast:NO handler:^(NSError *error) {
                works = !error;
                if (!error) [weakStream didWrite:(int64_t)piece.length];
                dispatch_semaphore_signal(isSent);
            }];
        });
        dispatch_semaphore_wait(isSent, DISPATCH_TIME_FOREVER);
    }
    BOOL failed = CFReadStreamGetStatus(body) == kCFStreamStatusError;
    CFReadStreamClose(body);
    dispatch_async(CFNQueue(), ^{
        // The server can't know that a body was cut short, unless the connection ends.
        if (failed) [weakStream fail:HTTPFailure(kCFStreamErrorHTTPParseFailure)];
        else if (isChunked) [transport send:CFNChunk(nil) isLast:NO handler:^(NSError *error) {}];
    });
}

- (void)receive {
    CFNTransport *transport = _transport;
    if (!transport) return;
    [_condition lock];
    BOOL goesOn = !_isReceiving && !_isOver && _status == NSStreamStatusOpen;
    if (goesOn) _isReceiving = YES;
    [_condition unlock];
    if (!goesOn) return;
    __weak CFNHTTPStream *weakSelf = self;
    [transport receiveWithHandler:^(NSData *data, NSError *error) {
        CFNHTTPStream *self = weakSelf;
        if (!self || self->_transport != transport) return;
        [self->_condition lock];
        self->_isReceiving = NO;
        [self->_condition unlock];
        [self received:data error:error];
    }];
}

- (void)received:(NSData *)data error:(NSError *)error {
    NSInteger code = 0;
    CFNTransport *transport = _transport;
    NSArray<NSArray *> *events = error ? nil : CFNReaderRead(_reader, data, &code);
    if (!events) {
        // QUIRK: a body that ends too early is no error. Observed on macOS 27.0; TestHTTPStreams pins it.
        if (_response && !_next) { [self end]; return; }
        [self setResponse:CFHTTPMessageCreateEmpty(NULL, false)];
        [self fail:error ? TransportFailure(error) : HTTPFailure(code == NSURLErrorCannotParseResponse ? kCFStreamErrorHTTPParseFailure : ConnectionLost)];
        return;
    }
    for (NSArray *event in events) {
        switch ((CFNReadEvent)[event[0] integerValue]) {
            case CFNReadInformational: break;
            case CFNReadHead: [self readHead:event[1]]; break;
            case CFNReadData: if (!_next) [self readBody:event[1]]; break;
            case CFNReadEnd: if (!_next) [self end]; break;
        }
        if (_next) { [self follow]; return; }
        if (_transport != transport) return;
    }
    if (!data) { [self end]; return; }
    [_condition lock];
    BOOL isFull = _data.length >= LargestBacklog;
    [_condition unlock];
    if (!isFull) [self receive];
}

- (void)readHead:(NSDictionary *)head {
    NSString *version = head[@"version"];
    // An answer without a head is a body alone.
    BOOL isMessage = ![version isEqual:@"HTTP/0.9"];
    CFHTTPMessageRef response = isMessage ? CFHTTPMessageCreateResponse(NULL, [head[@"status"] integerValue], (__bridge CFStringRef)head[@"reason"], (__bridge CFStringRef)version) : CFHTTPMessageCreateEmpty(NULL, false);
    NSDictionary<NSString *, NSString *> *fields = head[@"headers"];
    for (NSString *name in [fields.allKeys sortedArrayUsingSelector:@selector(compare:)]) {
        // The program gets the body without its chunks.
        BOOL isCoding = [name.lowercaseString isEqual:@"transfer-encoding"] && [fields[name].lowercaseString isEqual:@"chunked"];
        CFHTTPMessageSetHeaderFieldValue(response, (__bridge CFStringRef)name, (__bridge CFStringRef)(isCoding ? @"Identity" : fields[name]));
    }
    [self setResponse:response];
    [_condition lock];
    BOOL follows = [_properties[(__bridge id)kCFStreamPropertyHTTPShouldAutoredirect] boolValue];
    [_condition unlock];
    NSString *location = CFBridgingRelease(CFHTTPMessageCopyHeaderFieldValue(response, CFSTR("Location")));
    NSInteger status = [head[@"status"] integerValue];
    if (!follows || !location || !CFNIsRedirect(status)) return;
    // The stream of a body can't be read again.
    NSString *method = CFBridgingRelease(CFHTTPMessageCopyRequestMethod(_sent));
    if (_body && [CFNRedirectMethod(status, method) isEqual:method]) return;
    _next = CFNRedirectURL(location, _url);
}
- (void)follow {
    NSURL *url = _next;
    _next = nil;
    [self endTransport];
    if (++_redirects > CFNRedirectLimit()) { [self fail:HTTPFailure(kCFStreamErrorHTTPRedirectionLoop)]; return; }
    NSInteger status = CFHTTPMessageGetResponseStatusCode(_response);
    NSString *former = CFBridgingRelease(CFHTTPMessageCopyRequestMethod(_given)), *method = CFNRedirectMethod(status, former), *version = CFBridgingRelease(CFHTTPMessageCopyVersion(_given));
    BOOL isSame = [CFNOrigin(url) isEqual:CFNOrigin(_url)], keepsBody = [method isEqual:former];
    CFHTTPMessageRef request = CFHTTPMessageCreateRequest(NULL, (__bridge CFStringRef)method, (__bridge CFURLRef)url, (__bridge CFStringRef)(version ?: @"HTTP/1.1"));
    NSDictionary<NSString *, NSString *> *fields = CFBridgingRelease(CFHTTPMessageCopyAllHeaderFields(_given));
    NSSet *ofServer = [NSSet setWithObjects:@"host", @"authorization", @"cookie", nil], *ofBody = [NSSet setWithObjects:@"content-length", @"content-type", @"transfer-encoding", nil];
    for (NSString *name in fields) {
        if ((!isSame && [ofServer containsObject:name.lowercaseString]) || (!keepsBody && [ofBody containsObject:name.lowercaseString])) continue;
        CFHTTPMessageSetHeaderFieldValue(request, (__bridge CFStringRef)name, (__bridge CFStringRef)fields[name]);
    }
    NSData *body = keepsBody ? CFBridgingRelease(CFHTTPMessageCopyBody(_given)) : nil;
    if (body) CFHTTPMessageSetBody(request, (__bridge CFDataRef)body);
    CFRelease(_given);
    _given = request;
    [_condition lock];
    if (_response) CFRelease(_response);
    _response = NULL;
    [_condition unlock];
    [self load:_given url:url];
}
- (void)readBody:(NSData *)data {
    [_condition lock];
    if (_status == NSStreamStatusOpen) {
        [_data appendData:data];
        [self tellState];
    }
    [_condition broadcast];
    [_condition unlock];
}
- (void)end {
    [self endTransport];
    [_condition lock];
    _isOver = YES;
    [self tellState];
    [_condition broadcast];
    [_condition unlock];
}
@end

CFReadStreamRef CFReadStreamCreateForHTTPRequest(CFAllocatorRef allocator, CFHTTPMessageRef request) {
    return (__bridge_retained CFReadStreamRef)[[CFNHTTPStream alloc] initWithRequest:request body:NULL];
}
CFReadStreamRef CFReadStreamCreateForStreamedHTTPRequest(CFAllocatorRef allocator, CFHTTPMessageRef request, CFReadStreamRef body) {
    return (__bridge_retained CFReadStreamRef)[[CFNHTTPStream alloc] initWithRequest:request body:body];
}

// MARK: - FTP

/// FTP isn't spoken here: opening one of its streams fails, as a server's port that nobody listens on does.
static const int NoProtocol = EPROTONOSUPPORT;
#define FAILING_STREAM \
    { \
        BOOL _wasOpened, _isClosed; \
        NSMutableDictionary<NSString *, id> *_properties; \
        __weak id<NSStreamDelegate> _receiver; \
        CFNMailbox *_mailbox; \
    } \
    - (void)prepare { _properties = [NSMutableDictionary dictionary]; _mailbox = [CFNMailbox new]; } \
    - (void)dealloc { [_mailbox close]; } \
    - (void)open { \
        if (_wasOpened) return; \
        _wasOpened = YES; \
        __weak __typeof__(self) weakSelf = self; \
        [_mailbox post:^{ \
            __typeof__(self) self = weakSelf; \
            if (self && !self->_isClosed && [self->_receiver respondsToSelector:@selector(stream:handleEvent:)]) [self->_receiver stream:self handleEvent:NSStreamEventErrorOccurred]; \
        }]; \
    } \
    - (void)close { _isClosed = YES; } \
    - (NSStreamStatus)streamStatus { return _wasOpened ? NSStreamStatusError : _isClosed ? NSStreamStatusClosed : NSStreamStatusNotOpen; } \
    - (NSError *)streamError { return _wasOpened ? [NSError errorWithDomain:NSPOSIXErrorDomain code:NoProtocol userInfo:nil] : nil; } \
    - (CFStreamError)_cfStreamError { return _wasOpened ? (CFStreamError){kCFStreamErrorDomainPOSIX, NoProtocol} : (CFStreamError){0, 0}; } \
    - (id)propertyForKey:(NSStreamPropertyKey)key { return _properties[key]; } \
    - (BOOL)setProperty:(id)value forKey:(NSStreamPropertyKey)key { _properties[key] = value; return YES; } \
    - (id<NSStreamDelegate>)delegate { return _receiver ?: (id<NSStreamDelegate>)self; } \
    - (void)setDelegate:(id<NSStreamDelegate>)delegate { _receiver = delegate; } \
    - (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox addTo:loop.getCFRunLoop mode:(__bridge CFRunLoopMode)mode]; } \
    - (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox removeFrom:loop.getCFRunLoop mode:(__bridge CFRunLoopMode)mode]; }

HIDDEN @interface CFNFTPInput : NSInputStream
@end
@implementation CFNFTPInput
FAILING_STREAM
- (NSInteger)read:(uint8_t *)buffer maxLength:(NSUInteger)length { return -1; }
- (BOOL)getBuffer:(uint8_t **)buffer length:(NSUInteger *)length { return NO; }
- (BOOL)hasBytesAvailable { return NO; }
@end
HIDDEN @interface CFNFTPOutput : NSOutputStream
@end
@implementation CFNFTPOutput
FAILING_STREAM
- (NSInteger)write:(const uint8_t *)buffer maxLength:(NSUInteger)length { return -1; }
- (BOOL)hasSpaceAvailable { return NO; }
@end

CFReadStreamRef CFReadStreamCreateWithFTPURL(CFAllocatorRef allocator, CFURLRef url) {
    CFNFTPInput *stream = [[CFNFTPInput alloc] initWithData:[NSData data]];
    [stream prepare];
    return (__bridge_retained CFReadStreamRef)stream;
}
CFWriteStreamRef CFWriteStreamCreateWithFTPURL(CFAllocatorRef allocator, CFURLRef url) {
    CFNFTPOutput *stream = [[CFNFTPOutput alloc] initToMemory];
    [stream prepare];
    return (__bridge_retained CFWriteStreamRef)stream;
}
