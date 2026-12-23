#import "Internal.h"
#import <arpa/inet.h>
#import <dns_sd.h>
#import <sys/socket.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

static NSDictionary<NSString *, NSNumber *> *Failure(NSInteger code, int domain) {
    return @{NSNetServicesErrorCode: @(code), NSNetServicesErrorDomain: @(domain)};
}
static NSDictionary<NSString *, NSNumber *> *ServiceFailure(NSInteger code) { return Failure(code, (int)kCFStreamErrorDomainNetServices); }
static NSString *Text(const char *text) { return text ? @(text) ?: @"" : @""; }

/// The queue on which the daemon answers. Nothing of the program's runs on it.
static dispatch_queue_t ServiceQueue(void) {
    static dispatch_queue_t queue;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ queue = dispatch_queue_create("Bonjour", DISPATCH_QUEUE_SERIAL); });
    return queue;
}

// MARK: - Run loops

/// Runs blocks in the run loops that a service or a browser is scheduled in, which are those of the thread that first uses it if the
/// program chose none.
HIDDEN @interface CFNMailbox : NSObject
- (void)addTo:(NSRunLoop *)loop mode:(NSRunLoopMode)mode;
- (void)removeFrom:(NSRunLoop *)loop mode:(NSRunLoopMode)mode;
- (void)scheduleIfNeeded;
- (void)post:(dispatch_block_t)block;
- (void)close;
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
/// The source keeps the mailbox until this.
- (void)close { CFRunLoopSourceInvalidate(_source); }
- (void)addTo:(NSRunLoop *)loop mode:(NSRunLoopMode)mode {
    @synchronized (self) { if (![_places containsObject:@[loop, mode]]) [_places addObject:@[loop, mode]]; }
    CFRunLoopAddSource(loop.getCFRunLoop, _source, (__bridge CFRunLoopMode)mode);
    CFRunLoopWakeUp(loop.getCFRunLoop);
}
- (void)removeFrom:(NSRunLoop *)loop mode:(NSRunLoopMode)mode {
    @synchronized (self) { [_places removeObject:@[loop, mode]]; }
    CFRunLoopRemoveSource(loop.getCFRunLoop, _source, (__bridge CFRunLoopMode)mode);
}
- (void)scheduleIfNeeded {
    @synchronized (self) { if (_places.count) return; }
    [self addTo:NSRunLoop.currentRunLoop mode:NSDefaultRunLoopMode];
}
- (void)post:(dispatch_block_t)block {
    NSArray<NSArray *> *places;
    @synchronized (self) {
        [_blocks addObject:block];
        places = [_places copy];
    }
    CFRunLoopSourceSignal(_source);
    for (NSArray *place in places) CFRunLoopWakeUp([place[0] getCFRunLoop]);
}
@end

// MARK: - Requests

/// What was asked of the daemon, with its answers. The handlers run on ServiceQueue(), and never after `cancel`.
HIDDEN @interface CFNServiceRequest : NSObject {
@public
    void (^registered)(DNSServiceErrorType error, NSString *name, NSString *domain);
    void (^resolved)(DNSServiceErrorType error, NSString *host, NSInteger port, NSData *text, uint32_t interface);
    void (^addressed)(BOOL isAdded, NSData *address, BOOL hasMore);
    void (^texted)(NSData *text);
    /// A service, or a domain with an empty name and type.
    void (^found)(DNSServiceErrorType error, BOOL isAdded, BOOL hasMore, uint32_t interface, NSArray<NSString *> *item);
    /// Of a resolution, on ServiceQueue().
    NSString *host;
    NSInteger port;
    NSData *text;
    NSMutableArray<NSData *> *addresses;
    BOOL wasTold;
}
/// Asks something. The block fills in the reference, with this object as the context of the callback.
- (DNSServiceErrorType)start:(DNSServiceErrorType (^)(DNSServiceRef *reference, void *context))ask;
- (DNSServiceErrorType)updateText:(NSData *)text;
/// Listens on a port, or any if it is 0, and returns the port, or 0 with the error in errno.
- (int)listenOn:(int)wanted accepted:(void (^)(int connection))accepted;
- (void)cancel;
@end

