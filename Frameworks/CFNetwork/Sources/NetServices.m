#import "Bonjour.h"

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

TYPE_FUNCTION(CFNetServiceGetTypeID, "CFNetService")
TYPE_FUNCTION(CFNetServiceBrowserGetTypeID, "CFNetServiceBrowser")
TYPE_FUNCTION(CFNetServiceMonitorGetTypeID, "CFNetServiceMonitor")

static CFStreamError Failure(NSInteger code) { return (CFStreamError){kCFStreamErrorDomainNetServices, (SInt32)code}; }
static Boolean Refuse(CFStreamError *error, NSInteger code) {
    if (error) *error = Failure(code);
    return false;
}
/// Asks the daemon on its queue. A request that failed is over.
static DNSServiceErrorType Ask(CFNServiceRequest *request, DNSServiceErrorType (^ask)(void)) {
    __block DNSServiceErrorType error;
    dispatch_sync(CFNServiceQueue(), ^{
        error = ask();
        if (error != kDNSServiceErr_NoError) [request cancel];
    });
    return error;
}
/// The last reference to a service may go away on the daemon's queue itself.
static void Cancel(CFNServiceRequest *request) {
    if (!request) return;
    if (dispatch_get_specific(CFNServiceQueue)) [request cancel]; else dispatch_sync(CFNServiceQueue(), ^{ [request cancel]; });
}

// MARK: - Services

/// What a CFNetServiceRef is. Its state is guarded by the object itself.
HIDDEN @interface CFNService : NSObject
@end
typedef NS_ENUM(NSInteger, CFNServiceWork) { CFNServiceIdle, CFNServiceRegistering, CFNServiceResolving };

@implementation CFNService {
@public
    NSString *_name, *_type, *_domain, *_host;
    NSInteger _port;
    NSData *_text;
    NSArray<NSData *> *_addresses;
    CFNetServiceClientCallBack _callback;
    CFNClient *_client;
    CFNMailbox *_mailbox;
    CFNServiceRequest *_request;
    CFNServiceWork _work;
    /// What a call without a client waits for: how the work ended.
    void (^_waiter)(CFStreamError error);
}
- (instancetype)initWithDomain:(NSString *)domain type:(NSString *)type name:(NSString *)name port:(NSInteger)port {
    if ((self = [super init])) {
        _domain = [domain copy];
        _type = [type copy];
        _name = [name copy];
        _port = port;
        _mailbox = [CFNMailbox new];
    }
    return self;
}
- (void)dealloc {
    Cancel(_request);
    [_mailbox close];
}
- (CFTypeID)_cfTypeID { return CFNetServiceGetTypeID(); }
- (BOOL)isEqual:(CFNService *)other { return other == self || ([other isKindOfClass:CFNService.class] && [_name isEqual:other->_name] && [_type isEqual:other->_type] && [_domain isEqual:other->_domain]); }
- (NSUInteger)hash { return _name.hash ^ _type.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"<CFNetService %p>{domain=%@, type=%@, name=%@, port=%ld, host=%@}", self, _domain, _type, _name, (long)_port, _host]; }

/// Runs a block when the request answers: in the run loops of a service with a client, or at once for a call that waits.
- (void)answer:(CFNServiceRequest *)request with:(CFStreamError)error change:(void (^)(CFNService *service))change {
    void (^waiter)(CFStreamError);
    @synchronized (self) {
        if (_request != request) return;
        waiter = _waiter;
        if (waiter && error.error == 0) change(self);
    }
    if (waiter) { waiter(error); return; }
    __weak CFNService *weakSelf = self;
    [_mailbox post:^{
        CFNService *self = weakSelf;
        if (!self) return;
        @synchronized (self) {
            if (self->_request != request) return;
            if (error.error == 0) change(self);
        }
        [self tell:error];
    }];
}
- (void)tell:(CFStreamError)error {
    CFNetServiceClientCallBack callback;
    CFNClient *client;
    @synchronized (self) { callback = _callback; client = _client; }
    if (callback) callback((__bridge CFNetServiceRef)self, &error, client.info);
}
/// Ends what goes on, and says why.
- (void)end:(CFNServiceRequest *)request code:(NSInteger)code {
    void (^waiter)(CFStreamError);
    @synchronized (self) {
        if (!_request || (request && _request != request)) return;
        request = _request;
        waiter = _waiter;
        _request = nil;
        _waiter = nil;
        _work = CFNServiceIdle;
    }
    Cancel(request);
    if (waiter) { waiter(Failure(code)); return; }
    __weak CFNService *weakSelf = self;
    [_mailbox post:^{ [weakSelf tell:Failure(code)]; }];
}

