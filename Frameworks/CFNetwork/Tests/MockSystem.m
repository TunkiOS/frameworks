// Takes the place of the Bonjour daemon's functions, of <dns_sd.h>, in the test program and all that it loads, so that a test neither
// needs a network nor tells it anything. Listeners stay on the loopback interface. It works for the system's CFNetwork too.
#import "MockSystem.h"
#import <arpa/inet.h>
#import <dns_sd.h>
#import <sys/socket.h>
#import <unistd.h>

NSMutableArray<NSString *> *MockLog;
NSMutableDictionary<NSString *, id> *MockAnswers;
__attribute__((constructor)) static void Start(void) {
    MockLog = [NSMutableArray array];
    MockAnswers = [NSMutableDictionary dictionary];
}

/// A request to the daemon, with the answers that wait. They are given on a queue, or when the program reads from the socket.
@interface MockRequest : NSObject {
@public
    int ends[2];
    NSMutableArray<dispatch_block_t> *answers;
    dispatch_queue_t queue;
    BOOL isOver;
    /// The connection that this request shares.
    MockRequest *parent;
}
@end
@implementation MockRequest
@end

static NSMutableSet<NSValue *> *requests;
static void Log(NSString *format, ...) {
    va_list arguments;
    va_start(arguments, format);
    NSString *line = [[NSString alloc] initWithFormat:format arguments:arguments];
    va_end(arguments);
    @synchronized (MockLog) { [MockLog addObject:line]; }
}
static NSString *Text(const char *text) { return text ? @(text) : @""; }
static MockRequest *Request(DNSServiceRef reference) { return (__bridge MockRequest *)(void *)reference; }
static MockRequest *Make(DNSServiceRef *reference, DNSServiceFlags flags) {
    MockRequest *request = [MockRequest new];
    if (flags & kDNSServiceFlagsShareConnection) request->parent = Request(*reference);
    socketpair(AF_UNIX, SOCK_STREAM, 0, request->ends);
    request->answers = [NSMutableArray array];
    *reference = (DNSServiceRef)(void *)CFBridgingRetain(request);
    @synchronized (MockLog) {
        if (!requests) requests = [NSMutableSet set];
        [requests addObject:[NSValue valueWithPointer:*reference]];
    }
    return request;
}
static void GiveNext(MockRequest *request) {
    dispatch_block_t answer = nil;
    @synchronized (request) {
        if (!request->isOver && request->answers.count) {
            answer = request->answers[0];
            [request->answers removeObjectAtIndex:0];
        }
    }
    if (answer) answer();
}
static void Answer(MockRequest *request, dispatch_block_t answer) {
    if (request->parent) {
        Answer(request->parent, ^{ if (!request->isOver) answer(); });
        return;
    }
    @synchronized (request) {
        [request->answers addObject:answer];
        if (request->queue) dispatch_async(request->queue, ^{ GiveNext(request); }); else write(request->ends[1], "", 1);
    }
}

// MARK: - References

static DNSServiceErrorType Connect(DNSServiceRef *reference) {
    Make(reference, 0);
    return 0;
}
static DNSServiceErrorType SetQueue(DNSServiceRef reference, dispatch_queue_t queue) {
    MockRequest *request = Request(reference);
    @synchronized (request) {
        request->queue = queue;
        if (queue) for (NSUInteger i = 0; i < request->answers.count; i++) dispatch_async(queue, ^{ GiveNext(request); });
    }
    return 0;
}
static dnssd_sock_t Socket(DNSServiceRef reference) { return Request(reference)->ends[0]; }
static DNSServiceErrorType Process(DNSServiceRef reference) {
    char byte;
    read(Request(reference)->ends[0], &byte, 1);
    GiveNext(Request(reference));
    return 0;
}
static void Free(DNSServiceRef reference) {
    NSValue *value = [NSValue valueWithPointer:reference];
    @synchronized (MockLog) {
        if (![requests containsObject:value]) return;
        [requests removeObject:value];
    }
    MockRequest *request = CFBridgingRelease(reference);
    @synchronized (request) {
        request->isOver = YES;
        close(request->ends[0]);
        close(request->ends[1]);
    }
}