@implementation CFNServiceRequest {
    NSMutableArray<NSValue *> *_references;
    NSMutableArray<dispatch_source_t> *_listeners;
    BOOL _isOver;
}
- (instancetype)init {
    if ((self = [super init])) {
        _references = [NSMutableArray array];
        _listeners = [NSMutableArray array];
        addresses = [NSMutableArray array];
    }
    return self;
}
- (DNSServiceErrorType)start:(DNSServiceErrorType (^)(DNSServiceRef *, void *))ask {
    if (_isOver) return kDNSServiceErr_Unknown;
    DNSServiceRef reference = NULL;
    void *context = (__bridge_retained void *)self;
    DNSServiceErrorType error = ask(&reference, context);
    if (error == kDNSServiceErr_NoError) {
        error = DNSServiceSetDispatchQueue(reference, ServiceQueue());
        if (error != kDNSServiceErr_NoError) DNSServiceRefDeallocate(reference);
    }
    // Each reference has the request once.
    if (error != kDNSServiceErr_NoError) CFRelease(context); else [_references addObject:[NSValue valueWithPointer:reference]];
    return error;
}
- (DNSServiceErrorType)updateText:(NSData *)record {
    DNSServiceRef reference = _references.firstObject.pointerValue;
    if (!reference) return kDNSServiceErr_Invalid;
    // A TXT record has at least one string, which may be empty.
    NSData *data = record.length ? record : [NSData dataWithBytes:"" length:1];
    return DNSServiceUpdateRecord(reference, NULL, 0, (uint16_t)data.length, data.bytes, 0);
}
- (int)listenOn:(int)wanted accepted:(void (^)(int))accepted {
    int chosen = 0;
    for (NSNumber *family in @[@AF_INET, @AF_INET6]) {
        int listener = socket(family.intValue, SOCK_STREAM, 0), yes = 1;
        if (listener < 0) continue;
        setsockopt(listener, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);
        uint16_t number = htons((uint16_t)(chosen ?: wanted));
        struct sockaddr_in four = {.sin_len = sizeof four, .sin_family = AF_INET, .sin_port = number};
        struct sockaddr_in6 six = {.sin6_len = sizeof six, .sin6_family = AF_INET6, .sin6_port = number};
        BOOL isSix = family.intValue == AF_INET6;
        if (isSix) setsockopt(listener, IPPROTO_IPV6, IPV6_V6ONLY, &yes, sizeof yes);
        struct sockaddr *address = isSix ? (struct sockaddr *)&six : (struct sockaddr *)&four;
        socklen_t length = address->sa_len;
        if (bind(listener, address, length) != 0 || listen(listener, 128) != 0 || getsockname(listener, address, &length) != 0) {
            int error = errno;
            close(listener);
            errno = error;
            continue;
        }
        chosen = ntohs(isSix ? six.sin6_port : four.sin_port);
        fcntl(listener, F_SETFL, O_NONBLOCK);
        dispatch_source_t source = dispatch_source_create(DISPATCH_SOURCE_TYPE_READ, (uintptr_t)listener, 0, ServiceQueue());
        dispatch_source_set_event_handler(source, ^{
            int connection = accept(listener, NULL, NULL);
            if (connection < 0) return;
            fcntl(connection, F_SETFL, 0);
            accepted(connection);
        });
        dispatch_source_set_cancel_handler(source, ^{ close(listener); });
        dispatch_resume(source);
        [_listeners addObject:source];
    }
    return chosen;
}
- (void)cancel {
    if (_isOver) return;
    _isOver = YES;
    for (dispatch_source_t source in _listeners) dispatch_source_cancel(source);
    [_listeners removeAllObjects];
    registered = nil;
    resolved = nil;
    addressed = nil;
    texted = nil;
    found = nil;
    for (NSValue *reference in _references) {
        DNSServiceRefDeallocate(reference.pointerValue);
        CFRelease((__bridge CFTypeRef)self);
    }
    [_references removeAllObjects];
}