/// Begins some work, and without a client waits for its end. That is a cancellation from another thread, a failure or, when a service is
/// resolved, its address.
- (Boolean)begin:(CFNServiceWork)work timeout:(CFTimeInterval)timeout error:(CFStreamError *)error ask:(DNSServiceErrorType (^)(CFNServiceRequest *request))ask {
    CFNServiceRequest *request = [CFNServiceRequest new], *former;
    dispatch_semaphore_t ended = dispatch_semaphore_create(0);
    __block CFStreamError result = {0, 0};
    BOOL waits;
    @synchronized (self) {
        // Only a registration can be repeated.
        if (_work != CFNServiceIdle && !(_work == CFNServiceRegistering && work == CFNServiceRegistering)) return Refuse(error, kCFNetServicesErrorInProgress);
        former = _request;
        waits = !_callback;
        _request = request;
        _work = work;
        _waiter = waits ? ^(CFStreamError failure) {
            if (failure.error == 0 && work == CFNServiceRegistering) return;
            result = failure;
            dispatch_semaphore_signal(ended);
        } : nil;
    }
    Cancel(former);
    DNSServiceErrorType failure = ask(request);
    if (failure != kDNSServiceErr_NoError) {
        @synchronized (self) { if (_request == request) { _request = nil; _waiter = nil; _work = CFNServiceIdle; } }
        return Refuse(error, CFNServiceErrorCode(failure));
    }
    __weak CFNService *weakSelf = self;
    if (timeout > 0) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(timeout * NSEC_PER_SEC)), dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ [weakSelf end:request code:kCFNetServicesErrorTimeout]; });
    if (!waits) return true;
    dispatch_semaphore_wait(ended, DISPATCH_TIME_FOREVER);
    @synchronized (self) { if (_request == request) { _request = nil; _waiter = nil; _work = CFNServiceIdle; } }
    Cancel(request);
    if (result.error && error) *error = result;
    return result.error == 0;
}

- (Boolean)registerWithOptions:(CFOptionFlags)options error:(CFStreamError *)error {
    if (_port < 0) return Refuse(error, kCFNetServicesErrorBadArgument);
    return [self begin:CFNServiceRegistering timeout:0 error:error ask:^(CFNServiceRequest *request) {
        __weak CFNService *weakSelf = self;
        __unsafe_unretained CFNServiceRequest *asked = request;
        request->registered = ^(DNSServiceErrorType failure, NSString *name, NSString *domain) {
            [weakSelf answer:asked with:failure == kDNSServiceErr_NoError ? (CFStreamError){0, 0} : Failure(CFNServiceErrorCode(failure)) change:^(CFNService *service) {
                service->_name = [name copy];
                service->_domain = [domain copy];
            }];
        };
        return Ask(request, ^{ return [request registerName:self->_name type:self->_type domain:self->_domain port:self->_port text:self->_text flags:options & kCFNetServiceFlagNoAutoRename ? kDNSServiceFlagsNoAutoRename : 0]; });
    }];
}
- (Boolean)resolveWithTimeout:(CFTimeInterval)timeout error:(CFStreamError *)error {
    return [self begin:CFNServiceResolving timeout:timeout error:error ask:^(CFNServiceRequest *request) {
        @synchronized (self) {
            self->_host = nil;
            self->_port = -1;
            self->_text = nil;
            self->_addresses = nil;
        }
        __weak CFNService *weakSelf = self;
        __unsafe_unretained CFNServiceRequest *asked = request;
        return [NSNetService resolve:self->_name type:self->_type domain:self->_domain flags:0 request:request answer:^(DNSServiceErrorType failure, NSString *host, NSInteger port, NSData *text, NSArray<NSData *> *addresses) {
            [weakSelf answer:asked with:failure == kDNSServiceErr_NoError ? (CFStreamError){0, 0} : Failure(CFNServiceErrorCode(failure)) change:^(CFNService *service) {
                service->_host = [host copy];
                service->_port = port;
                service->_text = text;
                service->_addresses = addresses;
            }];
        }];
    }];
}
- (Boolean)changeText:(NSData *)text {
    if (text.length > UINT16_MAX) return false;
    CFNServiceRequest *request;
    @synchronized (self) { request = _work == CFNServiceRegistering ? _request : nil; }
    __block DNSServiceErrorType error = kDNSServiceErr_NoError;
    if (request) dispatch_sync(CFNServiceQueue(), ^{ error = [request updateText:text]; });
    if (error != kDNSServiceErr_NoError) return false;
    @synchronized (self) { _text = [text copy]; }
    return true;
}
@end