// MARK: - Requests

static DNSServiceErrorType Register(DNSServiceRef *reference, DNSServiceFlags flags, uint32_t interface, const char *name, const char *type, const char *domain, const char *host, uint16_t port, uint16_t length, const void *text, DNSServiceRegisterReply reply, void *context) {
    Log(@"register %x %@ %@ %d %@", flags, Text(name), Text(type), MockAnswers[@"port"] ? ntohs(port) : 0, [[NSString alloc] initWithData:[NSData dataWithBytes:text length:text ? length : 0] encoding:NSISOLatin1StringEncoding]);
    int error = [MockAnswers[@"register"] intValue];
    if (error == -1) return kDNSServiceErr_BadParam;
    MockRequest *request = Make(reference, flags);
    DNSServiceRef made = *reference;
    NSString *published = [Text(name) stringByAppendingString:MockAnswers[@"suffix"] ?: @""], *kind = Text(type);
    Answer(request, ^{ if (reply) reply(made, kDNSServiceFlagsAdd, error, published.UTF8String, kind.UTF8String, "local.", context); });
    return 0;
}
static DNSServiceErrorType Update(DNSServiceRef reference, DNSRecordRef record, DNSServiceFlags flags, uint16_t length, const void *data, uint32_t life) {
    Log(@"update %@", [[NSString alloc] initWithData:[NSData dataWithBytes:data length:length] encoding:NSISOLatin1StringEncoding]);
    return 0;
}
static DNSServiceErrorType Browse(DNSServiceRef *reference, DNSServiceFlags flags, uint32_t interface, const char *type, const char *domain, DNSServiceBrowseReply reply, void *context) {
    Log(@"browse %x %@ %@", flags, Text(type), Text(domain));
    int error = [MockAnswers[@"browse"] intValue];
    if (error == -1) return kDNSServiceErr_BadParam;
    MockRequest *request = Make(reference, flags);
    DNSServiceRef made = *reference;
    NSString *kind = Text(type);
    if (error) Answer(request, ^{ reply(made, 0, 0, error, NULL, NULL, NULL, context); });
    else for (NSArray *found in MockAnswers[@"found"])
        Answer(request, ^{ reply(made, [found[0] unsignedIntValue], [found[1] unsignedIntValue], 0, [found[2] UTF8String], kind.UTF8String, "local.", context); });
    return 0;
}
static DNSServiceErrorType Enumerate(DNSServiceRef *reference, DNSServiceFlags flags, uint32_t interface, DNSServiceDomainEnumReply reply, void *context) {
    Log(@"domains %x", flags);
    MockRequest *request = Make(reference, flags);
    DNSServiceRef made = *reference;
    for (NSArray *found in MockAnswers[@"domains"]) Answer(request, ^{ reply(made, [found[0] unsignedIntValue], interface, 0, [found[1] UTF8String], context); });
    return 0;
}
static DNSServiceErrorType Resolve(DNSServiceRef *reference, DNSServiceFlags flags, uint32_t interface, const char *name, const char *type, const char *domain, DNSServiceResolveReply reply, void *context) {
    Log(@"resolve %@ %@ %@", Text(name), Text(type), Text(domain));
    int error = [MockAnswers[@"resolve"] intValue];
    if (error == -1) return kDNSServiceErr_BadParam;
    MockRequest *request = Make(reference, flags);
    DNSServiceRef made = *reference;
    NSString *host = MockAnswers[@"host"] ?: @"host.local.";
    uint16_t port = htons([MockAnswers[@"port"] ?: @8080 unsignedShortValue]);
    if (error != 1) Answer(request, ^{ reply(made, 0, 5, error, "whole name", host.UTF8String, port, 4, (const unsigned char *)"\3a=1", context); });
    return 0;
}
// The addresses are 192.0.2.1 and fe80::1, or those of this Mac if the test chose the host.
static NSData *Four(void) { return [NSData dataWithBytes:MockAnswers[@"host"] ? (uint8_t[]){127, 0, 0, 1} : (uint8_t[]){192, 0, 2, 1} length:4]; }
static NSData *Six(void) {
    struct in6_addr own = in6addr_loopback, other = {{{0xfe, 0x80, [15] = 1}}};
    return [NSData dataWithBytes:MockAnswers[@"host"] ? &own : &other length:sizeof own];
}
static DNSServiceErrorType GetAddresses(DNSServiceRef *reference, DNSServiceFlags flags, uint32_t interface, DNSServiceProtocol protocol, const char *host, DNSServiceGetAddrInfoReply reply, void *context) {
    MockRequest *request = Make(reference, flags);
    DNSServiceRef made = *reference;
    NSString *name = Text(host);
    Answer(request, ^{
        struct sockaddr_in address = {.sin_len = sizeof address, .sin_family = AF_INET};
        [Four() getBytes:&address.sin_addr length:4];
        reply(made, kDNSServiceFlagsAdd | kDNSServiceFlagsMoreComing, interface, 0, name.UTF8String, (struct sockaddr *)&address, 120, context);
    });
    Answer(request, ^{
        struct sockaddr_in6 address = {.sin6_len = sizeof address, .sin6_family = AF_INET6, .sin6_scope_id = interface};
        [Six() getBytes:&address.sin6_addr length:sizeof address.sin6_addr];
        reply(made, kDNSServiceFlagsAdd, interface, 0, name.UTF8String, (struct sockaddr *)&address, 120, context);
    });
    return 0;
}
static DNSServiceErrorType Query(DNSServiceRef *reference, DNSServiceFlags flags, uint32_t interface, const char *host, uint16_t type, uint16_t class, DNSServiceQueryRecordReply reply, void *context) {
    MockRequest *request = Make(reference, flags);
    DNSServiceRef made = *reference;
    NSString *name = Text(host);
    NSArray<NSData *> *records = @[];
    if (type == kDNSServiceType_A) records = @[Four()];
    if (type == kDNSServiceType_AAAA) records = @[Six()];
    if (type == kDNSServiceType_TXT) records = MockAnswers[@"text"];
    for (NSData *record in records) Answer(request, ^{ reply(made, kDNSServiceFlagsAdd, interface, 0, name.UTF8String, type, class, (uint16_t)record.length, record.bytes, 120, context); });
    return 0;
}