static void DNSSD_API Registered(DNSServiceRef reference, DNSServiceFlags flags, DNSServiceErrorType error, const char *name, const char *type, const char *domain, void *context) {
    CFNServiceRequest *request = (__bridge CFNServiceRequest *)context;
    if (request->registered) request->registered(error, Text(name), Text(domain));
}
static void DNSSD_API Resolved(DNSServiceRef reference, DNSServiceFlags flags, uint32_t interface, DNSServiceErrorType error, const char *name, const char *host, uint16_t port, uint16_t length, const unsigned char *record, void *context) {
    CFNServiceRequest *request = (__bridge CFNServiceRequest *)context;
    if (request->resolved) request->resolved(error, Text(host), ntohs(port), [NSData dataWithBytes:record length:record ? length : 0], interface);
}
static void DNSSD_API Addressed(DNSServiceRef reference, DNSServiceFlags flags, uint32_t interface, DNSServiceErrorType error, const char *host, const struct sockaddr *address, uint32_t life, void *context) {
    CFNServiceRequest *request = (__bridge CFNServiceRequest *)context;
    BOOL isUsable = error == kDNSServiceErr_NoError && address && (address->sa_family == AF_INET || address->sa_family == AF_INET6);
    if (request->addressed) request->addressed(flags & kDNSServiceFlagsAdd, isUsable ? [NSData dataWithBytes:address length:address->sa_len] : nil, flags & kDNSServiceFlagsMoreComing);
}
static void DNSSD_API Texted(DNSServiceRef reference, DNSServiceFlags flags, uint32_t interface, DNSServiceErrorType error, const char *name, uint16_t type, uint16_t class, uint16_t length, const void *record, uint32_t life, void *context) {
    CFNServiceRequest *request = (__bridge CFNServiceRequest *)context;
    if (request->texted && error == kDNSServiceErr_NoError && flags & kDNSServiceFlagsAdd) request->texted([NSData dataWithBytes:record length:length]);
}
static void DNSSD_API Browsed(DNSServiceRef reference, DNSServiceFlags flags, uint32_t interface, DNSServiceErrorType error, const char *name, const char *type, const char *domain, void *context) {
    CFNServiceRequest *request = (__bridge CFNServiceRequest *)context;
    if (request->found) request->found(error, flags & kDNSServiceFlagsAdd, flags & kDNSServiceFlagsMoreComing, interface, @[Text(name), Text(type), Text(domain)]);
}
static void DNSSD_API Enumerated(DNSServiceRef reference, DNSServiceFlags flags, uint32_t interface, DNSServiceErrorType error, const char *domain, void *context) {
    CFNServiceRequest *request = (__bridge CFNServiceRequest *)context;
    if (request->found) request->found(error, flags & kDNSServiceFlagsAdd, flags & kDNSServiceFlagsMoreComing, interface, @[@"", @"", Text(domain)]);
}
@end

/// An address with a port.
static NSData *AddressWithPort(NSData *address, NSInteger port) {
    NSMutableData *result = [address mutableCopy];
    // The port is at the same place in both kinds of addresses.
    ((struct sockaddr_in *)result.mutableBytes)->sin_port = htons((uint16_t)port);
    return result;
}

/// A connection that is closed if nobody takes it.
HIDDEN @interface CFNAcceptedConnection : NSObject {
@public
    int handle;
}
@end
@implementation CFNAcceptedConnection
- (void)dealloc { if (handle >= 0) close(handle); }
@end

// MARK: - Services

@interface NSNetService ()
- (BOOL)cfn_hasRequest:(CFNServiceRequest *)request;
@end
typedef void (^CFNServiceTeller)(void (^block)(NSNetService *service));
/// What runs blocks in the run loops of a service, as long as it still has the request by then. It doesn't hold the service, which may
/// go away at any time but not on ServiceQueue().
static CFNServiceTeller Teller(NSNetService *service, CFNMailbox *mailbox, CFNServiceRequest *request) {
    __weak NSNetService *weakService = service;
    __weak CFNServiceRequest *weakRequest = request;
    return ^(void (^block)(NSNetService *)) {
        [mailbox post:^{
            NSNetService *service = weakService;
            CFNServiceRequest *request = weakRequest;
            if (request && [service cfn_hasRequest:request]) block(service);
        }];
    };
}

@implementation NSNetService {
    NSString *_serviceDomain, *_serviceType, *_serviceName, *_host;
    NSInteger _number;
    NSData *_text;
    NSArray<NSData *> *_places;
    __unsafe_unretained id<NSNetServiceDelegate> _receiver;
    BOOL _hasPeers, _isPublishing;
    CFNMailbox *_mailbox;
    /// What is published or resolved, and what is monitored.
    CFNServiceRequest *_request, *_monitor;
}