static CFNService *Service(CFNetServiceRef service) { return (__bridge CFNService *)service; }

CFNetServiceRef CFNetServiceCreate(CFAllocatorRef allocator, CFStringRef domain, CFStringRef type, CFStringRef name, SInt32 port) {
    return (__bridge_retained CFNetServiceRef)[[CFNService alloc] initWithDomain:(__bridge NSString *)domain type:(__bridge NSString *)type name:(__bridge NSString *)name port:port];
}
CFNetServiceRef CFNetServiceCreateCopy(CFAllocatorRef allocator, CFNetServiceRef original) {
    CFNService *service = Service(original), *copy;
    @synchronized (service) {
        copy = [[CFNService alloc] initWithDomain:service->_domain type:service->_type name:service->_name port:service->_port];
        copy->_host = service->_host;
        copy->_text = service->_text;
        copy->_addresses = service->_addresses;
    }
    return (__bridge_retained CFNetServiceRef)copy;
}
CFStringRef CFNetServiceGetDomain(CFNetServiceRef service) { return (__bridge CFStringRef)Service(service)->_domain; }
CFStringRef CFNetServiceGetType(CFNetServiceRef service) { return (__bridge CFStringRef)Service(service)->_type; }
CFStringRef CFNetServiceGetName(CFNetServiceRef service) { return (__bridge CFStringRef)Service(service)->_name; }
CFStringRef CFNetServiceGetTargetHost(CFNetServiceRef service) { return (__bridge CFStringRef)Service(service)->_host; }
SInt32 CFNetServiceGetPortNumber(CFNetServiceRef service) { return (SInt32)Service(service)->_port; }
CFArrayRef CFNetServiceGetAddressing(CFNetServiceRef service) { return (__bridge CFArrayRef)Service(service)->_addresses; }
CFDataRef CFNetServiceGetTXTData(CFNetServiceRef service) { return (__bridge CFDataRef)Service(service)->_text; }
Boolean CFNetServiceSetTXTData(CFNetServiceRef service, CFDataRef text) { return [Service(service) changeText:(__bridge NSData *)text]; }
CFDictionaryRef CFNetServiceCreateDictionaryWithTXTData(CFAllocatorRef allocator, CFDataRef text) { return (__bridge_retained CFDictionaryRef)CFNServiceEntries((__bridge NSData *)text); }
CFDataRef CFNetServiceCreateTXTDataWithDictionary(CFAllocatorRef allocator, CFDictionaryRef entries) { return (__bridge_retained CFDataRef)CFNServiceText((__bridge NSDictionary *)entries); }

