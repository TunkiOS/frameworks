#import "Objects.h"
#import <SystemConfiguration/SystemConfiguration.h>
#import <netdb.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

TYPE_FUNCTION(CFHostGetTypeID, "CFHost")

/// What a CFHostRef is. What it knows of the host is guarded by the object itself.
HIDDEN @interface CFNHost : NSObject <NSCopying>
@end
/// How many kinds of information there are.
enum { KindCount = 3 };

@implementation CFNHost {
@public
    /// What it was made with: one of the two.
    NSString *_name;
    NSData *_address;
    /// By CFHostInfoType: addresses, names, and the flags of the way to the host. NSNull stands for what was looked for and not found.
    id _known[KindCount];
    /// The lookups that go on. One that was cancelled or replaced isn't in here.
    id _lookups[KindCount];
    CFHostClientCallBack _callback;
    CFNClient *_client;
    CFNMailbox *_mailbox;
}
- (instancetype)initWithName:(NSString *)name address:(NSData *)address {
    if ((self = [super init])) {
        _name = [name copy];
        _address = [address copy];
        if (name) _known[kCFHostNames] = @[_name];
        if (address) _known[kCFHostAddresses] = @[_address];
        _mailbox = [CFNMailbox new];
    }
    return self;
}
- (void)dealloc { [_mailbox close]; }
- (CFTypeID)_cfTypeID { return CFHostGetTypeID(); }
- (id)copyWithZone:(NSZone *)zone {
    CFNHost *copy = [[CFNHost alloc] initWithName:_name address:_address];
    @synchronized (self) { for (int kind = 0; kind < KindCount; kind++) copy->_known[kind] = _known[kind]; }
    return copy;
}
- (NSString *)description { return [NSString stringWithFormat:@"<CFHost %p> {%@}", self, _name ?: _address]; }

- (id)known:(CFHostInfoType)kind wasLookedUp:(Boolean *)wasLookedUp {
    if (kind >= KindCount) return nil;
    @synchronized (self) {
        if (wasLookedUp) *wasLookedUp = _known[kind] != nil;
        return _known[kind] == NSNull.null ? nil : _known[kind];
    }
}

/// Finds something out, and waits for it. The result is nil if it can't be.
static id Find(CFHostInfoType kind, NSString *name, NSData *address, CFStreamError *error) {
    int code = 0;
    if (kind == kCFHostAddresses) {
        if (address) return @[address];
        struct addrinfo wanted = {.ai_socktype = SOCK_STREAM}, *found = NULL;
        NSMutableArray<NSData *> *addresses = [NSMutableArray array];
        code = getaddrinfo(name.UTF8String, NULL, &wanted, &found);
        for (struct addrinfo *item = code ? NULL : found; item; item = item->ai_next) [addresses addObject:[NSData dataWithBytes:item->ai_addr length:item->ai_addrlen]];
        if (code == 0) freeaddrinfo(found);
        if (addresses.count) return addresses;
    } else if (kind == kCFHostNames) {
        if (name) return @[name];
        char text[NI_MAXHOST];
        code = getnameinfo(address.bytes, (socklen_t)address.length, text, sizeof text, NULL, 0, NI_NAMEREQD);
        if (code == 0) return @[@(text) ?: @""];
    } else {
        SCNetworkReachabilityRef way = address ? SCNetworkReachabilityCreateWithAddress(NULL, address.bytes) : SCNetworkReachabilityCreateWithName(NULL, name.UTF8String);
        SCNetworkReachabilityFlags flags = 0;
        BOOL isKnown = way && SCNetworkReachabilityGetFlags(way, &flags);
        if (way) CFRelease(way);
        if (isKnown) return [NSData dataWithBytes:&flags length:sizeof flags];
        *error = (CFStreamError){kCFStreamErrorDomainSystemConfiguration, SCError()};
        return nil;
    }
    *error = (CFStreamError){kCFStreamErrorDomainNetDB, code ?: EAI_NONAME};
    return nil;
}

- (Boolean)start:(CFHostInfoType)kind error:(CFStreamError *)error {
    if (kind >= KindCount) {
        if (error) *error = (CFStreamError){kCFStreamErrorDomainPOSIX, EINVAL};
        return false;
    }
    id lookup = [NSObject new];
    BOOL waits;
    @synchronized (self) {
        waits = !_callback;
        // One that goes on is enough.
        if (!waits && _lookups[kind]) return true;
        if (!waits) { _lookups[kind] = lookup; _known[kind] = nil; }
    }
    if (waits) {
        CFStreamError failure = {0, 0};
        id found = Find(kind, _name, _address, &failure);
        @synchronized (self) { _known[kind] = found ?: NSNull.null; }
        if (!found && error) *error = failure;
        return found != nil;
    }
    NSString *name = _name;
    NSData *address = _address;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        CFStreamError failure = {0, 0};
        id found = Find(kind, name, address, &failure);
        // The program hears of it even if it let go of the host in the meantime.
        [self->_mailbox post:^{
            @synchronized (self) {
                if (self->_lookups[kind] != lookup) return;
                self->_lookups[kind] = nil;
                self->_known[kind] = found ?: NSNull.null;
            }
            [self tell:kind error:failure];
        }];
    });
    return true;
}
- (void)tell:(CFHostInfoType)kind error:(CFStreamError)error {
    CFHostClientCallBack callback;
    CFNClient *client;
    @synchronized (self) { callback = _callback; client = _client; }
    if (callback) callback((__bridge CFHostRef)self, kind, &error, client.info);
}
/// QUIRK: the client is told of the end, without an error. Observed on macOS 27.0; TestHostLookups pins it.
- (void)cancel:(CFHostInfoType)kind {
    if (kind >= KindCount) return;
    @synchronized (self) {
        if (!_lookups[kind]) return;
        _lookups[kind] = nil;
    }
    [_mailbox post:^{ [self tell:kind error:(CFStreamError){0, 0}]; }];
}
@end