- (instancetype)initWithDomain:(NSString *)domain type:(NSString *)type name:(NSString *)name port:(int)port {
    if (!domain || !type || !name) return nil;
    if ((self = [super init])) {
        _serviceDomain = [domain copy];
        _serviceType = [type copy];
        _serviceName = [name copy];
        _number = port;
        _text = [NSData data];
        _places = @[];
        _mailbox = [CFNMailbox new];
    }
    return self;
}
- (instancetype)initWithDomain:(NSString *)domain type:(NSString *)type name:(NSString *)name { return [self initWithDomain:domain type:type name:name port:-1]; }
/// QUIRK: there is no service without a name and type. Observed on macOS 27.0; TestServices pins it.
- (instancetype)init { return [self initWithDomain:(NSString *_Nonnull)nil type:@"" name:@""]; }
- (void)dealloc {
    CFNServiceRequest *request = _request, *monitor = _monitor;
    dispatch_sync(ServiceQueue(), ^{ [request cancel]; [monitor cancel]; });
    [_mailbox close];
}

- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox addTo:loop mode:mode]; }
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox removeFrom:loop mode:mode]; }

- (id<NSNetServiceDelegate>)delegate { return _receiver; }
- (void)setDelegate:(id<NSNetServiceDelegate>)delegate { _receiver = delegate; }
- (BOOL)includesPeerToPeer { return _hasPeers; }
- (void)setIncludesPeerToPeer:(BOOL)value { _hasPeers = value; }
- (NSString *)domain { return _serviceDomain; }
- (NSString *)type { return _serviceType; }
- (NSString *)name { return _serviceName; }
- (NSString *)hostName { return _host; }
- (NSArray<NSData *> *)addresses { return _places; }
- (NSInteger)port { return _number; }

- (NSString *)description { return [NSString stringWithFormat:@"<%@ %p> %@ %@ %@ %ld", self.class, self, _serviceDomain, _serviceType, _serviceName, (long)_number]; }
/// Services with the same domain, type and name are equal, as those are written.
- (BOOL)isEqual:(NSNetService *)other {
    return other == self || ([other isKindOfClass:NSNetService.class] && [_serviceName isEqual:other.name] && [_serviceType isEqual:other.type] && [_serviceDomain isEqual:other.domain]);
}
- (NSUInteger)hash { return _serviceName.hash ^ _serviceType.hash; }

- (BOOL)cfn_hasRequest:(CFNServiceRequest *)request { return request == _request || request == _monitor; }
- (DNSServiceFlags)peerFlags { return _hasPeers ? kDNSServiceFlagsIncludeAWDL : 0; }
- (void)failToPublish:(NSDictionary *)error {
    if ([_receiver respondsToSelector:@selector(netService:didNotPublish:)]) [_receiver netService:self didNotPublish:error];
}
- (void)failToResolve:(NSDictionary *)error {
    if ([_receiver respondsToSelector:@selector(netService:didNotResolve:)]) [_receiver netService:self didNotResolve:error];
}
- (void)endRequest {
    CFNServiceRequest *request = _request;
    _request = nil;
    _isPublishing = NO;
    if (request) dispatch_sync(ServiceQueue(), ^{ [request cancel]; });
}
- (void)stop {
    [self endRequest];
    // QUIRK: a service that did nothing says that it stopped, too. Observed on macOS 27.0; TestServices pins it.
    if ([_receiver respondsToSelector:@selector(netServiceDidStop:)]) [_receiver netServiceDidStop:self];
}

// MARK: Publishing