Boolean CFNetServiceRegisterWithOptions(CFNetServiceRef service, CFOptionFlags options, CFStreamError *error) { return [Service(service) registerWithOptions:options error:error]; }
Boolean CFNetServiceResolveWithTimeout(CFNetServiceRef service, CFTimeInterval timeout, CFStreamError *error) { return [Service(service) resolveWithTimeout:timeout error:error]; }
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
Boolean CFNetServiceRegister(CFNetServiceRef service, CFStreamError *error) { return CFNetServiceRegisterWithOptions(service, 0, error); }
Boolean CFNetServiceResolve(CFNetServiceRef service, CFStreamError *error) { return CFNetServiceResolveWithTimeout(service, 0, error); }
#endif
void CFNetServiceCancel(CFNetServiceRef service) { [Service(service) end:nil code:kCFNetServicesErrorCancel]; }
Boolean CFNetServiceSetClient(CFNetServiceRef service, CFNetServiceClientCallBack callback, CFNetServiceClientContext *context) {
    CFNService *object = Service(service);
    CFNClient *client = callback ? [[CFNClient alloc] initWithContext:context] : nil;
    @synchronized (object) { object->_callback = callback; object->_client = client; }
    return true;
}
void CFNetServiceScheduleWithRunLoop(CFNetServiceRef service, CFRunLoopRef loop, CFStringRef mode) { [Service(service)->_mailbox addTo:loop mode:mode]; }
void CFNetServiceUnscheduleFromRunLoop(CFNetServiceRef service, CFRunLoopRef loop, CFStringRef mode) { [Service(service)->_mailbox removeFrom:loop mode:mode]; }

void CFStreamCreatePairWithSocketToNetService(CFAllocatorRef allocator, CFNetServiceRef service, CFReadStreamRef *input, CFWriteStreamRef *output) {
    CFNService *object = Service(service);
    if (object->_host) { CFStreamCreatePairWithSocketToHost(allocator, (__bridge CFStringRef)object->_host, (UInt32)object->_port, input, output); return; }
    NSInputStream *reader;
    NSOutputStream *writer;
    [[[NSNetService alloc] initWithDomain:object->_domain type:object->_type name:object->_name] getInputStream:input ? &reader : NULL outputStream:output ? &writer : NULL];
    if (input) *input = (__bridge_retained CFReadStreamRef)reader;
    if (output) *output = (__bridge_retained CFWriteStreamRef)writer;
}

// MARK: - Browsers and monitors

/// A search or a watch: one request at a time, whose answers go to the run loops.
HIDDEN @interface CFNWatcher : NSObject
@end
@implementation CFNWatcher {
@public
    CFNClient *_client;
    CFNMailbox *_mailbox;
    CFNServiceRequest *_request;
    BOOL _isInvalid;
}
- (instancetype)initWithContext:(CFNetServiceClientContext *)context {
    if ((self = [super init])) {
        _client = [[CFNClient alloc] initWithContext:context];
        _mailbox = [CFNMailbox new];
    }
    return self;
}
- (void)dealloc {
    Cancel(_request);
    [_mailbox close];
}
/// Nil if it is busy or can't be used any more.
- (CFNServiceRequest *)takeRequest:(CFStreamError *)error {
    @synchronized (self) {
        if (_isInvalid || _request) { Refuse(error, _isInvalid ? kCFNetServicesErrorInvalid : kCFNetServicesErrorInProgress); return nil; }
        return _request = [CFNServiceRequest new];
    }
}
- (Boolean)start:(CFNServiceRequest *)request error:(CFStreamError *)error ask:(DNSServiceErrorType (^)(void))ask {
    DNSServiceErrorType failure = Ask(request, ask);
    if (failure == kDNSServiceErr_NoError) return true;
    @synchronized (self) { if (_request == request) _request = nil; }
    return Refuse(error, CFNServiceErrorCode(failure));
}
/// Runs a block in the run loops, if the request goes on by then.
- (void)post:(CFNServiceRequest *)request block:(void (^)(CFNWatcher *watcher))block {
    __weak CFNWatcher *weakSelf = self;
    [_mailbox post:^{
        CFNWatcher *self = weakSelf;
        if (!self) return;
        @synchronized (self) { if (self->_request != request) return; }
        block(self);
    }];
}
/// Whether there was something to stop.
- (BOOL)stop {
    CFNServiceRequest *request;
    @synchronized (self) { request = _request; _request = nil; }
    Cancel(request);
    return request != nil;
}
- (void)invalidate {
    @synchronized (self) { _isInvalid = YES; }
    [self stop];
    [_mailbox close];
}
@end