// MARK: - Sockets

static int Bind(int handle, const struct sockaddr *address, socklen_t length) {
    struct sockaddr_storage copy = {0};
    memcpy(&copy, address, MIN(length, sizeof copy));
    if (address->sa_family == AF_INET) ((struct sockaddr_in *)&copy)->sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    if (address->sa_family == AF_INET6) ((struct sockaddr_in6 *)&copy)->sin6_addr = in6addr_loopback;
    return bind(handle, (struct sockaddr *)&copy, length);
}

#define INSTEAD(ours, system) __attribute__((used, section("__DATA,__interpose"))) static struct { const void *new, *old; } system##Pair = {(const void *)ours, (const void *)system};
INSTEAD(Connect, DNSServiceCreateConnection)
INSTEAD(SetQueue, DNSServiceSetDispatchQueue)
INSTEAD(Socket, DNSServiceRefSockFD)
INSTEAD(Process, DNSServiceProcessResult)
INSTEAD(Free, DNSServiceRefDeallocate)
INSTEAD(Register, DNSServiceRegister)
INSTEAD(Update, DNSServiceUpdateRecord)
INSTEAD(Browse, DNSServiceBrowse)
INSTEAD(Enumerate, DNSServiceEnumerateDomains)
INSTEAD(Resolve, DNSServiceResolve)
INSTEAD(GetAddresses, DNSServiceGetAddrInfo)
INSTEAD(Query, DNSServiceQueryRecord)
INSTEAD(Bind, bind)