/// QUIRK: a service with a name of its own isn't renamed here, though the option for that wasn't given. Observed on macOS 27.0;
/// TestServices pins it.
- (void)publish { [self publishWithOptions:_serviceName.length ? NSNetServiceNoAutoRename : 0]; }
- (void)publishWithOptions:(NSNetServiceOptions)options {
    if (_number < 0) [NSException raise:NSInvalidArgumentException format:@"%s: the service has no port to publish", __func__];
    if (_request && !_isPublishing) { [self failToPublish:ServiceFailure(NSNetServicesActivityInProgress)]; return; }
    [self endRequest];
    [_mailbox scheduleIfNeeded];

    CFNServiceRequest *request = [CFNServiceRequest new];
    CFNServiceTeller tell = Teller(self, _mailbox, request);
    request->registered = ^(DNSServiceErrorType error, NSString *name, NSString *domain) {
        tell(^(NSNetService *service) {
            if (error == kDNSServiceErr_NoError) [service publishedAs:name inDomain:domain];
            else [service endRequestWithFailure:ServiceFailure(CFNServiceErrorCode(error))];
        });
    };
    __block int port = (int)_number, cause = 0;
    __block DNSServiceErrorType error = kDNSServiceErr_NoError;
    DNSServiceFlags flags = self.peerFlags | (options & NSNetServiceNoAutoRename ? kDNSServiceFlagsNoAutoRename : 0);
    dispatch_sync(ServiceQueue(), ^{
        if (options & NSNetServiceListenForConnections) {
            port = [request listenOn:port accepted:^(int connection) {
                CFNAcceptedConnection *accepted = [CFNAcceptedConnection new];
                accepted->handle = connection;
                tell(^(NSNetService *service) { [service accept:accepted]; });
            }];
            if (port == 0) { cause = errno; return; }
        }
        error = [request start:^(DNSServiceRef *reference, void *context) {
            return DNSServiceRegister(reference, flags, kDNSServiceInterfaceIndexAny, self->_serviceName.UTF8String, self->_serviceType.UTF8String, self->_serviceDomain.UTF8String, NULL,
                                      htons((uint16_t)port), (uint16_t)self->_text.length, self->_text.length ? self->_text.bytes : NULL, Registered, context);
        }];
        if (error != kDNSServiceErr_NoError) [request cancel];
    });
    if (cause || error != kDNSServiceErr_NoError) {
        [self failToPublish:cause ? Failure(cause, kCFStreamErrorDomainPOSIX) : ServiceFailure(CFNServiceErrorCode(error))];
        return;
    }
    _number = port;
    _request = request;
    _isPublishing = YES;
    if ([_receiver respondsToSelector:@selector(netServiceWillPublish:)]) [_receiver netServiceWillPublish:self];
}
- (void)publishedAs:(NSString *)name inDomain:(NSString *)domain {
    _serviceName = [name copy];
    _serviceDomain = [domain copy];
    if ([_receiver respondsToSelector:@selector(netServiceDidPublish:)]) [_receiver netServiceDidPublish:self];
}
- (void)endRequestWithFailure:(NSDictionary *)failure {
    BOOL wasPublishing = _isPublishing;
    [self endRequest];
    if (wasPublishing) [self failToPublish:failure]; else [self failToResolve:failure];
}
- (void)accept:(CFNAcceptedConnection *)connection {
    if (![_receiver respondsToSelector:@selector(netService:didAcceptConnectionWithInputStream:outputStream:)]) return;
    CFReadStreamRef input = NULL;
    CFWriteStreamRef output = NULL;
    CFStreamCreatePairWithSocket(NULL, connection->handle, &input, &output);
    if (!input || !output) {
        if (input) CFRelease(input);
        if (output) CFRelease(output);
        return;
    }
    connection->handle = -1;
    CFReadStreamSetProperty(input, kCFStreamPropertyShouldCloseNativeSocket, kCFBooleanTrue);
    CFWriteStreamSetProperty(output, kCFStreamPropertyShouldCloseNativeSocket, kCFBooleanTrue);
    [_receiver netService:self didAcceptConnectionWithInputStream:CFBridgingRelease(input) outputStream:CFBridgingRelease(output)];
}

// MARK: Resolving