static CFNHost *Host(CFHostRef host) { return (__bridge CFNHost *)host; }

CFHostRef CFHostCreateWithName(CFAllocatorRef allocator, CFStringRef name) { return (__bridge_retained CFHostRef)[[CFNHost alloc] initWithName:(__bridge NSString *)name address:nil]; }
CFHostRef CFHostCreateWithAddress(CFAllocatorRef allocator, CFDataRef address) { return (__bridge_retained CFHostRef)[[CFNHost alloc] initWithName:nil address:(__bridge NSData *)address]; }
CFHostRef CFHostCreateCopy(CFAllocatorRef allocator, CFHostRef host) { return (__bridge_retained CFHostRef)[Host(host) copy]; }
Boolean CFHostStartInfoResolution(CFHostRef host, CFHostInfoType kind, CFStreamError *error) { return [Host(host) start:kind error:error]; }
void CFHostCancelInfoResolution(CFHostRef host, CFHostInfoType kind) { [Host(host) cancel:kind]; }
// The host keeps what these give out until it is looked up again.
CFArrayRef CFHostGetAddressing(CFHostRef host, Boolean *wasLookedUp) { return (__bridge CFArrayRef)[Host(host) known:kCFHostAddresses wasLookedUp:wasLookedUp]; }
CFArrayRef CFHostGetNames(CFHostRef host, Boolean *wasLookedUp) { return (__bridge CFArrayRef)[Host(host) known:kCFHostNames wasLookedUp:wasLookedUp]; }
CFDataRef CFHostGetReachability(CFHostRef host, Boolean *wasLookedUp) { return (__bridge CFDataRef)[Host(host) known:kCFHostReachability wasLookedUp:wasLookedUp]; }
Boolean CFHostSetClient(CFHostRef host, CFHostClientCallBack callback, CFHostClientContext *context) {
    CFNHost *object = Host(host);
    CFNClient *client = callback ? [[CFNClient alloc] initWithContext:context] : nil;
    @synchronized (object) { object->_callback = callback; object->_client = client; }
    return true;
}
void CFHostScheduleWithRunLoop(CFHostRef host, CFRunLoopRef loop, CFStringRef mode) { [Host(host)->_mailbox addTo:loop mode:mode]; }
void CFHostUnscheduleFromRunLoop(CFHostRef host, CFRunLoopRef loop, CFStringRef mode) { [Host(host)->_mailbox removeFrom:loop mode:mode]; }

void CFStreamCreatePairWithSocketToCFHost(CFAllocatorRef allocator, CFHostRef host, SInt32 port, CFReadStreamRef *input, CFWriteStreamRef *output) {
    NSString *name = Host(host)->_name;
    NSData *address = Host(host)->_address;
    char text[NI_MAXHOST];
    if (!name && getnameinfo(address.bytes, (socklen_t)address.length, text, sizeof text, NULL, 0, NI_NUMERICHOST) == 0) name = @(text);
    CFStreamCreatePairWithSocketToHost(allocator, (__bridge CFStringRef)(name ?: @""), (UInt32)port, input, output);
}

// MARK: - Diagnostics

#if TARGET_OS_OSX || TARGET_OS_MACCATALYST || TARGET_OS_IOS
// QUIRK: the object is a dictionary. Observed with CFGetTypeID on macOS 27.0; TestDiagnostics pins it.
static CFNetDiagnosticRef Diagnostic(void) { return (__bridge_retained CFNetDiagnosticRef)[NSMutableDictionary dictionary]; }

CFNetDiagnosticRef CFNetDiagnosticCreateWithStreams(CFAllocatorRef allocator, CFReadStreamRef input, CFWriteStreamRef output) { return Diagnostic(); }
CFNetDiagnosticRef CFNetDiagnosticCreateWithURL(CFAllocatorRef allocator, CFURLRef url) {
    CFNetDiagnosticRef details = Diagnostic();
    ((__bridge NSMutableDictionary *)details)[@"URL"] = (__bridge NSURL *)url;
    return details;
}
void CFNetDiagnosticSetName(CFNetDiagnosticRef details, CFStringRef name) { ((__bridge NSMutableDictionary *)details)[@"Name"] = (__bridge NSString *)name; }

/// Whether there is a way to the Internet at all, without trying it.
CFNetDiagnosticStatus CFNetDiagnosticCopyNetworkStatusPassively(CFNetDiagnosticRef details, CFStringRef *description) {
    struct sockaddr_in any = {.sin_len = sizeof any, .sin_family = AF_INET};
    CFStreamError error;
    NSData *found = Find(kCFHostReachability, nil, [NSData dataWithBytes:&any length:sizeof any], &error);
    SCNetworkReachabilityFlags flags = 0;
    [found getBytes:&flags length:sizeof flags];
    BOOL isUp = flags & kSCNetworkReachabilityFlagsReachable && !(flags & kSCNetworkReachabilityFlagsConnectionRequired);
    if (description) *description = (__bridge_retained CFStringRef)(!found ? @"The state of the network is unknown." : isUp ? @"There is a connection to the network." : @"There is no connection to the network.");
    return !found ? kCFNetDiagnosticConnectionIndeterminate : isUp ? kCFNetDiagnosticConnectionUp : kCFNetDiagnosticConnectionDown;
}
/// There is no assistant to open.
CFNetDiagnosticStatus CFNetDiagnosticDiagnoseProblemInteractively(CFNetDiagnosticRef details) { return kCFNetDiagnosticErr; }
#endif