HIDDEN @interface CFNServiceBrowser : CFNWatcher
@end
@implementation CFNServiceBrowser {
@public
    CFNetServiceBrowserClientCallBack _callback;
}
- (CFTypeID)_cfTypeID { return CFNetServiceBrowserGetTypeID(); }
- (void)tell:(CFOptionFlags)flags of:(id)found error:(CFStreamError)error { _callback((__bridge CFNetServiceBrowserRef)self, flags, (__bridge CFTypeRef)found, &error, _client.info); }
- (Boolean)search:(CFStreamError *)error ask:(DNSServiceErrorType (^)(CFNServiceRequest *request))ask {
    CFNServiceRequest *request = [self takeRequest:error];
    if (!request) return false;
    __weak CFNServiceBrowser *weakSelf = self;
    __unsafe_unretained CFNServiceRequest *asked = request;
    id tally = CFNTallyMake();
    request->found = ^(DNSServiceErrorType failure, BOOL isAdded, BOOL hasMore, uint32_t interface, NSArray<NSString *> *item) {
        CFNServiceBrowser *self = weakSelf;
        if (failure != kDNSServiceErr_NoError) {
            [self post:asked block:^(CFNWatcher *watcher) {
                [watcher stop];
                [(CFNServiceBrowser *)watcher tell:0 of:nil error:Failure(CFNServiceErrorCode(failure))];
            }];
            return;
        }
        for (NSArray *change in CFNTallyNote(tally, item, isAdded, interface, hasMore)) {
            NSArray<NSString *> *parts = change[0];
            BOOL isDomain = parts[1].length == 0;
            id found = isDomain ? parts[2] : [[CFNService alloc] initWithDomain:parts[2] type:parts[1] name:parts[0] port:-1];
            CFOptionFlags flags = ([change[1] boolValue] ? 0 : kCFNetServiceFlagRemove) | ([change[2] boolValue] ? kCFNetServiceFlagMoreComing : 0) | (isDomain ? kCFNetServiceFlagIsDomain : 0)
                | (isDomain && [parts[2] isEqual:asked->defaultDomain] ? kCFNetServiceFlagIsDefault : 0);
            [self post:asked block:^(CFNWatcher *watcher) { [(CFNServiceBrowser *)watcher tell:flags of:found error:(CFStreamError){0, 0}]; }];
        }
    };
    return [self start:request error:error ask:^{ return ask(request); }];
}
@end

static CFNServiceBrowser *Browser(CFNetServiceBrowserRef browser) { return (__bridge CFNServiceBrowser *)browser; }

CFNetServiceBrowserRef CFNetServiceBrowserCreate(CFAllocatorRef allocator, CFNetServiceBrowserClientCallBack callback, CFNetServiceClientContext *context) {
    CFNServiceBrowser *browser = [[CFNServiceBrowser alloc] initWithContext:context];
    browser->_callback = callback;
    return (__bridge_retained CFNetServiceBrowserRef)browser;
}
void CFNetServiceBrowserInvalidate(CFNetServiceBrowserRef browser) { [Browser(browser) invalidate]; }
Boolean CFNetServiceBrowserSearchForDomains(CFNetServiceBrowserRef browser, Boolean forRegistration, CFStreamError *error) {
    return [Browser(browser) search:error ask:^(CFNServiceRequest *request) { return [request searchForDomains:forRegistration ? kDNSServiceFlagsRegistrationDomains : kDNSServiceFlagsBrowseDomains]; }];
}
Boolean CFNetServiceBrowserSearchForServices(CFNetServiceBrowserRef browser, CFStringRef domain, CFStringRef type, CFStreamError *error) {
    return [Browser(browser) search:error ask:^(CFNServiceRequest *request) { return [request searchForType:(__bridge NSString *)type domain:(__bridge NSString *)domain flags:0]; }];
}
/// QUIRK: the client hears of the end, with the error that is given here. Observed on macOS 27.0; TestNetServices pins it.
void CFNetServiceBrowserStopSearch(CFNetServiceBrowserRef browser, CFStreamError *error) {
    CFNServiceBrowser *object = Browser(browser);
    CFStreamError reason = error ? *error : (CFStreamError){0, 0};
    if (![object stop]) return;
    __weak CFNServiceBrowser *weakObject = object;
    [object->_mailbox post:^{ [weakObject tell:0 of:nil error:reason]; }];
}
void CFNetServiceBrowserScheduleWithRunLoop(CFNetServiceBrowserRef browser, CFRunLoopRef loop, CFStringRef mode) { [Browser(browser)->_mailbox addTo:loop mode:mode]; }
void CFNetServiceBrowserUnscheduleFromRunLoop(CFNetServiceBrowserRef browser, CFRunLoopRef loop, CFStringRef mode) { [Browser(browser)->_mailbox removeFrom:loop mode:mode]; }