- (void)resolve { [self resolveWithTimeout:5]; }
- (void)resolveWithTimeout:(NSTimeInterval)timeout {
    if (_request) { [self failToResolve:ServiceFailure(NSNetServicesActivityInProgress)]; return; }
    [_mailbox scheduleIfNeeded];
    CFNServiceRequest *request = [CFNServiceRequest new];
    CFNServiceTeller tell = Teller(self, _mailbox, request);
    DNSServiceErrorType error = [NSNetService resolve:_serviceName type:_serviceType domain:_serviceDomain flags:self.peerFlags request:request answer:^(DNSServiceErrorType error, NSString *host, NSInteger port, NSData *text, NSArray<NSData *> *addresses) {
        tell(^(NSNetService *service) {
            if (error == kDNSServiceErr_NoError) [service resolvedTo:host port:port text:text addresses:addresses];
            else [service endRequestWithFailure:ServiceFailure(CFNServiceErrorCode(error))];
        });
    }];
    if (error != kDNSServiceErr_NoError) { [self failToResolve:ServiceFailure(CFNServiceErrorCode(error))]; return; }
    _request = request;
    if ([_receiver respondsToSelector:@selector(netServiceWillResolve:)]) [_receiver netServiceWillResolve:self];
    if (timeout > 0) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(timeout * NSEC_PER_SEC)), ServiceQueue(), ^{ tell(^(NSNetService *service) { [service endResolving]; }); });
}
/// Asks for the host of a service, and then for the host's addresses. The answers come on ServiceQueue().
+ (DNSServiceErrorType)resolve:(NSString *)name type:(NSString *)type domain:(NSString *)domain flags:(DNSServiceFlags)flags request:(CFNServiceRequest *)request
                        answer:(void (^)(DNSServiceErrorType error, NSString *host, NSInteger port, NSData *text, NSArray<NSData *> *addresses))answer {
    __unsafe_unretained CFNServiceRequest *asked = request;
    request->resolved = ^(DNSServiceErrorType error, NSString *host, NSInteger port, NSData *text, uint32_t interface) {
        if (error != kDNSServiceErr_NoError) { answer(error, nil, 0, nil, nil); return; }
        // The service is on each interface; the first one's host counts.
        if (asked->host && ![asked->host isEqual:host]) return;
        asked->host = host;
        asked->port = port;
        asked->text = text;
        [asked start:^(DNSServiceRef *reference, void *context) { return DNSServiceGetAddrInfo(reference, 0, interface, 0, host.UTF8String, Addressed, context); }];
    };
    request->addressed = ^(BOOL isAdded, NSData *address, BOOL hasMore) {
        NSData *whole = address ? AddressWithPort(address, asked->port) : nil;
        if (whole && !isAdded) [asked->addresses removeObject:whole];
        if (whole && isAdded && ![asked->addresses containsObject:whole]) { [asked->addresses addObject:whole]; asked->wasTold = NO; }
        if (hasMore || asked->wasTold || asked->addresses.count == 0) return;
        asked->wasTold = YES;
        answer(kDNSServiceErr_NoError, asked->host, asked->port, asked->text, [asked->addresses copy]);
    };
    __block DNSServiceErrorType error;
    dispatch_sync(ServiceQueue(), ^{
        error = [request start:^(DNSServiceRef *reference, void *context) {
            return DNSServiceResolve(reference, flags, kDNSServiceInterfaceIndexAny, name.UTF8String, type.UTF8String, domain.UTF8String, Resolved, context);
        }];
        if (error != kDNSServiceErr_NoError) [request cancel];
    });
    return error;
}
- (void)resolvedTo:(NSString *)host port:(NSInteger)port text:(NSData *)text addresses:(NSArray<NSData *> *)addresses {
    _host = [host copy];
    _number = port;
    _text = text;
    _places = addresses;
    if ([_receiver respondsToSelector:@selector(netServiceDidResolveAddress:)]) [_receiver netServiceDidResolveAddress:self];
}
/// The time is over: that is a failure only if nothing was found.
- (void)endResolving {
    __block BOOL wasFound;
    CFNServiceRequest *request = _request;
    dispatch_sync(ServiceQueue(), ^{ wasFound = request->wasTold || request->addresses.count; });
    if (wasFound) [self stop]; else [self endRequestWithFailure:ServiceFailure(NSNetServicesTimeoutError)];
}

/// Streams to the service, which is looked up first if its host isn't known.
- (BOOL)getInputStream:(NSInputStream *__strong *)inputStream outputStream:(NSOutputStream *__strong *)outputStream {
    NSInputStream *input;
    NSOutputStream *output;
    if (_host) {
        CFReadStreamRef reader = NULL;
        CFWriteStreamRef writer = NULL;
        CFStreamCreatePairWithSocketToHost(NULL, (__bridge CFStringRef)_host, (UInt32)_number, inputStream ? &reader : NULL, outputStream ? &writer : NULL);
        input = CFBridgingRelease(reader);
        output = CFBridgingRelease(writer);
    } else {
        NSString *name = _serviceName, *type = _serviceType, *domain = _serviceDomain;
        DNSServiceFlags flags = self.peerFlags;
        CFNMakeLateStreams(&input, &output, ^(void (^found)(NSString *, NSInteger)) {
            CFNServiceRequest *request = [CFNServiceRequest new];
            __block BOOL isDone = NO;
            // The block keeps the request until it is done, on ServiceQueue().
            void (^finish)(NSString *, NSInteger) = ^(NSString *host, NSInteger port) {
                if (isDone) return;
                isDone = YES;
                dispatch_async(ServiceQueue(), ^{ [request cancel]; });
                found(host, port);
            };
            DNSServiceErrorType error = [NSNetService resolve:name type:type domain:domain flags:flags request:request answer:^(DNSServiceErrorType error, NSString *host, NSInteger port, NSData *text, NSArray<NSData *> *addresses) {
                finish(error == kDNSServiceErr_NoError ? host : nil, port);
            }];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, error != kDNSServiceErr_NoError ? 0 : 30 * (int64_t)NSEC_PER_SEC), ServiceQueue(), ^{ finish(nil, 0); });
        });
    }
    if (inputStream) *inputStream = input;
    if (outputStream) *outputStream = output;
    return YES;
}

// MARK: TXT records

+ (NSDictionary<NSString *, NSData *> *)dictionaryFromTXTRecordData:(NSData *)data {
    if (!data) [NSException raise:NSInvalidArgumentException format:@"%s: there is no data", __func__];
    return CFNServiceEntries(data);
}
+ (NSData *)dataFromTXTRecordDictionary:(NSDictionary<NSString *, NSData *> *)dictionary {
    if (!dictionary) [NSException raise:NSInvalidArgumentException format:@"%s: there is no dictionary", __func__];
    return CFNServiceText(dictionary);
}
- (NSData *)TXTRecordData { return _text; }
- (BOOL)setTXTRecordData:(NSData *)data {
    if (data.length > UINT16_MAX) return NO;
    NSData *text = data ? [data copy] : [NSData data];
    CFNServiceRequest *request = _isPublishing ? _request : nil;
    __block DNSServiceErrorType error = kDNSServiceErr_NoError;
    if (request) dispatch_sync(ServiceQueue(), ^{ error = [request updateText:text]; });
    if (error != kDNSServiceErr_NoError) return NO;
    _text = text;
    return YES;
}

- (void)startMonitoring {
    if (_monitor) return;
    char name[kDNSServiceMaxDomainName];
    if (DNSServiceConstructFullName(name, _serviceName.UTF8String, _serviceType.UTF8String, _serviceDomain.length ? _serviceDomain.UTF8String : "local.") != 0) return;
    [_mailbox scheduleIfNeeded];
    CFNServiceRequest *request = [CFNServiceRequest new];
    CFNServiceTeller tell = Teller(self, _mailbox, request);
    request->texted = ^(NSData *text) { tell(^(NSNetService *service) { [service changedText:text]; }); };
    const char *whole = name;
    __block DNSServiceErrorType error;
    dispatch_sync(ServiceQueue(), ^{
        error = [request start:^(DNSServiceRef *reference, void *context) {
            return DNSServiceQueryRecord(reference, kDNSServiceFlagsLongLivedQuery, kDNSServiceInterfaceIndexAny, whole, kDNSServiceType_TXT, kDNSServiceClass_IN, Texted, context);
        }];
    });
    if (error == kDNSServiceErr_NoError) _monitor = request;
}
- (void)changedText:(NSData *)text {
    _text = text;
    if ([_receiver respondsToSelector:@selector(netService:didUpdateTXTRecordData:)]) [_receiver netService:self didUpdateTXTRecordData:text];
}
- (void)stopMonitoring {
    CFNServiceRequest *monitor = _monitor;
    _monitor = nil;
    if (monitor) dispatch_sync(ServiceQueue(), ^{ [monitor cancel]; });
}
@end

// MARK: - Browsers

@implementation NSNetServiceBrowser {
    __unsafe_unretained id<NSNetServiceBrowserDelegate> _receiver;
    BOOL _hasPeers;
    CFNMailbox *_mailbox;
    CFNServiceRequest *_request;
}
- (instancetype)init {
    if ((self = [super init])) _mailbox = [CFNMailbox new];
    return self;
}
- (void)dealloc {
    [self endRequest];
    [_mailbox close];
}
- (id<NSNetServiceBrowserDelegate>)delegate { return _receiver; }
- (void)setDelegate:(id<NSNetServiceBrowserDelegate>)delegate { _receiver = delegate; }
- (BOOL)includesPeerToPeer { return _hasPeers; }
- (void)setIncludesPeerToPeer:(BOOL)value { _hasPeers = value; }
- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox addTo:loop mode:mode]; }
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode { [_mailbox removeFrom:loop mode:mode]; }