HIDDEN @interface CFNServiceMonitor : CFNWatcher
@end
@implementation CFNServiceMonitor {
@public
    CFNService *_service;
    CFNetServiceMonitorClientCallBack _callback;
}
- (CFTypeID)_cfTypeID { return CFNetServiceMonitorGetTypeID(); }
- (void)tell:(CFNetServiceMonitorType)type data:(NSData *)data error:(CFStreamError)error {
    _callback((__bridge CFNetServiceMonitorRef)self, (__bridge CFNetServiceRef)_service, type, (__bridge CFDataRef)data, &error, _client.info);
}
@end

static CFNServiceMonitor *WatcherOf(CFNetServiceMonitorRef monitor) { return (__bridge CFNServiceMonitor *)monitor; }

CFNetServiceMonitorRef CFNetServiceMonitorCreate(CFAllocatorRef allocator, CFNetServiceRef service, CFNetServiceMonitorClientCallBack callback, CFNetServiceClientContext *context) {
    CFNServiceMonitor *monitor = [[CFNServiceMonitor alloc] initWithContext:context];
    monitor->_service = Service(service);
    monitor->_callback = callback;
    return (__bridge_retained CFNetServiceMonitorRef)monitor;
}
void CFNetServiceMonitorInvalidate(CFNetServiceMonitorRef monitor) { [WatcherOf(monitor) invalidate]; }
Boolean CFNetServiceMonitorStart(CFNetServiceMonitorRef monitor, CFNetServiceMonitorType type, CFStreamError *error) {
    CFNServiceMonitor *object = WatcherOf(monitor);
    if (type != kCFNetServiceMonitorTXT) return Refuse(error, kCFNetServicesErrorBadArgument);
    CFNServiceRequest *request = [object takeRequest:error];
    if (!request) return false;
    __weak CFNServiceMonitor *weakObject = object;
    __unsafe_unretained CFNServiceRequest *asked = request;
    request->texted = ^(NSData *text) {
        [weakObject post:asked block:^(CFNWatcher *watcher) { [(CFNServiceMonitor *)watcher tell:kCFNetServiceMonitorTXT data:text error:(CFStreamError){0, 0}]; }];
    };
    CFNService *service = object->_service;
    return [object start:request error:error ask:^{ return [request watchTextOf:service->_name type:service->_type domain:service->_domain]; }];
}
/// As with a browser, the client hears of the end.
void CFNetServiceMonitorStop(CFNetServiceMonitorRef monitor, CFStreamError *error) {
    CFNServiceMonitor *object = WatcherOf(monitor);
    CFStreamError reason = error ? *error : (CFStreamError){0, 0};
    if (![object stop]) return;
    __weak CFNServiceMonitor *weakObject = object;
    [object->_mailbox post:^{ [weakObject tell:0 data:nil error:reason]; }];
}
void CFNetServiceMonitorScheduleWithRunLoop(CFNetServiceMonitorRef monitor, CFRunLoopRef loop, CFStringRef mode) { [WatcherOf(monitor)->_mailbox addTo:loop mode:mode]; }
void CFNetServiceMonitorUnscheduleFromRunLoop(CFNetServiceMonitorRef monitor, CFRunLoopRef loop, CFStringRef mode) { [WatcherOf(monitor)->_mailbox removeFrom:loop mode:mode]; }