- (void)searchForBrowsableDomains { [self searchForDomains:kDNSServiceFlagsBrowseDomains]; }
- (void)searchForRegistrationDomains { [self searchForDomains:kDNSServiceFlagsRegistrationDomains]; }
- (void)searchForDomains:(DNSServiceFlags)flags {
    [self search:^(DNSServiceRef *reference, void *context) { return DNSServiceEnumerateDomains(reference, flags, kDNSServiceInterfaceIndexAny, Enumerated, context); }];
}
- (void)searchForServicesOfType:(NSString *)type inDomain:(NSString *)domain {
    DNSServiceFlags flags = _hasPeers ? kDNSServiceFlagsIncludeAWDL : 0;
    [self search:^(DNSServiceRef *reference, void *context) { return DNSServiceBrowse(reference, flags, kDNSServiceInterfaceIndexAny, type.UTF8String, domain.UTF8String, Browsed, context); }];
}

- (void)search:(DNSServiceErrorType (^)(DNSServiceRef *reference, void *context))ask {
    if (_request) { [self fail:NSNetServicesActivityInProgress]; return; }
    [_mailbox scheduleIfNeeded];
    CFNServiceRequest *request = [CFNServiceRequest new];
    CFNMailbox *mailbox = _mailbox;
    __weak NSNetServiceBrowser *weakSelf = self;
    __weak CFNServiceRequest *weakRequest = request;
    void (^tell)(void (^)(NSNetServiceBrowser *)) = ^(void (^block)(NSNetServiceBrowser *)) {
        [mailbox post:^{
            NSNetServiceBrowser *browser = weakSelf;
            CFNServiceRequest *request = weakRequest;
            if (browser && request && browser->_request == request) block(browser);
        }];
    };
    id tally = CFNTallyMake();
    request->found = ^(DNSServiceErrorType error, BOOL isAdded, BOOL hasMore, uint32_t interface, NSArray<NSString *> *item) {
        if (error != kDNSServiceErr_NoError) {
            tell(^(NSNetServiceBrowser *browser) {
                [browser endRequest];
                [browser fail:CFNServiceErrorCode(error)];
            });
            return;
        }
        for (NSArray *change in CFNTallyNote(tally, item, isAdded, interface, hasMore))
            tell(^(NSNetServiceBrowser *browser) { [browser tellOf:change[0] isFound:[change[1] boolValue] hasMore:[change[2] boolValue]]; });
    };
    __block DNSServiceErrorType error;
    dispatch_sync(ServiceQueue(), ^{ error = [request start:ask]; });
    if (error != kDNSServiceErr_NoError) { [self fail:CFNServiceErrorCode(error)]; return; }
    _request = request;
    if ([_receiver respondsToSelector:@selector(netServiceBrowserWillSearch:)]) [_receiver netServiceBrowserWillSearch:self];
}
- (void)tellOf:(NSArray<NSString *> *)item isFound:(BOOL)isFound hasMore:(BOOL)hasMore {
    if (((NSString *)item[1]).length == 0) {
        if (isFound) { if ([_receiver respondsToSelector:@selector(netServiceBrowser:didFindDomain:moreComing:)]) [_receiver netServiceBrowser:self didFindDomain:item[2] moreComing:hasMore]; }
        else if ([_receiver respondsToSelector:@selector(netServiceBrowser:didRemoveDomain:moreComing:)]) [_receiver netServiceBrowser:self didRemoveDomain:item[2] moreComing:hasMore];
        return;
    }
    NSNetService *service = [[NSNetService alloc] initWithDomain:item[2] type:item[1] name:item[0]];
    if (isFound) { if ([_receiver respondsToSelector:@selector(netServiceBrowser:didFindService:moreComing:)]) [_receiver netServiceBrowser:self didFindService:service moreComing:hasMore]; }
    else if ([_receiver respondsToSelector:@selector(netServiceBrowser:didRemoveService:moreComing:)]) [_receiver netServiceBrowser:self didRemoveService:service moreComing:hasMore];
}
- (void)fail:(NSInteger)code {
    if ([_receiver respondsToSelector:@selector(netServiceBrowser:didNotSearch:)]) [_receiver netServiceBrowser:self didNotSearch:ServiceFailure(code)];
}
- (void)endRequest {
    CFNServiceRequest *request = _request;
    _request = nil;
    if (request) dispatch_sync(ServiceQueue(), ^{ [request cancel]; });
}
- (void)stop {
    if (!_request) return;
    [self endRequest];
    // The delegate hears of it later, unlike a service's.
    __weak NSNetServiceBrowser *weakSelf = self;
    [_mailbox post:^{
        NSNetServiceBrowser *browser = weakSelf;
        if (browser && [browser->_receiver respondsToSelector:@selector(netServiceBrowserDidStopSearch:)]) [browser->_receiver netServiceBrowserDidStopSearch:browser];
    }];
}
@end
