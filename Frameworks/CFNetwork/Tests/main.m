// Loads URLs from a small server in this process, and checks what the program is told. Every expectation was recorded with the system's
// own classes on macOS 27.0, on which this program passes too.
#import "MockSystem.h"
#import <CFNetwork/CFNetwork.h>
#import <CommonCrypto/CommonDigest.h>
#import <arpa/inet.h>
#import <dns_sd.h>
#import <netdb.h>
#import <objc/runtime.h>
#import <sys/socket.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int failures;
#define CHECK(...) do { if (!(__VA_ARGS__)) { failures++; printf("line %d failed: %s\n", __LINE__, #__VA_ARGS__); } } while (0)
/// Compares two objects, and shows the first when they differ.
#define SAME(a, ...) do { id value = (a), wanted = (__VA_ARGS__); if (value != wanted && ![value isEqual:wanted]) { failures++; printf("line %d failed: %s is %s\n", __LINE__, #a, [[value description] UTF8String]); } } while (0)

static NSData *Bytes(NSString *text) { return [text dataUsingEncoding:NSUTF8StringEncoding]; }
static NSString *Text(NSData *data) { return data ? [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] : nil; }

/// Runs the main run loop until a condition holds; false when it doesn't in time.
static BOOL Wait(BOOL (^condition)(void)) {
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:15];
    while (!condition()) {
        if (end.timeIntervalSinceNow < 0) return NO;
        [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];
    }
    return YES;
}
#define WAIT(...) CHECK(Wait(^BOOL{ return (__VA_ARGS__); }))
static void Pause(double seconds) { [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]]; }

// MARK: - The server

static int port;
static NSCountedSet<NSString *> *visits;
static NSUInteger Visits(NSString *path) { @synchronized (visits) { return [visits countForObject:path]; } }

static void Send(int client, NSData *data) {
    const char *bytes = data.bytes;
    for (size_t sent = 0; sent < data.length;) {
        ssize_t count = send(client, bytes + sent, data.length - sent, 0);
        if (count <= 0) return;
        sent += (size_t)count;
    }
}
static void Answer(int client, NSString *status, NSArray<NSString *> *fields, NSData *body) {
    NSMutableString *head = [NSMutableString stringWithFormat:@"HTTP/1.1 %@\r\nContent-Length: %lu\r\n", status, body.length];
    for (NSString *field in fields) [head appendFormat:@"%@\r\n", field];
    [head appendString:@"\r\n"];
    NSMutableData *all = [Bytes(head) mutableCopy];
    [all appendData:body];
    Send(client, all);
}
static NSData *Read(int client, NSMutableData *buffer, NSUInteger count) {
    while (buffer.length < count) {
        char bytes[4096];
        ssize_t got = recv(client, bytes, sizeof bytes, 0);
        if (got <= 0) return nil;
        [buffer appendBytes:bytes length:(NSUInteger)got];
    }
    NSData *result = [buffer subdataWithRange:NSMakeRange(0, count)];
    [buffer replaceBytesInRange:NSMakeRange(0, count) withBytes:NULL length:0];
    return result;
}
/// Sends messages back as they came, until "bye", which it answers by closing.
static void ServeSocket(int client, NSMutableData *buffer, NSString *key) {
    NSData *text = Bytes([key stringByAppendingString:@"258EAFA5-E914-47DA-95CA-C5AB0DC85B11"]);
    unsigned char hash[CC_SHA1_DIGEST_LENGTH];
    CC_SHA1(text.bytes, (CC_LONG)text.length, hash);
    NSString *accept = [[NSData dataWithBytes:hash length:sizeof hash] base64EncodedStringWithOptions:0];
    Send(client, Bytes([NSString stringWithFormat:@"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: %@\r\nSec-WebSocket-Protocol: p2\r\n\r\n", accept]));
    for (;;) {
        const unsigned char *head = [Read(client, buffer, 2) bytes];
        if (!head) return;
        unsigned char first = head[0], length = head[1] & 127;
        NSData *mask = Read(client, buffer, 4);
        NSMutableData *body = [Read(client, buffer, length) mutableCopy];
        if (!mask || !body) return;
        for (NSUInteger i = 0; i < length; i++) ((unsigned char *)body.mutableBytes)[i] ^= ((const unsigned char *)mask.bytes)[i % 4];
        if ((first & 15) == 8) { Send(client, [NSData dataWithBytes:(char[]){(char)0x88, 0} length:2]); return; }
        if ((first & 15) == 9) first = 0x8A;
        if ([Text(body) isEqual:@"bye"]) { first = 0x88; body = [NSMutableData dataWithBytes:(unsigned char[]){4001 >> 8, 4001 & 255, 'w', 'h', 'y'} length:5]; }
        unsigned char answer[2] = {first, (unsigned char)body.length};
        NSMutableData *frame = [NSMutableData dataWithBytes:answer length:2];
        [frame appendData:body];
        Send(client, frame);
        if (first == 0x88) return;
    }
}
static void Serve(int client) {
    NSMutableData *buffer = [NSMutableData data];
    for (;;) @autoreleasepool {
        NSRange end;
        while ((end = [buffer rangeOfData:Bytes(@"\r\n\r\n") options:0 range:NSMakeRange(0, buffer.length)]).length == 0) {
            char bytes[4096];
            ssize_t got = recv(client, bytes, sizeof bytes, 0);
            if (got <= 0) return;
            [buffer appendBytes:bytes length:(NSUInteger)got];
        }
        NSArray<NSString *> *lines = [Text(Read(client, buffer, NSMaxRange(end))) componentsSeparatedByString:@"\r\n"];
        NSArray<NSString *> *first = [lines[0] componentsSeparatedByString:@" "];
        NSMutableDictionary<NSString *, NSString *> *fields = [NSMutableDictionary dictionary];
        for (NSString *line in lines) {
            NSRange colon = [line rangeOfString:@": "];
            if (colon.length) fields[[line substringToIndex:colon.location].lowercaseString] = [line substringFromIndex:NSMaxRange(colon)];
        }
        NSString *method = first[0], *path = first[1];
        @synchronized (visits) { [visits addObject:path]; }
        NSData *body = [NSData data];
        if ([fields[@"transfer-encoding"].lowercaseString isEqual:@"chunked"]) {
            NSMutableData *all = [NSMutableData data];
            for (;;) {
                NSMutableString *size = [NSMutableString string];
                while (![size hasSuffix:@"\r\n"]) {
                    NSData *next = Read(client, buffer, 1);
                    if (!next) return;
                    [size appendString:Text(next)];
                }
                NSUInteger count = strtoul(size.UTF8String, NULL, 16);
                NSData *chunk = Read(client, buffer, count + 2);
                if (!chunk) return;
                if (count == 0) break;
                [all appendData:[chunk subdataWithRange:NSMakeRange(0, count)]];
            }
            body = all;
        } else if (fields[@"content-length"]) {
            body = Read(client, buffer, (NSUInteger)[fields[@"content-length"] integerValue]);
            if (!body) return;
        }
        NSString *plain = @"Content-Type: text/plain";
        if ([path isEqual:@"/plain"]) Answer(client, @"200 OK", @[plain], [method isEqual:@"HEAD"] ? NSData.data : Bytes(@"hello"));
        else if ([path isEqual:@"/echo"]) Answer(client, @"200 OK", @[plain, @"Cache-Control: no-store"], Bytes([NSString stringWithFormat:@"%@ %@ q=%@ a=%@ c=%@", method, Text(body), fields[@"x-q"], fields[@"accept"], fields[@"cookie"]]));
        else if ([path isEqual:@"/cookie"]) Answer(client, @"200 OK", @[plain, @"Set-Cookie: a=b; path=/"], Bytes(@"c"));
        else if ([path isEqual:@"/chunk"]) Send(client, Bytes(@"HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nTransfer-Encoding: chunked\r\n\r\n3\r\none\r\n3\r\ntwo\r\n0\r\n\r\n"));
        else if ([path isEqual:@"/sniff"]) Answer(client, @"200 OK", @[], Bytes(@"<html><body>x</body></html>"));
        else if ([path isEqual:@"/loop"]) Answer(client, @"302 Found", @[@"Location: /loop"], NSData.data);
        else if ([path isEqual:@"/301"]) Answer(client, @"301 Moved", @[@"Location: /echo"], Bytes(@"moved"));
        else if ([path isEqual:@"/307"]) Answer(client, @"307 Moved", @[@"Location: /echo"], Bytes(@"moved"));
        else if ([path isEqual:@"/404"]) Answer(client, @"404 Not Found", @[plain], Bytes(@"none"));
        else if ([path isEqual:@"/fresh"]) Answer(client, @"200 OK", @[plain, @"Cache-Control: max-age=600"], Bytes(@"fresh"));
        else if ([path isEqual:@"/etag"]) {
            if ([fields[@"if-none-match"] isEqual:@"\"e\""]) Answer(client, @"304 Not Modified", @[@"ETag: \"e\""], NSData.data);
            else Answer(client, @"200 OK", @[plain, @"ETag: \"e\"", @"Cache-Control: no-cache"], Bytes(@"tagged"));
        } else if ([path isEqual:@"/basic"]) {
            if ([fields[@"authorization"] isEqual:@"Basic dTpw"]) Answer(client, @"200 OK", @[plain], Bytes(@"in"));
            else Answer(client, @"401 Unauthorized", @[plain, @"WWW-Authenticate: Basic realm=\"r\""], Bytes(@"no"));
        } else if ([path isEqual:@"/big"]) {
            NSString *range = fields[@"range"];
            NSUInteger from = range ? (NSUInteger)[[range substringFromIndex:6] integerValue] : 0, size = 300000;
            NSMutableData *rest = [NSMutableData dataWithLength:size - from];
            memset(rest.mutableBytes, 'x', rest.length);
            NSString *head = range ? [NSString stringWithFormat:@"HTTP/1.1 206 Partial Content\r\nContent-Range: bytes %lu-%lu/%lu\r\n", from, size - 1, size] : @"HTTP/1.1 200 OK\r\n";
            Send(client, Bytes([head stringByAppendingFormat:@"Content-Type: text/plain\r\nETag: \"b\"\r\nAccept-Ranges: bytes\r\nContent-Length: %lu\r\n\r\n", rest.length]));
            for (NSUInteger at = 0; at < rest.length; at += 30000) {
                Send(client, [rest subdataWithRange:NSMakeRange(at, MIN(30000, rest.length - at))]);
                usleep(range ? 1000 : 100000);
            }
        } else if ([path isEqual:@"/ws"]) { ServeSocket(client, buffer, fields[@"sec-websocket-key"]); return; }
        else if ([path isEqual:@"/short"]) { Send(client, Bytes(@"HTTP/1.1 200 OK\r\nContent-Length: 10\r\n\r\nabc")); return; }
        else if ([path isEqual:@"/garbage"]) { Send(client, Bytes(@"nonsense\r\n\r\n")); return; }
        else if ([path isEqual:@"/digest"]) {
            if ([fields[@"authorization"] hasPrefix:@"Digest username=\"u\""]) Answer(client, @"200 OK", @[plain], Bytes(@"in"));
            else Answer(client, @"401 Unauthorized", @[plain, @"WWW-Authenticate: Digest realm=\"D\", nonce=\"abc\", qop=\"auth\", domain=\"/digest\""], Bytes(@"no"));
        } else if ([path isEqual:@"/x.pac"]) Answer(client, @"200 OK", @[plain], Bytes(@"function FindProxyForURL(url, host) { return 'PROXY z:1'; }"));
        else if ([path isEqual:@"/hang"]) { sleep(20); return; }
        else return; // /empty: the connection ends with no answer.
    }
}
/// A socket on a free port of this machine.
static int Listen(int *number) {
    int server = socket(AF_INET, SOCK_STREAM, 0);
    struct sockaddr_in address = {.sin_len = sizeof address, .sin_family = AF_INET, .sin_addr.s_addr = htonl(INADDR_LOOPBACK)};
    socklen_t size = sizeof address;
    if (bind(server, (struct sockaddr *)&address, size) || listen(server, 32) || getsockname(server, (struct sockaddr *)&address, &size)) { perror("server"); exit(1); }
    *number = ntohs(address.sin_port);
    return server;
}
static void StartServer(void) {
    signal(SIGPIPE, SIG_IGN);
    visits = [NSCountedSet set];
    int server = Listen(&port);
    [NSThread detachNewThreadWithBlock:^{
        for (;;) {
            int client = accept(server, NULL, NULL);
            if (client < 0) continue;
            [NSThread detachNewThreadWithBlock:^{ Serve(client); close(client); }];
        }
    }];
}
static NSURL *At(NSString *path) { return [NSURL URLWithString:[NSString stringWithFormat:@"http://127.0.0.1:%d%@", port, path]]; }

// MARK: - Delegates

/// Notes what it is told, in order.
@interface Listener : NSObject <NSURLSessionDataDelegate, NSURLSessionDownloadDelegate, NSURLSessionWebSocketDelegate, NSURLSessionStreamDelegate>
@property NSMutableArray<NSString *> *events;
@property NSMutableData *data;
@property NSURLResponse *response;
@property NSError *error;
@property NSURLSessionTaskMetrics *metrics;
@property BOOL isDone, isInvalid, refusesRedirects;
@property NSURLSessionResponseDisposition disposition;
@property (copy) NSURLCredential *(^credential)(NSURLAuthenticationChallenge *);
@property (weak) NSURLSessionTask *download;
@property int64_t resumedAt;
@end
@implementation Listener
- (instancetype)init { if ((self = [super init])) { _events = [NSMutableArray array]; _data = [NSMutableData data]; _disposition = NSURLSessionResponseAllow; } return self; }
/// One event for several of a kind in a row.
- (void)note:(NSString *)event { if (![_events.lastObject isEqual:event]) [_events addObject:event]; }
- (NSString *)log { return [_events componentsJoinedByString:@" "]; }
- (void)URLSession:(NSURLSession *)session didBecomeInvalidWithError:(NSError *)error { _isInvalid = YES; }
- (void)URLSession:(NSURLSession *)session didCreateTask:(NSURLSessionTask *)task { [self note:@"create"]; }
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task willPerformHTTPRedirection:(NSHTTPURLResponse *)response newRequest:(NSURLRequest *)request completionHandler:(void (^)(NSURLRequest *))handler {
    [self note:@"redirect"];
    handler(_refusesRedirects ? nil : request);
}
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task needNewBodyStream:(void (^)(NSInputStream *))handler { [self note:@"stream"]; handler([NSInputStream inputStreamWithData:Bytes(@"streamed")]); }
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didSendBodyData:(int64_t)count totalBytesSent:(int64_t)sent totalBytesExpectedToSend:(int64_t)expected { [self note:[NSString stringWithFormat:@"sent%lld", sent]]; }
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didFinishCollectingMetrics:(NSURLSessionTaskMetrics *)metrics { [self note:@"metrics"]; _metrics = metrics; }
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error { [self note:@"complete"]; _error = error; _isDone = YES; }
- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)task didReceiveResponse:(NSURLResponse *)response completionHandler:(void (^)(NSURLSessionResponseDisposition))handler { [self note:@"response"]; _response = response; handler(_disposition); }
- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)task didBecomeDownloadTask:(NSURLSessionDownloadTask *)download {
    [self note:@"became"];
    // QUIRK: the download has the number of the task it was.
    CHECK(download.taskIdentifier == task.taskIdentifier);
}
- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)task didReceiveData:(NSData *)data { [self note:@"data"]; [_data appendData:data]; }
- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)task willCacheResponse:(NSCachedURLResponse *)response completionHandler:(void (^)(NSCachedURLResponse *))handler { [self note:@"cache"]; handler(response); }
- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didFinishDownloadingToURL:(NSURL *)file { [self note:@"file"]; _data = [NSMutableData dataWithContentsOfURL:file]; }
- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didWriteData:(int64_t)count totalBytesWritten:(int64_t)written totalBytesExpectedToWrite:(int64_t)expected { [self note:@"wrote"]; }
- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didResumeAtOffset:(int64_t)offset expectedTotalBytes:(int64_t)expected { [self note:@"resumed"]; _resumedAt = offset; }
- (void)URLSession:(NSURLSession *)session webSocketTask:(NSURLSessionWebSocketTask *)task didOpenWithProtocol:(NSString *)protocol { [self note:[@"open-" stringByAppendingString:protocol ?: @""]]; }
- (void)URLSession:(NSURLSession *)session webSocketTask:(NSURLSessionWebSocketTask *)task didCloseWithCode:(NSURLSessionWebSocketCloseCode)code reason:(NSData *)reason { [self note:[NSString stringWithFormat:@"close-%ld-%@", (long)code, Text(reason)]]; }
- (void)URLSession:(NSURLSession *)session streamTask:(NSURLSessionStreamTask *)task didBecomeInputStream:(NSInputStream *)input outputStream:(NSOutputStream *)output {
    // QUIRK: the streams aren't open yet.
    CHECK(input.streamStatus == NSStreamStatusNotOpen && output.streamStatus == NSStreamStatusNotOpen);
    [self note:@"streams"];
}
@end

/// One that also answers challenges.
@interface Keeper : Listener
@end
@implementation Keeper
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))handler {
    [self note:[NSString stringWithFormat:@"challenge%ld", (long)challenge.previousFailureCount]];
    SAME(challenge.protectionSpace.realm, @"r");
    SAME(challenge.protectionSpace.authenticationMethod, NSURLAuthenticationMethodHTTPBasic);
    CHECK([(NSHTTPURLResponse *)challenge.failureResponse statusCode] == 401);
    NSURLCredential *credential = self.credential(challenge);
    handler(credential ? NSURLSessionAuthChallengeUseCredential : NSURLSessionAuthChallengePerformDefaultHandling, credential);
}
@end
/// One with only the session's method for challenges.
@interface Doorman : Listener
@end
@implementation Doorman
- (void)URLSession:(NSURLSession *)session didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))handler {
    [self note:@"session-challenge"];
    handler(NSURLSessionAuthChallengePerformDefaultHandling, nil);
}
@end

/// Loads zz: URLs, and http ones for the host "mine".
@interface Mine : NSURLProtocol
@end
@implementation Mine
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { return [request.URL.scheme isEqual:@"zz"] || [request.URL.host isEqual:@"mine"]; }
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request { return request; }
- (void)startLoading {
    if ([self.request.URL.path isEqual:@"/fail"]) { [self.client URLProtocol:self didFailWithError:[NSError errorWithDomain:@"mine" code:7 userInfo:nil]]; return; }
    [self.client URLProtocol:self didReceiveResponse:[[NSURLResponse alloc] initWithURL:self.request.URL MIMEType:@"a/b" expectedContentLength:3 textEncodingName:nil] cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    [self.client URLProtocol:self didLoadData:Bytes(@"abc")];
    [self.client URLProtocolDidFinishLoading:self];
}
- (void)stopLoading {}
@end

static NSURLSession *Session(Listener *listener) {
    return [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.ephemeralSessionConfiguration delegate:listener delegateQueue:NSOperationQueue.mainQueue];
}
/// Loads a request to its end with a delegate of its own.
static __kindof Listener *Run(Listener *listener, NSURLRequest *request) {
    NSURLSession *session = Session(listener);
    [[session dataTaskWithRequest:request] resume];
    WAIT(listener.isDone);
    [session finishTasksAndInvalidate];
    return listener;
}
static Listener *Get(NSString *path) { return Run([Listener new], [NSURLRequest requestWithURL:At(path)]); }
static NSMutableURLRequest *Request(NSString *method, NSString *path, NSString *body) {
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:At(path)];
    request.HTTPMethod = method;
    request.HTTPBody = body ? Bytes(body) : nil;
    return request;
}

// MARK: - Values

/// Archives an object and reads it back with the class it has here: the process may hold the system's by the same name.
static id Copy(id object) {
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:YES error:NULL];
    NSKeyedUnarchiver *reader = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    [reader setClass:[object class] forClassName:NSStringFromClass([object class])];
    return [reader decodeObjectOfClass:[object class] forKey:NSKeyedArchiveRootObjectKey];
}
// Members that no header declares, observed on macOS 27.0.
@interface NSURLRequest (Hidden)
@property (class) NSTimeInterval defaultTimeoutInterval;
@end
@interface NSURLProtocol (Hidden)
+ (Class)_protocolClassForRequest:(NSURLRequest *)request;
@end
@interface FooProtocol : NSURLProtocol
@end
@implementation FooProtocol
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { return [request.URL.scheme isEqual:@"foo"] || [request.URL.host isEqual:@"mine"]; }
@end
@interface NSURLRequest (CFRequests)
- (const void *)_CFURLRequest;
- (instancetype)_initWithCFURLRequest:(const void *)request;
@end

static void TestHidden(void) {
    NSMutableURLRequest *source = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"http://a.test/x"] cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:7];
    source.HTTPMethod = @"PUT";
    [source setValue:@"1" forHTTPHeaderField:@"X-A"];
    const void *same = source._CFURLRequest;
    CHECK(same == (__bridge const void *)source);
    NSURLRequest *made = [[NSURLRequest alloc] _initWithCFURLRequest:same];
    NSMutableURLRequest *mutable = [[NSMutableURLRequest alloc] _initWithCFURLRequest:same];
    CHECK([made isEqual:source] && made.timeoutInterval == 7 && ![made isKindOfClass:NSMutableURLRequest.class] && [mutable isKindOfClass:NSMutableURLRequest.class]);
    source.HTTPMethod = @"POST";
    mutable.HTTPMethod = @"DELETE";
    SAME(made.HTTPMethod, @"PUT");
    SAME(source.HTTPMethod, @"POST");
    CHECK([[NSURLRequest alloc] _initWithCFURLRequest:NULL] == nil);

    NSURL *url = [NSURL URLWithString:@"http://mine/"];
    CHECK(NSURLRequest.defaultTimeoutInterval == 60);
    NSURLRequest.defaultTimeoutInterval = 5;
    CHECK([NSURLRequest requestWithURL:url].timeoutInterval == 5 && [NSURLRequest new].timeoutInterval == 5);
    CHECK(NSURLSessionConfiguration.defaultSessionConfiguration.timeoutIntervalForRequest == 60);
    NSURLRequest.defaultTimeoutInterval = -1;
    CHECK(NSURLRequest.defaultTimeoutInterval == 0);
    NSURLRequest.defaultTimeoutInterval = 60;

    NSURLRequest *request = [NSURLRequest requestWithURL:url], *foo = [NSURLRequest requestWithURL:[NSURL URLWithString:@"foo://a"]];
    CHECK([NSURLProtocol _protocolClassForRequest:request] && ![NSURLProtocol _protocolClassForRequest:foo]);
    [NSURLProtocol registerClass:FooProtocol.class];
    CHECK([NSURLProtocol _protocolClassForRequest:request] == FooProtocol.class && [NSURLProtocol _protocolClassForRequest:foo] == FooProtocol.class);
    [NSURLProtocol unregisterClass:FooProtocol.class];
    CHECK([NSURLProtocol _protocolClassForRequest:request] != FooProtocol.class);

    NSURLSessionConfiguration *configuration = NSURLSessionConfiguration.defaultSessionConfiguration;
    SAME([configuration valueForKey:@"_sourceApplicationBundleIdentifier"], nil);
    [configuration setValue:@"a.b" forKey:@"_sourceApplicationBundleIdentifier"];
    [configuration setValue:@2 forKey:@"multipathServiceType"];
    SAME([configuration valueForKey:@"multipathServiceType"], @2);
    NSURLSessionConfiguration *copy = [configuration copy];
    SAME([copy valueForKey:@"_sourceApplicationBundleIdentifier"], @"a.b");
    // QUIRK: a copy has no multipath type.
    SAME([copy valueForKey:@"multipathServiceType"], @0);
}

static void TestRequests(void) {
    NSURL *url = [NSURL URLWithString:@"http://a.com/b"];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    CHECK(request.timeoutInterval == 60 && request.cachePolicy == NSURLRequestUseProtocolCachePolicy && request.HTTPShouldHandleCookies && request.allowsCellularAccess);
    SAME(request.HTTPMethod, @"GET");
    SAME(request.allHTTPHeaderFields, nil);
    // QUIRK: a request made with no URL still has the usual timeout.
    CHECK([NSURLRequest new].URL == nil && [NSURLRequest new].timeoutInterval == 60);
    [request setValue:@"1" forHTTPHeaderField:@"x-a"];
    [request addValue:@"2" forHTTPHeaderField:@"X-A"];
    SAME([request valueForHTTPHeaderField:@"X-a"], @"1,2");
    // QUIRK: setting the fields adds to those that are there.
    request.allHTTPHeaderFields = @{@"content-type": @"q"};
    SAME(request.allHTTPHeaderFields, @{@"X-A": @"1,2", @"Content-Type": @"q"});
    request.HTTPMethod = @"post";
    SAME(request.HTTPMethod, @"POST");
    request.HTTPBody = Bytes(@"abc");
    request.HTTPBodyStream = [NSInputStream inputStreamWithData:Bytes(@"d")];
    SAME(request.HTTPBody, nil);
    request.HTTPBody = Bytes(@"abc");
    SAME(request.HTTPBodyStream, nil);
    SAME(Copy(request), request);
    CHECK([[request copy] isKindOfClass:NSMutableURLRequest.class] && [request copy] != request);
    // QUIRK: requests with different timeouts are equal, and those with different properties aren't.
    NSMutableURLRequest *other = [request mutableCopy];
    other.timeoutInterval = 5;
    SAME(other, request);
    [NSURLProtocol setProperty:@"v" forKey:@"k" inRequest:other];
    SAME([NSURLProtocol propertyForKey:@"k" inRequest:other], @"v");
    CHECK(![other isEqual:request]);
}
static void TestResponses(void) {
    NSURL *url = [NSURL URLWithString:@"http://a.com/x/y.html"];
    // QUIRK: a response with no type has the one for unknown data.
    SAME([[NSURLResponse alloc] initWithURL:url MIMEType:nil expectedContentLength:4 textEncodingName:nil].MIMEType, @"application/octet-stream");
    NSHTTPURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:url statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:@{@"content-type": @"Text/HTML; charset=\"Utf-8\"", @"Content-Length": @"12"}];
    SAME(response.MIMEType, @"text/html");
    SAME(response.textEncodingName, @"\"utf-8\"");
    CHECK(response.expectedContentLength == 12 && [Copy(response) statusCode] == 200);
    SAME([response valueForHTTPHeaderField:@"CONTENT-LENGTH"], @"12");
    SAME(response.suggestedFilename, @"y.html");
    SAME([NSHTTPURLResponse localizedStringForStatusCode:404], @"not found");
}
static NSHTTPCookie *Cookie(NSDictionary *more) {
    NSMutableDictionary *properties = [@{NSHTTPCookieName: @"n", NSHTTPCookieValue: @"v", NSHTTPCookieDomain: @"a.com", NSHTTPCookiePath: @"/"} mutableCopy];
    [properties addEntriesFromDictionary:more];
    return [NSHTTPCookie cookieWithProperties:properties];
}
static void TestCookies(void) {
    CHECK([NSHTTPCookie cookieWithProperties:@{NSHTTPCookieName: @"n"}] == nil);
    CHECK(Cookie(@{}).isSessionOnly && Cookie(@{NSHTTPCookieSecure: @NO}).isSecure);
    SAME(Cookie(@{}), Cookie(@{}));
    // QUIRK: an age counts only when nothing is said of discarding the cookie, even FALSE.
    CHECK(!Cookie(@{NSHTTPCookieMaximumAge: @"100"}).isSessionOnly);
    CHECK(Cookie(@{NSHTTPCookieMaximumAge: @"100", NSHTTPCookieDiscard: @"FALSE"}).isSessionOnly);
    // QUIRK: a cookie is made on a whole second.
    double created = [Cookie(@{}).properties[@"Created"] doubleValue];
    CHECK(created > 0 && created == floor(created));
    NSURL *url = [NSURL URLWithString:@"http://www.a.com/x/y"];
    NSArray<NSHTTPCookie *> *read = [NSHTTPCookie cookiesWithResponseHeaderFields:@{@"Set-Cookie": @"a=b; domain=a.com; path=/x, c=d"} forURL:url];
    SAME([read valueForKey:@"name"], @[@"a", @"c"]);
    SAME(read.firstObject.domain, @".a.com");
    SAME([NSHTTPCookie requestHeaderFieldsWithCookies:read], @{@"Cookie": @"a=b; c=d"});

    NSHTTPCookieStorage *storage = NSURLSessionConfiguration.ephemeralSessionConfiguration.HTTPCookieStorage;
    __block int notes = 0;
    id observer = [NSNotificationCenter.defaultCenter addObserverForName:NSHTTPCookieManagerCookiesChangedNotification object:storage queue:nil usingBlock:^(NSNotification *note) { notes++; }];
    CHECK(storage.cookieAcceptPolicy == NSHTTPCookieAcceptPolicyOnlyFromMainDocumentDomain);
    [storage setCookies:read forURL:url mainDocumentURL:url];
    CHECK([storage cookiesForURL:url].count == 2 && [storage cookiesForURL:[NSURL URLWithString:@"http://b.a.com/x"]].count == 1);
    [storage setCookies:read forURL:url mainDocumentURL:[NSURL URLWithString:@"http://z.com/"]];
    [storage deleteCookie:read[0]];
    CHECK(storage.cookies.count == 1);
    Pause(0.3);
    // QUIRK: there is no notification from a storage in memory.
    CHECK(notes == 0);
    [NSNotificationCenter.defaultCenter removeObserver:observer];
}
static void TestCredentials(void) {
    NSURLCredentialStorage *storage = NSURLSessionConfiguration.ephemeralSessionConfiguration.URLCredentialStorage;
    NSURLProtectionSpace *space = [[NSURLProtectionSpace alloc] initWithHost:@"a.com" port:80 protocol:@"http" realm:@"r" authenticationMethod:NSURLAuthenticationMethodHTTPBasic];
    SAME([storage defaultCredentialForProtectionSpace:space], nil);
    // QUIRK: the credential becomes the space's default if there is none, and one that isn't to be kept isn't stored.
    [storage setCredential:[NSURLCredential credentialWithUser:@"x" password:@"p" persistence:NSURLCredentialPersistenceNone] forProtectionSpace:space];
    SAME([storage credentialsForProtectionSpace:space], nil);
    NSURLCredential *credential = [NSURLCredential credentialWithUser:@"u" password:@"p" persistence:NSURLCredentialPersistenceForSession];
    [storage setCredential:credential forProtectionSpace:space];
    SAME([storage defaultCredentialForProtectionSpace:space], credential);
    [storage removeCredential:credential forProtectionSpace:space];
    SAME([storage defaultCredentialForProtectionSpace:space], nil);
    SAME(Copy(space), space);
}
static void TestCache(void) {
    NSURLCache *cache = [[NSURLCache alloc] initWithMemoryCapacity:100000 diskCapacity:0 directoryURL:nil];
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:@"http://a.com/b"]];
    NSURLResponse *response = [[NSHTTPURLResponse alloc] initWithURL:request.URL statusCode:200 HTTPVersion:@"HTTP/1.1" headerFields:@{}];
    [cache storeCachedResponse:[[NSCachedURLResponse alloc] initWithResponse:response data:Bytes(@"abc")] forRequest:request];
    CHECK(cache.currentMemoryUsage == 3);
    SAME([cache cachedResponseForRequest:request].data, Bytes(@"abc"));
    [cache removeAllCachedResponses];
    SAME([cache cachedResponseForRequest:request], nil);
}
static void TestConfiguration(void) {
    // QUIRK: these are the settings of a new configuration.
    NSURLSessionConfiguration *configuration = NSURLSessionConfiguration.defaultSessionConfiguration;
    CHECK(configuration.timeoutIntervalForRequest == 60 && configuration.timeoutIntervalForResource == 604800 && configuration.HTTPMaximumConnectionsPerHost == 6);
    CHECK(configuration.allowsCellularAccess && configuration.HTTPShouldSetCookies && !configuration.HTTPShouldUsePipelining && !configuration.waitsForConnectivity && !configuration.discretionary);
    CHECK(configuration.TLSMinimumSupportedProtocol == kTLSProtocol12 && configuration.TLSMaximumSupportedProtocol == 0);
    CHECK(configuration.TLSMinimumSupportedProtocolVersion == tls_protocol_version_TLSv12 && configuration.TLSMaximumSupportedProtocolVersion == tls_protocol_version_TLSv13);
    CHECK(configuration.HTTPCookieAcceptPolicy == NSHTTPCookieAcceptPolicyOnlyFromMainDocumentDomain && configuration.HTTPAdditionalHeaders == nil && configuration.identifier == nil);
    CHECK(configuration.HTTPCookieStorage == NSHTTPCookieStorage.sharedHTTPCookieStorage && configuration.URLCache == NSURLCache.sharedURLCache);
    CHECK(NSURLSessionConfiguration.ephemeralSessionConfiguration.HTTPCookieStorage != NSHTTPCookieStorage.sharedHTTPCookieStorage);
    SAME([NSURLSessionConfiguration backgroundSessionConfigurationWithIdentifier:@"id"].identifier, @"id");
}

// MARK: - Loads

static void TestLoads(void) {
    Listener *listener = [Listener new];
    NSURLSession *session = Session(listener);
    NSURLSessionTask *task = [session dataTaskWithURL:At(@"/plain")];
    // QUIRK: the delegate is told at once.
    SAME(listener.log, @"create");
    CHECK(task.state == NSURLSessionTaskStateSuspended && task.taskIdentifier == 1 && task.priority == NSURLSessionTaskPriorityDefault);
    // QUIRK: of the progress, 95 parts are for receiving and 5 for sending.
    CHECK(task.progress.totalUnitCount == 100 && [task.progress.description containsString:@"(portion: 95)"] && [task.progress.description containsString:@"(portion: 5)"]);
    Listener *own = [Listener new];
    task.delegate = own;
    [task resume];
    WAIT(own.isDone);
    SAME(own.log, @"response data cache metrics complete");
    SAME(Text(own.data), @"hello");
    CHECK(own.error == nil && task.state == NSURLSessionTaskStateCompleted && task.countOfBytesReceived == 5 && own.metrics.transactionMetrics.count == 1);
    // QUIRK: a task lets go of its delegate at the end.
    Pause(0.1);
    SAME(task.delegate, nil);
    [session finishTasksAndInvalidate];
    WAIT(listener.isInvalid);
    @try { [session dataTaskWithURL:At(@"/plain")]; CHECK(NO); } @catch (NSException *exception) { SAME(exception.name, NSGenericException); }

    CHECK(Get(@"/chunk").response.expectedContentLength == -1);
    SAME(Text(Get(@"/chunk").data), @"onetwo");
    // QUIRK: a URL with no host is the machine's own.
    NSURLRequest *local = [NSURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"http://:%d/plain", port]]];
    SAME(Text(Run([Listener new], local).data), @"hello");
    SAME(Get(@"/sniff").response.MIMEType, @"text/html");
    CHECK([(NSHTTPURLResponse *)Get(@"/404").response statusCode] == 404);

    NSMutableURLRequest *request = Request(@"POST", @"/echo", @"abc");
    [request setValue:@"1" forHTTPHeaderField:@"X-Q"];
    listener = Run([Listener new], request);
    SAME(Text(listener.data), @"POST abc q=1 a=*/* c=(null)");
    CHECK([listener.events containsObject:@"sent3"]);
}
static void TestRedirects(void) {
    SAME(Text(Run([Listener new], Request(@"POST", @"/301", @"abc")).data), @"GET  q=(null) a=*/* c=(null)");
    SAME(Text(Run([Listener new], Request(@"POST", @"/307", @"abc")).data), @"POST abc q=(null) a=*/* c=(null)");
    Listener *listener = [Listener new];
    listener.refusesRedirects = YES;
    Run(listener, Request(@"GET", @"/301", nil));
    CHECK([(NSHTTPURLResponse *)listener.response statusCode] == 301 && listener.error == nil);
    SAME(Text(listener.data), @"moved");
}
static void TestDispositions(void) {
    Listener *listener = [Listener new];
    listener.disposition = NSURLSessionResponseCancel;
    CHECK(Run(listener, Request(@"GET", @"/plain", nil)).error.code == NSURLErrorCancelled);
    listener = [Listener new];
    listener.disposition = NSURLSessionResponseBecomeDownload;
    Run(listener, Request(@"GET", @"/plain", nil));
    // QUIRK: the task it was isn't told that it is over.
    SAME(listener.log, @"create response became wrote metrics file complete");
    SAME(Text(listener.data), @"hello");
}
static void Fails(Listener *listener, NSInteger code, NSString *text) {
    NSError *error = listener.error, *under = error.userInfo[NSUnderlyingErrorKey];
    SAME(error.domain, NSURLErrorDomain);
    if (error.code != code) { failures++; printf("error %ld instead of %ld\n", (long)error.code, (long)code); }
    SAME(error.localizedDescription, text);
    // QUIRK: under an error there is another with the same number, in CFNetwork's domain, but not when the program cancelled.
    if (code == NSURLErrorCancelled) SAME(under, nil);
    else { SAME(under.domain, @"kCFErrorDomainCFNetwork"); CHECK(under.code == code); }
    SAME([error.userInfo[NSURLErrorFailingURLErrorKey] absoluteString], error.userInfo[NSURLErrorFailingURLStringErrorKey]);
}
/// QUIRK: the words of the errors.
static void TestErrors(void) {
    Listener *(^get)(NSString *) = ^(NSString *url) { return (Listener *)Run([Listener new], [NSURLRequest requestWithURL:[NSURL URLWithString:url]]); };
    Listener *listener = get(@"foo:bar");
    Fails(listener, NSURLErrorUnsupportedURL, @"unsupported URL");
    // QUIRK: a load that made no requests has one all the same, with nothing filled in.
    CHECK(listener.metrics.transactionMetrics.count == 1 && listener.metrics.transactionMetrics[0].requestStartDate == nil && listener.metrics.transactionMetrics[0].response == nil);
    int unused;
    close(Listen(&unused));
    Fails(get([NSString stringWithFormat:@"http://127.0.0.1:%d/", unused]), NSURLErrorCannotConnectToHost, @"Could not connect to the server.");
    Fails(get(@"file:///nothing-is-here"), NSURLErrorFileDoesNotExist, @"The requested URL was not found on this server.");
    Fails(get(@"file:///usr"), NSURLErrorFileIsDirectory, @"file is directory");
    Fails(Get(@"/loop"), NSURLErrorHTTPTooManyRedirects, @"too many HTTP redirects");
    // QUIRK: a request that gets no answer is sent three times in all.
    Fails(Get(@"/empty"), NSURLErrorNetworkConnectionLost, @"The network connection was lost.");
    CHECK(Visits(@"/empty") == 3);
    // QUIRK: a GET with a body isn't sent.
    NSUInteger before = Visits(@"/echo");
    Fails(Run([Listener new], Request(@"GET", @"/echo", @"abc")), NSURLErrorDataLengthExceedsMaximum, @"resource exceeds maximum size");
    CHECK(Visits(@"/echo") == before);
    NSMutableURLRequest *request = Request(@"GET", @"/plain", nil);
    request.cachePolicy = NSURLRequestReturnCacheDataDontLoad;
    Fails(Run([Listener new], request), NSURLErrorResourceUnavailable, @"resource unavailable");
    request = Request(@"GET", @"/hang", nil);
    request.timeoutInterval = 0.5;
    Fails(Run([Listener new], request), NSURLErrorTimedOut, @"The request timed out.");

    // QUIRK: the configuration's time is for requests that have the usual one.
    NSURLSessionConfiguration *configuration = NSURLSessionConfiguration.ephemeralSessionConfiguration;
    configuration.timeoutIntervalForRequest = 0.5;
    listener = [Listener new];
    NSURLSession *session = [NSURLSession sessionWithConfiguration:configuration delegate:listener delegateQueue:NSOperationQueue.mainQueue];
    [[session dataTaskWithURL:At(@"/hang")] resume];
    WAIT(listener.isDone);
    Fails(listener, NSURLErrorTimedOut, @"The request timed out.");
    [session invalidateAndCancel];

    listener = [Listener new];
    session = Session(listener);
    NSURLSessionTask *task = [session dataTaskWithURL:At(@"/hang")];
    [task resume];
    [task cancel];
    CHECK(task.state == NSURLSessionTaskStateCanceling);
    WAIT(listener.isDone);
    Fails(listener, NSURLErrorCancelled, @"cancelled");
    [session invalidateAndCancel];
}
static void TestProtocols(void) {
    // QUIRK: a data URL that can't be read fails in CFNetwork's own domain.
    NSURLSession *session = Session([Listener new]);
    __block BOOL isDone = NO;
    [[session dataTaskWithURL:[NSURL URLWithString:@"data:nocomma"] completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        SAME(error.domain, @"kCFErrorDomainCFNetwork");
        CHECK(error.code == -10);
        isDone = YES;
    }] resume];
    WAIT(isDone);
    isDone = NO;
    [[session dataTaskWithURL:[NSURL URLWithString:@"data:text/html;charset=utf-8;base64,aGk="] completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        SAME(Text(data), @"hi");
        SAME(response.MIMEType, @"text/html");
        SAME(response.textEncodingName, @"utf-8");
        isDone = YES;
    }] resume];
    WAIT(isDone);

    // QUIRK: the built-in classes are asked last, whether the configuration lists them or not.
    NSURLSessionConfiguration *configuration = NSURLSessionConfiguration.ephemeralSessionConfiguration;
    configuration.protocolClasses = @[Mine.class];
    NSURLSession *mine = [NSURLSession sessionWithConfiguration:configuration];
    __block int done = 0;
    [[mine dataTaskWithURL:[NSURL URLWithString:@"http://mine/"] completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { SAME(Text(data), @"abc"); SAME(response.MIMEType, @"a/b"); done++; }] resume];
    [[mine dataTaskWithURL:[NSURL URLWithString:@"zz://a/fail"] completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { SAME(error.domain, @"mine"); done++; }] resume];
    [[mine dataTaskWithURL:At(@"/plain") completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { SAME(Text(data), @"hello"); done++; }] resume];
    WAIT(done == 3);

    // QUIRK: the classes a program registers are asked only by the shared session and by NSURLConnection.
    CHECK(![NSURLProtocol registerClass:NSString.class] && [NSURLProtocol registerClass:Mine.class]);
    NSURL *url = [NSURL URLWithString:@"zz:a"];
    done = 0;
    [[session dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { CHECK(error.code == NSURLErrorUnsupportedURL); done++; }] resume];
    [[NSURLSession.sharedSession dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { SAME(Text(data), @"abc"); done++; }] resume];
    WAIT(done == 2);
    SAME(Text([NSURLConnection sendSynchronousRequest:[NSURLRequest requestWithURL:url] returningResponse:NULL error:NULL]), @"abc");
    [NSURLProtocol unregisterClass:Mine.class];
}
static void TestStorages(void) {
    Listener *listener = [Listener new];
    NSURLSession *session = Session(listener);
    NSString *(^get)(NSString *) = ^NSString *(NSString *path) {
        listener.isDone = NO;
        listener.data = [NSMutableData data];
        [[session dataTaskWithURL:At(path)] resume];
        WAIT(listener.isDone);
        return Text(listener.data);
    };
    get(@"/cookie");
    SAME(get(@"/echo"), @"GET  q=(null) a=*/* c=a=b");
    SAME(get(@"/fresh"), @"fresh");
    SAME(get(@"/fresh"), @"fresh");
    CHECK(Visits(@"/fresh") == 1 && listener.metrics.transactionMetrics[0].resourceFetchType == NSURLSessionTaskMetricsResourceFetchTypeLocalCache);
    SAME(get(@"/etag"), @"tagged");
    SAME(get(@"/etag"), @"tagged");
    CHECK(Visits(@"/etag") == 2 && [(NSHTTPURLResponse *)listener.response statusCode] == 200);
    [session invalidateAndCancel];
}
static void TestPasswords(void) {
    Keeper *keeper = [Keeper new];
    keeper.credential = ^(NSURLAuthenticationChallenge *challenge) {
        return [NSURLCredential credentialWithUser:@"u" password:challenge.previousFailureCount ? @"p" : @"wrong" persistence:NSURLCredentialPersistenceForSession];
    };
    Run(keeper, Request(@"GET", @"/basic", nil));
    SAME(Text(keeper.data), @"in");
    CHECK([keeper.log containsString:@"challenge0 challenge1 response"]);
    keeper = [Keeper new];
    keeper.credential = ^NSURLCredential *(NSURLAuthenticationChallenge *challenge) { return nil; };
    Run(keeper, Request(@"GET", @"/basic", nil));
    SAME(Text(keeper.data), @"no");
    CHECK([(NSHTTPURLResponse *)keeper.response statusCode] == 401 && keeper.error == nil);
    // QUIRK: without the task's method, a server's question for a password gets the default handling.
    Doorman *doorman = Run([Doorman new], Request(@"GET", @"/basic", nil));
    CHECK(![doorman.events containsObject:@"session-challenge"] && [(NSHTTPURLResponse *)doorman.response statusCode] == 401);
}
static void TestHandlers(void) {
    Listener *listener = [Listener new];
    NSURLSession *session = Session(listener);
    __block BOOL isDone = NO;
    [[session dataTaskWithURL:At(@"/plain") completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { SAME(Text(data), @"hello"); CHECK(NSThread.isMainThread); isDone = YES; }] resume];
    WAIT(isDone);
    SAME(listener.log, @"create metrics");
    // QUIRK: a failure gives neither the data nor the response.
    isDone = NO;
    [[session dataTaskWithURL:At(@"/loop") completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { CHECK(data == nil && response == nil && error); isDone = YES; }] resume];
    WAIT(isDone);
    // QUIRK: a file that isn't there is an empty body.
    isDone = NO;
    [[session uploadTaskWithRequest:Request(@"PUT", @"/echo", nil) fromFile:[NSURL fileURLWithPath:@"/nothing-is-here"] completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { SAME(Text(data), @"PUT  q=(null) a=*/* c=(null)"); isDone = YES; }] resume];
    WAIT(isDone);
    isDone = NO;
    [[session uploadTaskWithRequest:Request(@"PUT", @"/echo", nil) fromData:Bytes(@"up") completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) { SAME(Text(data), @"PUT up q=(null) a=*/* c=(null)"); isDone = YES; }] resume];
    WAIT(isDone);
    listener.isDone = NO;
    listener.data = [NSMutableData data];
    [[session uploadTaskWithStreamedRequest:Request(@"POST", @"/echo", nil)] resume];
    WAIT(listener.isDone);
    SAME(Text(listener.data), @"POST streamed q=(null) a=*/* c=(null)");
    [session invalidateAndCancel];
}
static void TestDownloads(void) {
    Listener *listener = [Listener new];
    NSURLSession *session = Session(listener);
    NSURLSessionDownloadTask *task = [session downloadTaskWithURL:At(@"/big")];
    [task resume];
    WAIT([listener.events containsObject:@"wrote"]);
    __block NSData *resume;
    [task cancelByProducingResumeData:^(NSData *data) { resume = data; }];
    WAIT(resume && listener.isDone);
    CHECK(listener.error.code == NSURLErrorCancelled && listener.error.userInfo[NSURLSessionDownloadTaskResumeData] != nil);
    listener.isDone = NO;
    [[session downloadTaskWithResumeData:resume] resume];
    WAIT(listener.isDone);
    CHECK(listener.error == nil && listener.data.length == 300000 && listener.resumedAt > 0 && [listener.events containsObject:@"resumed"]);
    [session invalidateAndCancel];
}
static void TestWebSockets(void) {
    Listener *listener = [Listener new];
    NSURLSession *session = Session(listener);
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"ws://127.0.0.1:%d/ws", port]];
    NSURLSessionWebSocketTask *task = [session webSocketTaskWithURL:url protocols:@[@"p1", @"p2"]];
    // QUIRK: messages can be a megabyte long unless the program says more.
    CHECK(task.maximumMessageSize == 1048576 && task.closeCode == NSURLSessionWebSocketCloseCodeInvalid);
    [task resume];
    __block NSURLSessionWebSocketMessage *message;
    [task sendMessage:[[NSURLSessionWebSocketMessage alloc] initWithString:@"héy"] completionHandler:^(NSError *error) { CHECK(error == nil); }];
    [task receiveMessageWithCompletionHandler:^(NSURLSessionWebSocketMessage *received, NSError *error) { message = received; }];
    WAIT(message != nil);
    SAME(message.string, @"héy");
    CHECK([listener.events containsObject:@"open-p2"]);
    __block BOOL isDone = NO;
    [task sendPingWithPongReceiveHandler:^(NSError *error) { CHECK(error == nil); isDone = YES; }];
    WAIT(isDone);
    __block NSError *failure;
    [task receiveMessageWithCompletionHandler:^(NSURLSessionWebSocketMessage *received, NSError *error) { failure = error; }];
    [task sendMessage:[[NSURLSessionWebSocketMessage alloc] initWithString:@"bye"] completionHandler:^(NSError *error) {}];
    WAIT(listener.isDone && failure);
    SAME(failure.domain, NSPOSIXErrorDomain);
    CHECK(failure.code == ENOTCONN && listener.error == nil && task.closeCode == 4001);
    CHECK([listener.log containsString:@"close-4001-why complete"]);
    SAME(Text(task.closeReason), @"why");
    [session invalidateAndCancel];
}
static void TestStreams(void) {
    Listener *listener = [Listener new];
    NSURLSession *session = Session(listener);
    NSURLSessionStreamTask *task = [session streamTaskWithHostName:@"127.0.0.1" port:port];
    // QUIRK: the request's URL is https with the host and port, encrypted or not.
    SAME(task.originalRequest.URL.absoluteString, ([NSString stringWithFormat:@"https://127.0.0.1:%d", port]));
    [task resume];
    [task writeData:Bytes(@"GET /plain HTTP/1.1\r\n\r\n") timeout:5 completionHandler:^(NSError *error) { CHECK(error == nil); }];
    __block NSString *read;
    [task readDataOfMinLength:12 maxLength:12 timeout:5 completionHandler:^(NSData *data, BOOL atEnd, NSError *error) { read = Text(data); }];
    WAIT(read != nil);
    SAME(read, @"HTTP/1.1 200");
    [task cancel];
    WAIT(listener.isDone);
    // QUIRK: a stream fails with the system's own error.
    int unused;
    close(Listen(&unused));
    listener.isDone = NO;
    [[session streamTaskWithHostName:@"127.0.0.1" port:unused] resume];
    WAIT(listener.isDone);
    SAME(listener.error.domain, NSPOSIXErrorDomain);
    CHECK(listener.error.code == ECONNREFUSED);
    task = [session streamTaskWithHostName:@"127.0.0.1" port:port];
    [task resume];
    [task captureStreams];
    WAIT([listener.events containsObject:@"streams"]);
    [session invalidateAndCancel];
}

// MARK: - NSURLConnection

@interface Watcher : NSObject <NSURLConnectionDataDelegate>
@property NSMutableArray<NSString *> *events;
@property NSError *error;
@property BOOL isDone, refusesChallenges;
@end
@implementation Watcher
- (NSURLRequest *)connection:(NSURLConnection *)connection willSendRequest:(NSURLRequest *)request redirectResponse:(NSURLResponse *)response { [_events addObject:response ? @"redirect" : @"send"]; return request; }
- (void)connection:(NSURLConnection *)connection willSendRequestForAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge { [_events addObject:@"challenge"]; [challenge.sender cancelAuthenticationChallenge:challenge]; }
- (void)connection:(NSURLConnection *)connection didReceiveResponse:(NSURLResponse *)response { [_events addObject:@"response"]; }
- (void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data { [_events addObject:@"data"]; }
- (void)connectionDidFinishLoading:(NSURLConnection *)connection { [_events addObject:@"finish"]; _isDone = YES; }
- (void)connection:(NSURLConnection *)connection didFailWithError:(NSError *)error { _error = error; _isDone = YES; }
@end
static Watcher *Watch(NSString *path) {
    Watcher *watcher = [Watcher new];
    watcher.events = [NSMutableArray array];
    NSURLConnection *connection = [NSURLConnection connectionWithRequest:[NSURLRequest requestWithURL:At(path) cachePolicy:NSURLRequestReloadIgnoringCacheData timeoutInterval:10] delegate:watcher];
    WAIT(watcher.isDone);
    [connection cancel];
    return watcher;
}
static void TestConnections(void) {
    // QUIRK: the delegate is asked about the first request too, with no response.
    SAME(Watch(@"/plain").events, @[@"send", @"response", @"data", @"finish"]);
    SAME([Watch(@"/301").events subarrayWithRange:NSMakeRange(0, 3)], @[@"send", @"redirect", @"response"]);
    // QUIRK: here a cancelled challenge has an error of its own.
    CHECK(Watch(@"/basic").error.code == NSURLErrorUserCancelledAuthentication);
    // QUIRK: a refusal for want of a password is an error here, which comes with the page but no response.
    NSURLResponse *response;
    NSError *error;
    SAME(Text([NSURLConnection sendSynchronousRequest:[NSURLRequest requestWithURL:At(@"/basic")] returningResponse:&response error:&error]), @"no");
    CHECK(response == nil && error.code == NSURLErrorUserCancelledAuthentication);
    // QUIRK: an error from before is left as it is.
    NSError *before = error;
    SAME(Text([NSURLConnection sendSynchronousRequest:[NSURLRequest requestWithURL:At(@"/404")] returningResponse:&response error:&error]), @"none");
    CHECK(error == before && [(NSHTTPURLResponse *)response statusCode] == 404);
    // QUIRK: ftp counts too.
    for (NSString *url in @[@"http://a", @"https://a", @"ftp://a", @"file:///a", @"data:,", @"about:blank"]) CHECK([NSURLConnection canHandleRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:url]]]);
    CHECK(![NSURLConnection canHandleRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:@"zz:a"]]]);
}

// MARK: - Hosts

#if TARGET_OS_OSX
/// The addresses of a name in the order that the system's resolver gives them, which differs between machines.
static NSArray<NSString *> *ResolvedAddresses(const char *name) {
    NSMutableArray *addresses = [NSMutableArray array];
    struct addrinfo wanted = {.ai_socktype = SOCK_STREAM}, *found = NULL;
    if (getaddrinfo(name, NULL, &wanted, &found) != 0) return addresses;
    for (struct addrinfo *next = found; next; next = next->ai_next) {
        char text[NI_MAXHOST];
        if (getnameinfo(next->ai_addr, next->ai_addrlen, text, sizeof text, NULL, 0, NI_NUMERICHOST) == 0) [addresses addObject:@(text)];
    }
    freeaddrinfo(found);
    return addresses;
}

static void TestHosts(void) {
    NSHost *host = [NSHost hostWithName:@"localhost"], *address = [NSHost hostWithAddress:@"127.0.0.1"];
    SAME(host.name, @"localhost");
    SAME(host.names, @[@"localhost"]);
    // Both, in the resolver's order: Apple's gives them in that order too, on macOS 27.0.
    SAME([NSSet setWithArray:host.addresses], ([NSSet setWithArray:@[@"127.0.0.1", @"::1"]]));
    SAME(host.addresses, ResolvedAddresses("localhost"));
    SAME(host.address, host.addresses.firstObject);
    SAME(host.localizedName, nil);
    SAME(address.name, @"localhost");
    SAME(address.addresses, @[@"127.0.0.1"]);
    CHECK([host isEqualToHost:address] && ![host isEqual:address]);
    // A host that is asked for by an address has it as a name, after the name that it has.
    SAME([NSHost hostWithName:@"127.0.0.1"].names, @[@"localhost", @"127.0.0.1"]);
    for (NSHost *none in @[[NSHost hostWithAddress:@"nonsense"], [NSHost hostWithName:nil], [NSHost hostWithName:@""]]) {
        SAME(none.name, nil);
        SAME(none.names, @[]);
        SAME(none.address, nil);
        SAME(none.addresses, @[]);
        CHECK([none isEqualToHost:none] && ![none isEqualToHost:[NSHost hostWithAddress:@"nonsense"]]);
    }
    NSHost *current = NSHost.currentHost;
    CHECK(current.name.length && current.localizedName.length && [current.addresses containsObject:@"127.0.0.1"]);
    SAME(current.address, current.addresses.firstObject);
    CHECK([current isEqualToHost:host]);
    [NSHost setHostCacheEnabled:YES];
    CHECK(!NSHost.isHostCacheEnabled);
}
#endif

// MARK: - Bonjour

/// Writes down what a service or a browser tells its delegate.
@interface ServiceListener : NSObject <NSNetServiceDelegate, NSNetServiceBrowserDelegate> {
@public
    NSMutableArray<NSString *> *heard;
    NSNetService *service;
    NSInputStream *input;
    NSOutputStream *output;
}
@end
@implementation ServiceListener
- (instancetype)init { if ((self = [super init])) heard = [NSMutableArray array]; return self; }
- (void)hear:(NSString *)format, ... {
    va_list arguments;
    va_start(arguments, format);
    [heard addObject:[[NSString alloc] initWithFormat:format arguments:arguments]];
    va_end(arguments);
    CHECK(NSThread.isMainThread);
}
static NSString *Codes(NSDictionary *error) { return [NSString stringWithFormat:@"%@ %@", error[NSNetServicesErrorCode], error[NSNetServicesErrorDomain]]; }
- (void)netServiceWillPublish:(NSNetService *)sender { [self hear:@"will publish"]; }
- (void)netServiceDidPublish:(NSNetService *)sender { [self hear:@"published %@ %@", sender.name, sender.domain]; }
- (void)netService:(NSNetService *)sender didNotPublish:(NSDictionary *)error { [self hear:@"not published %@", Codes(error)]; }
- (void)netServiceWillResolve:(NSNetService *)sender { [self hear:@"will resolve"]; }
- (void)netServiceDidResolveAddress:(NSNetService *)sender { if (![heard.lastObject isEqual:@"resolved"]) [self hear:@"resolved"]; }
- (void)netService:(NSNetService *)sender didNotResolve:(NSDictionary *)error { [self hear:@"not resolved %@", Codes(error)]; }
- (void)netServiceDidStop:(NSNetService *)sender { [self hear:@"stopped"]; }
- (void)netService:(NSNetService *)sender didUpdateTXTRecordData:(NSData *)data { [self hear:@"text %@", [Text(data) substringFromIndex:1]]; }
- (void)netService:(NSNetService *)sender didAcceptConnectionWithInputStream:(NSInputStream *)newInput outputStream:(NSOutputStream *)newOutput {
    input = newInput;
    output = newOutput;
    [self hear:@"accepted"];
}
- (void)netServiceBrowserWillSearch:(NSNetServiceBrowser *)browser { [self hear:@"will search"]; }
- (void)netServiceBrowserDidStopSearch:(NSNetServiceBrowser *)browser { [self hear:@"search stopped"]; }
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didNotSearch:(NSDictionary *)error { [self hear:@"not searched %@", Codes(error)]; }
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didFindDomain:(NSString *)domain moreComing:(BOOL)hasMore { [self hear:@"domain %@ %d", domain, hasMore]; }
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didRemoveDomain:(NSString *)domain moreComing:(BOOL)hasMore { [self hear:@"no domain %@ %d", domain, hasMore]; }
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didFindService:(NSNetService *)found moreComing:(BOOL)hasMore { service = found; [self hear:@"found %@ %@ %@ %d", found.name, found.type, found.domain, hasMore]; }
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didRemoveService:(NSNetService *)gone moreComing:(BOOL)hasMore { [self hear:@"lost %@ %d", gone.name, hasMore]; }
@end

/// Waits for what the delegate is to hear by now, and forgets it.
#define HEARD(listener, ...) do { NSArray *lines = (__VA_ARGS__); Wait(^BOOL{ return listener->heard.count >= lines.count; }); Pause(0.05); SAME([listener->heard copy], lines); [listener->heard removeAllObjects]; } while (0)
/// Hears it now, before the run loop runs.
#define HEARD_NOW(listener, ...) do { SAME([listener->heard copy], __VA_ARGS__); [listener->heard removeAllObjects]; } while (0)
/// The last request of a kind to the daemon.
static NSString *Asked(NSString *kind) {
    @synchronized (MockLog) { return [MockLog filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"SELF BEGINSWITH %@", kind]].lastObject; }
}
static NSNetService *Service(int servicePort, ServiceListener *listener) {
    NSNetService *service = servicePort < 0 ? [[NSNetService alloc] initWithDomain:@"" type:@"_x._tcp" name:@"n"] : [[NSNetService alloc] initWithDomain:@"" type:@"_x._tcp" name:@"n" port:servicePort];
    service.delegate = listener;
    return service;
}

static void TestServiceTexts(void) {
    NSNull *none = NSNull.null;
    SAME([NSNetService dataFromTXTRecordDictionary:@{@"a": Bytes(@"1")}], Bytes(@"\3a=1"));
    SAME([NSNetService dataFromTXTRecordDictionary:@{@"a": NSData.data}], Bytes(@"\1a"));
    SAME([NSNetService dataFromTXTRecordDictionary:(NSDictionary *)@{@"a": none}], Bytes(@"\1a"));
    SAME([NSNetService dataFromTXTRecordDictionary:(NSDictionary *)@{@"a": @"x"}], Bytes(@"\3a=x"));
    for (NSDictionary *bad in @[@{}, @{@"a=b": NSData.data}, @{@"": NSData.data}, @{@1: NSData.data}, @{@"a": @5}, @{@"a": Bytes(@"1"), @"b": [NSMutableData dataWithLength:300]}])
        SAME([NSNetService dataFromTXTRecordDictionary:bad], nil);
    SAME([[NSNetService dataFromTXTRecordDictionary:@{@"a": [NSMutableData dataWithLength:252]}] length] == 255 ? @1 : @0, @1);
    SAME([NSNetService dictionaryFromTXTRecordData:Bytes(@"\3a=1\1b\2c=")], (@{@"a": Bytes(@"1"), @"b": none, @"c": NSData.data}));
    SAME([NSNetService dictionaryFromTXTRecordData:Bytes(@"\3a=1\3A=2")], @{@"a": Bytes(@"1")});
    SAME([NSNetService dictionaryFromTXTRecordData:Bytes(@"\3a=1\7b=")], @{});
    SAME([NSNetService dictionaryFromTXTRecordData:NSData.data], nil);
}

static void TestServices(void) {
    ServiceListener *listener = [ServiceListener new];
    NSNetService *service = Service(80, listener);
    SAME(service.addresses, @[]);
    SAME(service.TXTRecordData, NSData.data);
    SAME(service.hostName, nil);
    CHECK([service isEqual:Service(-1, nil)] && Service(-1, nil).port == -1);
    CHECK(![service isEqual:[[NSNetService alloc] initWithDomain:@"" type:@"_x._tcp." name:@"n"]]);
    SAME([NSNetService new], nil);

    // Publishing. The name is kept unless it may be changed.
    MockAnswers[@"port"] = @1;
    CHECK([service setTXTRecordData:Bytes(@"\3a=1")]);
    [service publish];
    HEARD_NOW(listener, @[@"will publish"]);
    HEARD(listener, @[@"published n local."]);
    SAME(Asked(@"register"), @"register 8 n _x._tcp 80 \3a=1");
    CHECK([service setTXTRecordData:Bytes(@"\3a=2")]);
    WAIT([Asked(@"update") isEqual:@"update \3a=2"]);
    [service resolveWithTimeout:1];
    HEARD(listener, @[@"not resolved -72003 10"]);
    [service stop];
    HEARD_NOW(listener, @[@"stopped"]);
    MockAnswers[@"suffix"] = @" (2)";
    [service publishWithOptions:0];
    HEARD(listener, @[@"will publish", @"published n (2) local."]);
    CHECK([Asked(@"register") hasPrefix:@"register 0 "]);
    [service stop];
    [service stop];
    HEARD_NOW(listener, @[@"stopped", @"stopped"]);
    MockAnswers[@"suffix"] = nil;
    MockAnswers[@"register"] = @(kDNSServiceErr_NameConflict);
    [service publish];
    HEARD(listener, @[@"will publish", @"not published -72001 10"]);
    [service stop];
    MockAnswers[@"register"] = @-1;
    [(service = Service(80, listener)) publish];
    HEARD(listener, @[@"stopped", @"not published -72004 10"]);
    MockAnswers[@"register"] = nil;
    BOOL isRaised = NO;
    @try { [Service(-1, nil) publish]; } @catch (NSException *exception) { isRaised = [exception.name isEqual:NSInvalidArgumentException]; }
    CHECK(isRaised);

    // Accepting connections.
    service = Service(0, listener);
    [service publishWithOptions:NSNetServiceListenForConnections];
    HEARD(listener, @[@"will publish", @"published n local."]);
    CHECK(service.port > 0);
    int client = socket(AF_INET, SOCK_STREAM, 0);
    struct sockaddr_in address = {.sin_len = sizeof address, .sin_family = AF_INET, .sin_port = htons(service.port), .sin_addr.s_addr = htonl(INADDR_LOOPBACK)};
    CHECK(connect(client, (struct sockaddr *)&address, sizeof address) == 0);
    HEARD(listener, @[@"accepted"]);
    [listener->input open];
    [listener->output open];
    CHECK([listener->output write:(const uint8_t *)"hi" maxLength:2] == 2);
    char bytes[2] = "";
    CHECK(recv(client, bytes, 2, MSG_WAITALL) == 2 && memcmp(bytes, "hi", 2) == 0);
    close(client);
    [listener->input close];
    [listener->output close];
    [service stop];
    [listener->heard removeAllObjects];
    MockAnswers[@"port"] = nil;
}

/// Streams to a service that wasn't resolved.
static void TestStreamsToService(void) {
    MockAnswers[@"host"] = @"localhost.";
    MockAnswers[@"port"] = @(port);
    NSInputStream *input;
    NSOutputStream *output;
    CHECK([[[NSNetService alloc] initWithDomain:@"local." type:@"_x._tcp." name:@"n"] getInputStream:&input outputStream:&output]);
    for (NSStream *stream in @[input, output]) {
        [stream scheduleInRunLoop:NSRunLoop.mainRunLoop forMode:NSDefaultRunLoopMode];
        [stream open];
    }
    NSData *request = Bytes(@"GET /plain HTTP/1.1\r\nHost: localhost\r\n\r\n");
    WAIT(output.hasSpaceAvailable);
    CHECK([output write:request.bytes maxLength:request.length] == (NSInteger)request.length);
    WAIT(input.hasBytesAvailable);
    char bytes[8] = "";
    CHECK([input read:(uint8_t *)bytes maxLength:8] == 8 && memcmp(bytes, "HTTP/1.1", 8) == 0);
    [input close];
    [output close];
}

static void TestResolving(void) {
    ServiceListener *listener = [ServiceListener new];
    NSNetService *service = Service(-1, listener);
    [service resolveWithTimeout:0.6];
    HEARD_NOW(listener, @[@"will resolve"]);
    HEARD(listener, @[@"resolved"]);
    SAME(service.hostName, @"host.local.");
    CHECK(service.port == 8080);
    SAME(service.TXTRecordData, Bytes(@"\3a=1"));
    CHECK(service.addresses.count == 2);
    struct sockaddr_in four;
    struct sockaddr_in6 six;
    [service.addresses[0] getBytes:&four length:sizeof four];
    [service.addresses[1] getBytes:&six length:sizeof six];
    CHECK(four.sin_family == AF_INET && four.sin_port == htons(8080) && four.sin_addr.s_addr == inet_addr("192.0.2.1"));
    CHECK(six.sin6_family == AF_INET6 && six.sin6_port == htons(8080) && six.sin6_scope_id == 5);
    // It goes on until its time is over, and then stops.
    HEARD(listener, @[@"stopped"]);

    MockAnswers[@"resolve"] = @1;
    [(service = Service(-1, listener)) resolveWithTimeout:0.2];
    HEARD(listener, @[@"will resolve", @"not resolved -72007 10"]);
    MockAnswers[@"resolve"] = @-1;
    [service resolveWithTimeout:1];
    HEARD(listener, @[@"not resolved -72004 10"]);
    MockAnswers[@"resolve"] = nil;

    // Changes of the TXT record.
    MockAnswers[@"text"] = @[Bytes(@"\3a=7"), Bytes(@"\3a=8")];
    [(service = Service(-1, listener)) startMonitoring];
    HEARD(listener, @[@"text a=7", @"text a=8"]);
    SAME(service.TXTRecordData, Bytes(@"\3a=8"));
    [service stopMonitoring];
    HEARD(listener, @[]);

    // The system's own streams don't use the functions that MockSystem.m replaces, and would ask the network.
    if (![@(class_getImageName(NSNetService.class)) hasPrefix:@"/System/"]) TestStreamsToService();
    [MockAnswers removeAllObjects];
}

static void TestBrowsers(void) {
    ServiceListener *listener = [ServiceListener new];
    NSNetServiceBrowser *browser = [NSNetServiceBrowser new];
    browser.delegate = listener;
    // Each interface has its own answer, and nothing is told while more is coming.
    const DNSServiceFlags add = kDNSServiceFlagsAdd, more = kDNSServiceFlagsMoreComing;
    MockAnswers[@"found"] = @[@[@(add | more), @4, @"one"], @[@(add | more), @5, @"one"], @[@(add), @4, @"two"], @[@0, @4, @"one"], @[@0, @5, @"one"], @[@0, @4, @"never"]];
    [browser searchForServicesOfType:@"_x._tcp" inDomain:@""];
    HEARD_NOW(listener, @[@"will search"]);
    HEARD(listener, @[@"found one _x._tcp local. 1", @"found two _x._tcp local. 0", @"lost one 0"]);
    CHECK(listener->service.port == -1);
    SAME(Asked(@"browse"), @"browse 0 _x._tcp ");
    [browser searchForServicesOfType:@"_y._tcp" inDomain:@""];
    HEARD_NOW(listener, @[@"not searched -72003 10"]);
    [browser stop];
    HEARD_NOW(listener, @[]);
    HEARD(listener, @[@"search stopped"]);
    [browser stop];
    HEARD(listener, @[]);

    // What was found can be resolved.
    listener->service.delegate = listener;
    [listener->service resolveWithTimeout:5];
    HEARD(listener, @[@"will resolve", @"resolved"]);
    [listener->service stop];
    HEARD_NOW(listener, @[@"stopped"]);
    SAME(Asked(@"resolve"), @"resolve two _x._tcp local.");

    MockAnswers[@"browse"] = @(kDNSServiceErr_Unknown);
    [browser searchForServicesOfType:@"_x._tcp" inDomain:@"local."];
    HEARD(listener, @[@"will search", @"not searched -72000 10"]);
    MockAnswers[@"browse"] = @-1;
    browser = [NSNetServiceBrowser new];
    browser.delegate = listener;
    [browser searchForServicesOfType:@"_x._tcp" inDomain:@"local."];
    HEARD_NOW(listener, @[@"not searched -72004 10"]);
    MockAnswers[@"browse"] = nil;

    MockAnswers[@"domains"] = @[@[@(add | kDNSServiceFlagsDefault), @"local."], @[@(add), @"example.com."], @[@0, @"example.com."]];
    [browser searchForBrowsableDomains];
    HEARD(listener, @[@"will search", @"domain local. 0", @"domain example.com. 0", @"no domain example.com. 0"]);
    SAME(Asked(@"domains"), @"domains 40");
    [browser stop];
    HEARD(listener, @[@"search stopped"]);
    [browser searchForRegistrationDomains];
    SAME(Asked(@"domains"), @"domains 80");
    [browser stop];
    HEARD(listener, @[@"will search", @"search stopped"]);
    [MockAnswers removeAllObjects];
}

// MARK: - The C interface

/// An object that a function returned with a reference.
#define TAKE(...) CFBridgingRelease(__VA_ARGS__)
/// Fields come in no particular order, so that a message's lines are compared sorted.
static NSString *Lines(CFHTTPMessageRef message) {
    NSString *whole = Text(TAKE(CFHTTPMessageCopySerializedMessage(message)));
    NSRange end = [whole rangeOfString:@"\r\n\r\n"];
    if (!end.length) return whole;
    NSArray<NSString *> *lines = [[whole substringToIndex:end.location] componentsSeparatedByString:@"\r\n"];
    NSArray *fields = [[lines subarrayWithRange:NSMakeRange(1, lines.count - 1)] sortedArrayUsingSelector:@selector(compare:)];
    return [[@[lines[0]] arrayByAddingObjectsFromArray:fields] componentsJoinedByString:@"|"];
}
static CFHTTPMessageRef MakeRequest(CFStringRef method, NSURL *url) { return (CFHTTPMessageRef)CFAutorelease(CFHTTPMessageCreateRequest(NULL, method, (__bridge CFURLRef)url, kCFHTTPVersion1_1)); }
static CFHTTPMessageRef ReadMessage(BOOL isRequest, NSString *text) {
    CFHTTPMessageRef message = CFHTTPMessageCreateEmpty(NULL, isRequest);
    CHECK(CFHTTPMessageAppendBytes(message, Bytes(text).bytes, (CFIndex)text.length));
    return (CFHTTPMessageRef)CFAutorelease(message);
}
#define SET(message, name, value) CFHTTPMessageSetHeaderFieldValue(message, CFSTR(name), CFSTR(value))

static void TestMessages(void) {
    CFHTTPMessageRef request = MakeRequest(CFSTR("GET"), [NSURL URLWithString:@"http://user:pw@example.com:81/a%20b/c?d=e#f"]);
    CHECK(CFGetTypeID(request) == CFHTTPMessageGetTypeID() && CFHTTPMessageIsRequest(request));
    SAME(TAKE(CFCopyTypeIDDescription(CFHTTPMessageGetTypeID())), @"CFHTTPMessage");
    SET(request, "x-One", "1");
    SET(request, "content-type", "a");
    SET(request, "X-ONE", "2");
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(request, CFSTR("x-one"))), @"2");
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(request, CFSTR("none"))), nil);
    SAME(TAKE(CFHTTPMessageCopyAllHeaderFields(request)), (@{@"X-ONE": @"2", @"Content-Type": @"a"}));
    SAME(Lines(request), @"GET /a%20b/c?d=e HTTP/1.1|Content-Type: a|X-ONE: 2");
    SAME(TAKE(CFHTTPMessageCopyBody(request)), nil);
    CFHTTPMessageSetBody(request, (__bridge CFDataRef)Bytes(@"body"));
    CFHTTPMessageRef copy = CFHTTPMessageCreateCopy(NULL, request);
    CFHTTPMessageSetHeaderFieldValue(copy, CFSTR("X-One"), NULL);
    SAME(TAKE(CFHTTPMessageCopyAllHeaderFields(copy)), @{@"Content-Type": @"a"});
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(request, CFSTR("X-One"))), @"2");
    SAME(TAKE(CFHTTPMessageCopyBody(copy)), Bytes(@"body"));
    CHECK(!CFEqual(request, copy));
    CFRelease(copy);
    SAME(TAKE(CFHTTPMessageCopyRequestMethod(request)), @"GET");
    SAME([TAKE(CFHTTPMessageCopyRequestURL(request)) absoluteString], @"http://user:pw@example.com:81/a%20b/c?d=e#f");
    SAME(TAKE(CFHTTPMessageCopyVersion(request)), (__bridge id)kCFHTTPVersion1_1);
    // A value can't begin another line.
    request = MakeRequest(CFSTR("PUT"), [NSURL URLWithString:@"x?y" relativeToURL:[NSURL URLWithString:@"http://h:8/a/b"]]);
    SET(request, "Z", "a\r\nB: c");
    SAME(Lines(request), @"PUT /a/x?y HTTP/1.1");
    SAME([TAKE(CFHTTPMessageCopyRequestURL(request)) absoluteString], @"http://h:8/a/x?y");

    struct { CFIndex status; CFStringRef reason; NSString *line; } responses[] = {
        {200, NULL, @"HTTP/1.1 200 OK"}, {404, NULL, @"HTTP/1.1 404 Not Found"}, {200, CFSTR("Fine"), @"HTTP/1.1 200 Fine"}, {99, NULL, @"HTTP/1.1 099 Continue"}, {1000, NULL, @"HTTP/1.1 000 Internal Server Error"}};
    for (int i = 0; i < 5; i++) {
        CFHTTPMessageRef response = CFHTTPMessageCreateResponse(NULL, responses[i].status, responses[i].reason, kCFHTTPVersion1_1);
        CHECK(!CFHTTPMessageIsRequest(response) && CFHTTPMessageGetResponseStatusCode(response) == responses[i].status);
        SAME(TAKE(CFHTTPMessageCopyResponseStatusLine(response)), responses[i].line);
        CFRelease(response);
    }

    CFHTTPMessageRef read = ReadMessage(NO, @"HTTP/1.1 404 Not  Found\r\nX: a\r\n b\r\nSet-Cookie: a=b\r\nSet-Cookie: c=d\r\n\r\nbo");
    CHECK(CFHTTPMessageIsHeaderComplete(read) && CFHTTPMessageGetResponseStatusCode(read) == 404);
    CHECK(CFHTTPMessageAppendBytes(read, (const UInt8 *)"dy", 2));
    SAME(TAKE(CFHTTPMessageCopyBody(read)), Bytes(@"body"));
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(read, CFSTR("set-cookie"))), @"a=b, c=d");
    CHECK(!CFHTTPMessageIsHeaderComplete(ReadMessage(NO, @"HTTP/1.1 200 O")));
    read = ReadMessage(NO, @"garbage\r\n\r\n");
    CHECK(CFHTTPMessageIsHeaderComplete(read));
    SAME(TAKE(CFHTTPMessageCopyVersion(read)), nil);
    SAME(TAKE(CFHTTPMessageCopyBody(read)), Bytes(@"garbage\r\n\r\n"));
    CFHTTPMessageRef empty = CFHTTPMessageCreateEmpty(NULL, false);
    SAME(TAKE(CFHTTPMessageCopySerializedMessage(empty)), Bytes(@"\r\n\r\n"));
    CFRelease(empty);
    read = ReadMessage(YES, @"GET /p?q HTTP/1.1\r\nHost: h.com:80\r\n\r\nxx");
    SAME([TAKE(CFHTTPMessageCopyRequestURL(read)) absoluteString], @"http://h.com:80/p?q");
    SAME(TAKE(CFHTTPMessageCopyBody(read)), Bytes(@"xx"));
    SAME([TAKE(CFHTTPMessageCopyRequestURL(ReadMessage(YES, @"GET / HTTP/1.1\r\n\r\n"))) absoluteString], @"fake://host/");

    request = MakeRequest(CFSTR("GET"), At(@"/"));
    CHECK(CFHTTPMessageAddAuthentication(request, NULL, CFSTR("Aladdin"), CFSTR("open sesame"), kCFHTTPAuthenticationSchemeBasic, false));
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(request, CFSTR("Authorization"))), @"Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==");
    CHECK(CFHTTPMessageAddAuthentication(request, NULL, CFSTR("a"), CFSTR("b"), kCFHTTPAuthenticationSchemeBasic, true));
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(request, CFSTR("Proxy-Authorization"))), @"Basic YTpi");
}

static void TestListings(void) {
    struct { const char *text; CFIndex length; NSDictionary *file; } lines[] = {
        {"-rwxr-xr-x   1 ftp  staff    1234 Jan  5  2020 a file.txt\r\nnext", 59,
            @{@"kCFFTPResourceName": @"a file.txt", @"kCFFTPResourceOwner": @"ftp", @"kCFFTPResourceGroup": @"staff", @"kCFFTPResourceLink": @"", @"kCFFTPResourceSize": @1234, @"kCFFTPResourceMode": @0755, @"kCFFTPResourceType": @8}},
        {"lrwxrwxrwx 1 o g 5 Mar 10 2001 link -> to/x\r\n", 45,
            @{@"kCFFTPResourceName": @"link", @"kCFFTPResourceOwner": @"o", @"kCFFTPResourceGroup": @"g", @"kCFFTPResourceLink": @"to/x", @"kCFFTPResourceSize": @5, @"kCFFTPResourceMode": @0777, @"kCFFTPResourceType": @10}},
        {"hello world\r\n", 13, @{@"kCFFTPResourceName": @"hello world"}},
        {"total 12\r\n", 10, nil}, {"no newline", 0, nil}};
    for (int i = 0; i < 5; i++) {
        CFDictionaryRef parsed = NULL;
        CHECK(CFFTPCreateParsedResourceListing(NULL, (const UInt8 *)lines[i].text, (CFIndex)strlen(lines[i].text), &parsed) == lines[i].length);
        NSMutableDictionary *file = [TAKE(parsed) mutableCopy];
        CHECK((file[(__bridge id)kCFFTPResourceModDate] != nil) == (lines[i].file.count > 1));
        [file removeObjectForKey:(__bridge id)kCFFTPResourceModDate];
        SAME(file, lines[i].file);
    }
}

typedef struct { int events[17]; CFStreamStatus status; CFStreamError error; NSString *domain; NSString *text; } Transfer;
static int streamEvents[17];
static void HeardStream(CFReadStreamRef stream, CFStreamEventType event, void *info) { streamEvents[event]++; }
/// Reads a stream to its end.
static Transfer ReadAll(CFReadStreamRef stream) {
    Transfer transfer = {0};
    NSMutableData *all = [NSMutableData data];
    CHECK(CFReadStreamGetStatus(stream) == kCFStreamStatusNotOpen);
    CHECK(CFReadStreamOpen(stream));
    UInt8 bytes[1000];
    for (CFIndex count; (count = CFReadStreamRead(stream, bytes, sizeof bytes)) > 0;) [all appendBytes:bytes length:(NSUInteger)count];
    transfer.status = CFReadStreamGetStatus(stream);
    transfer.error = CFReadStreamGetError(stream);
    transfer.domain = (__bridge_transfer NSString *)({ CFErrorRef error = CFReadStreamCopyError(stream); CFStringRef domain = error ? CFRetain(CFErrorGetDomain(error)) : NULL; if (error) CFRelease(error); domain; });
    transfer.text = Text(all);
    return transfer;
}
static Transfer Fetch(NSString *path) {
    CFReadStreamRef stream = CFReadStreamCreateForHTTPRequest(NULL, MakeRequest(CFSTR("GET"), At(path)));
    Transfer transfer = ReadAll(stream);
    CFReadStreamClose(stream);
    CFRelease(stream);
    return transfer;
}
static NSInteger Status(CFReadStreamRef stream) {
    CFHTTPMessageRef response = (CFHTTPMessageRef)CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPResponseHeader);
    NSInteger status = response ? CFHTTPMessageGetResponseStatusCode(response) : 0;
    if (response) CFRelease(response);
    return status;
}

static void TestHTTPStreams(void) {
    CFReadStreamRef stream = CFReadStreamCreateForHTTPRequest(NULL, MakeRequest(CFSTR("GET"), At(@"/plain")));
    CHECK(CFGetTypeID(stream) == CFReadStreamGetTypeID());
    SAME(TAKE(CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPResponseHeader)), nil);
    Transfer transfer = ReadAll(stream);
    SAME(transfer.text, @"hello");
    CHECK(transfer.status == kCFStreamStatusAtEnd);
    CFHTTPMessageRef response = (CFHTTPMessageRef)CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPResponseHeader);
    SAME(Lines(response), @"HTTP/1.1 200 OK|Content-Length: 5|Content-Type: text/plain");
    SAME(TAKE(CFHTTPMessageCopyRequestURL(response)), At(@"/plain"));
    CFRelease(response);
    SAME(TAKE(CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPFinalURL)), At(@"/plain"));
    CFHTTPMessageRef sent = (CFHTTPMessageRef)CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPFinalRequest);
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(sent, CFSTR("Host"))), ([NSString stringWithFormat:@"127.0.0.1:%d", port]));
    SAME(TAKE(CFHTTPMessageCopyHeaderFieldValue(sent, CFSTR("Connection"))), @"close");
    CFRelease(sent);
    CFReadStreamClose(stream);
    CHECK(CFReadStreamGetStatus(stream) == kCFStreamStatusClosed);
    CFRelease(stream);

    // Bodies that are sent, whole and from a stream.
    CFHTTPMessageRef request = MakeRequest(CFSTR("POST"), At(@"/echo"));
    SET(request, "X-Q", "7");
    CFHTTPMessageSetBody(request, (__bridge CFDataRef)Bytes(@"whole"));
    stream = CFReadStreamCreateForHTTPRequest(NULL, request);
    SAME(ReadAll(stream).text, @"POST whole q=7 a=(null) c=(null)");
    SAME(TAKE(CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPRequestBytesWrittenCount)), @5);
    CFRelease(stream);
    CFReadStreamRef body = (__bridge CFReadStreamRef)[NSInputStream inputStreamWithData:Bytes(@"streamed")];
    stream = CFReadStreamCreateForStreamedHTTPRequest(NULL, MakeRequest(CFSTR("POST"), At(@"/echo")), body);
    SAME(ReadAll(stream).text, @"POST streamed q=(null) a=(null) c=(null)");
    CFRelease(stream);
    SAME(Fetch(@"/chunk").text, @"onetwo");

    // Redirects, which are only followed when they are asked for.
    stream = CFReadStreamCreateForHTTPRequest(NULL, MakeRequest(CFSTR("GET"), At(@"/301")));
    SAME(TAKE(CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPShouldAutoredirect)), @NO);
    SAME(ReadAll(stream).text, @"moved");
    CHECK(Status(stream) == 301);
    CFRelease(stream);
    stream = CFReadStreamCreateForHTTPRequest(NULL, MakeRequest(CFSTR("GET"), At(@"/301")));
    CHECK(CFReadStreamSetProperty(stream, kCFStreamPropertyHTTPShouldAutoredirect, kCFBooleanTrue));
    CHECK([ReadAll(stream).text hasPrefix:@"GET "] && Status(stream) == 200);
    SAME(TAKE(CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPFinalURL)), At(@"/echo"));
    CFRelease(stream);

    // Failures.
    transfer = Fetch(@"/short");
    SAME(transfer.text, @"abc");
    CHECK(transfer.status == kCFStreamStatusAtEnd);
    transfer = Fetch(@"/empty");
    CHECK(transfer.status == kCFStreamStatusError && transfer.error.domain == kCFStreamErrorDomainHTTP && transfer.error.error == -4);
    SAME(transfer.domain, (__bridge id)kCFErrorDomainCFNetwork);
    int unused;
    close(Listen(&unused));
    stream = CFReadStreamCreateForHTTPRequest(NULL, MakeRequest(CFSTR("GET"), [NSURL URLWithString:[NSString stringWithFormat:@"http://127.0.0.1:%d/", unused]]));
    transfer = ReadAll(stream);
    CHECK(transfer.status == kCFStreamStatusError && transfer.error.domain == kCFStreamErrorDomainPOSIX && transfer.error.error == ECONNREFUSED);
    SAME(transfer.domain, NSPOSIXErrorDomain);
    CFRelease(stream);

    // Events in a run loop.
    stream = CFReadStreamCreateForHTTPRequest(NULL, MakeRequest(CFSTR("GET"), At(@"/plain")));
    CFStreamClientContext context = {0};
    CHECK(CFReadStreamSetClient(stream, kCFStreamEventOpenCompleted | kCFStreamEventHasBytesAvailable | kCFStreamEventErrorOccurred | kCFStreamEventEndEncountered, HeardStream, &context));
    CFReadStreamScheduleWithRunLoop(stream, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
    CHECK(CFReadStreamOpen(stream));
    WAIT(streamEvents[kCFStreamEventHasBytesAvailable] == 1);
    CHECK(CFReadStreamHasBytesAvailable(stream) && streamEvents[kCFStreamEventOpenCompleted] == 1);
    UInt8 bytes[10];
    CHECK(CFReadStreamRead(stream, bytes, 10) == 5);
    WAIT(streamEvents[kCFStreamEventEndEncountered] == 1);
    CHECK(streamEvents[kCFStreamEventErrorOccurred] == 0);
    CFReadStreamClose(stream);
    CFRelease(stream);
}

static void TestGuards(void) {
    CFReadStreamRef stream = CFReadStreamCreateForHTTPRequest(NULL, MakeRequest(CFSTR("GET"), At(@"/digest")));
    ReadAll(stream);
    CFHTTPMessageRef response = (CFHTTPMessageRef)CFReadStreamCopyProperty(stream, kCFStreamPropertyHTTPResponseHeader);
    CFHTTPAuthenticationRef guard = CFHTTPAuthenticationCreateFromResponse(NULL, response);
    CFRelease(response);
    CFRelease(stream);
    CFStreamError error = {0, 0};
    CHECK(CFGetTypeID(guard) == CFHTTPAuthenticationGetTypeID() && CFHTTPAuthenticationIsValid(guard, &error));
    SAME(TAKE(CFHTTPAuthenticationCopyRealm(guard)), @"D");
    SAME(TAKE(CFHTTPAuthenticationCopyMethod(guard)), (__bridge id)kCFHTTPAuthenticationSchemeDigest);
    SAME([TAKE(CFHTTPAuthenticationCopyDomains(guard)) valueForKey:@"absoluteString"], @[At(@"/digest").absoluteString]);
    CHECK(CFHTTPAuthenticationRequiresUserNameAndPassword(guard) && !CFHTTPAuthenticationRequiresAccountDomain(guard) && CFHTTPAuthenticationRequiresOrderedRequests(guard));
    CFHTTPMessageRef request = MakeRequest(CFSTR("GET"), At(@"/digest"));
    CHECK(CFHTTPAuthenticationAppliesToRequest(guard, request));
    CHECK(!CFHTTPAuthenticationAppliesToRequest(guard, MakeRequest(CFSTR("GET"), [NSURL URLWithString:@"http://other/digest"])));
    CHECK(CFHTTPMessageApplyCredentials(request, guard, CFSTR("u"), CFSTR("p"), &error));
    stream = CFReadStreamCreateForHTTPRequest(NULL, request);
    SAME(ReadAll(stream).text, @"in");
    CFRelease(stream);
    request = MakeRequest(CFSTR("GET"), At(@"/digest"));
    CHECK(CFHTTPMessageApplyCredentialDictionary(request, guard, (__bridge CFDictionaryRef)@{(__bridge id)kCFHTTPAuthenticationUsername: @"u", (__bridge id)kCFHTTPAuthenticationPassword: @"p"}, NULL));
    CHECK([TAKE(CFHTTPMessageCopyHeaderFieldValue(request, CFSTR("Authorization"))) containsString:@"nc=00000002"]);
    // Without a name nothing is added, and the object is spent.
    CHECK(!CFHTTPMessageApplyCredentials(request, guard, NULL, CFSTR("p"), &error));
    CHECK(!CFHTTPAuthenticationIsValid(guard, &error) && error.domain == kCFStreamErrorDomainHTTP);
    CFRelease(guard);
}

static NSMutableArray *choices;
static void HeardProxies(void *info, CFArrayRef proxies, CFErrorRef error) { [choices addObject:proxies ? (__bridge id)proxies : (__bridge id)error]; }
static NSArray *Choose(CFRunLoopSourceRef source) {
    choices = [NSMutableArray array];
    CFRunLoopAddSource(CFRunLoopGetMain(), source, kCFRunLoopDefaultMode);
    WAIT(choices.count == 1);
    CFRunLoopRemoveSource(CFRunLoopGetMain(), source, kCFRunLoopDefaultMode);
    CFRelease(source);
    return choices.firstObject;
}
static NSDictionary *Proxy(CFStringRef type, NSString *host, int number) {
    return @{(__bridge id)kCFProxyTypeKey: (__bridge id)type, (__bridge id)kCFProxyHostNameKey: host, (__bridge id)kCFProxyPortNumberKey: @(number)};
}
static void TestProxies(void) {
    NSDictionary *none = @{(__bridge id)kCFProxyTypeKey: (__bridge id)kCFProxyTypeNone};
    NSDictionary *settings = @{@"HTTPEnable": @1, @"HTTPProxy": @"p", @"HTTPPort": @81, @"SOCKSEnable": @1, @"SOCKSProxy": @"k", @"ExceptionsList": @[@"*.local", @"10.0.0.0/8"]};
    NSArray *(^choose)(NSString *) = ^(NSString *url) { return (NSArray *)TAKE(CFNetworkCopyProxiesForURL((__bridge CFURLRef)[NSURL URLWithString:url], (__bridge CFDictionaryRef)settings)); };
    SAME(choose(@"http://h/"), (@[Proxy(kCFProxyTypeHTTP, @"p", 81), Proxy(kCFProxyTypeSOCKS, @"k", 1080)]));
    for (NSString *url in @[@"http://x.local/", @"http://10.2.3.4/", @"http://localhost/"]) SAME(choose(url), @[none]);
    NSDictionary *system = TAKE(CFNetworkCopySystemProxySettings());
    CHECK([system isKindOfClass:NSDictionary.class]);

    CFURLRef url = (__bridge CFURLRef)[NSURL URLWithString:@"http://www.example.com/a"];
    NSArray *(^run)(NSString *, CFErrorRef *) = ^(NSString *script, CFErrorRef *error) { return (NSArray *)TAKE(CFNetworkCopyProxiesForAutoConfigurationScript((__bridge CFStringRef)script, url, error)); };
    NSString *(^script)(NSString *) = ^(NSString *value) { return [NSString stringWithFormat:@"function FindProxyForURL(url, host) { return %@; }", value]; };
    SAME(run(script(@"'PROXY a; HTTPS c:2; DIRECT'"), NULL), (@[Proxy(kCFProxyTypeHTTP, @"a", 80), none]));
    for (NSString *test in @[@"shExpMatch(host, '*.exa?ple.com')", @"!isPlainHostName(host)", @"isInNet('10.1.2.3', '10.0.0.0', '255.0.0.0')", @"dnsDomainLevels(host) == 2", @"dnsDomainIs(host, '.example.com')",
                             @"weekdayRange('SUN', 'SAT')", @"dnsResolve('localhost') == '127.0.0.1'", @"localHostOrDomainIs('www', 'www.example.com')"])
        SAME(run(script([test stringByAppendingString:@" ? 'PROXY y:1' : 'DIRECT'"]), NULL), @[Proxy(kCFProxyTypeHTTP, @"y", 1)]);
    for (NSString *bad in @[@"", @"syntax error (", script(@"null"), script(@"nothing()")]) {
        CFErrorRef error = NULL;
        SAME(run(bad, &error), nil);
        CHECK(error && CFErrorGetCode(error) == kCFErrorPACFileError);
        SAME([(__bridge NSError *)error domain], (__bridge id)kCFErrorDomainCFNetwork);
        if (error) CFRelease(error);
    }
    CFStreamClientContext context = {0};
    SAME(Choose(CFNetworkExecuteProxyAutoConfigurationScript((__bridge CFStringRef)script(@"'DIRECT'"), url, HeardProxies, &context)), @[none]);
    SAME(Choose(CFNetworkExecuteProxyAutoConfigurationURL((__bridge CFURLRef)At(@"/x.pac"), url, HeardProxies, &context)), @[Proxy(kCFProxyTypeHTTP, @"z", 1)]);
    CHECK([(NSError *)Choose(CFNetworkExecuteProxyAutoConfigurationURL((__bridge CFURLRef)At(@"/plain"), url, HeardProxies, &context)) code] == kCFErrorPACFileError);
}

static NSMutableArray<NSString *> *answers;
static void HeardHost(CFHostRef host, CFHostInfoType type, const CFStreamError *error, void *info) { [answers addObject:[NSString stringWithFormat:@"%d %ld %d", type, error->domain, error->error]]; }
static void TestHostLookups(void) {
    CFHostRef host = CFHostCreateWithName(NULL, CFSTR("localhost"));
    Boolean isKnown = true;
    CHECK(CFGetTypeID(host) == CFHostGetTypeID() && CFHostGetAddressing(host, &isKnown) == NULL && !isKnown);
    SAME((__bridge id)CFHostGetNames(host, &isKnown), @[@"localhost"]);
    CFStreamError error = {0, 0};
    CHECK(isKnown && CFHostStartInfoResolution(host, kCFHostAddresses, &error));
    CHECK(CFArrayGetCount(CFHostGetAddressing(host, &isKnown)) == 2 && isKnown);
    CHECK(CFHostStartInfoResolution(host, kCFHostReachability, &error) && CFDataGetLength(CFHostGetReachability(host, NULL)) == 4);
    CFHostRef copy = CFHostCreateCopy(NULL, host);
    CHECK(CFArrayGetCount(CFHostGetAddressing(copy, NULL)) == 2 && !CFEqual(host, copy));
    CFRelease(copy);
    CFRelease(host);

    struct sockaddr_in loopback = {.sin_len = sizeof loopback, .sin_family = AF_INET, .sin_addr.s_addr = htonl(INADDR_LOOPBACK)};
    host = CFHostCreateWithAddress(NULL, (__bridge CFDataRef)[NSData dataWithBytes:&loopback length:sizeof loopback]);
    CHECK(CFHostGetNames(host, &isKnown) == NULL && !isKnown && CFHostStartInfoResolution(host, kCFHostNames, &error));
    SAME((__bridge id)CFHostGetNames(host, NULL), @[@"localhost"]);
    CFRelease(host);

    answers = [NSMutableArray array];
    host = CFHostCreateWithName(NULL, CFSTR("localhost"));
    CFHostClientContext context = {0};
    CHECK(CFHostSetClient(host, HeardHost, &context));
    CFHostScheduleWithRunLoop(host, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
    CHECK(CFHostStartInfoResolution(host, kCFHostAddresses, &error) && answers.count == 0);
    WAIT(answers.count);
    SAME(answers, @[@"0 0 0"]);
    CFHostSetClient(host, NULL, NULL);
    CFHostUnscheduleFromRunLoop(host, CFRunLoopGetMain(), kCFRunLoopDefaultMode);

    CFReadStreamRef input;
    CFWriteStreamRef output;
    CFStreamCreatePairWithSocketToCFHost(NULL, host, port, &input, &output);
    CHECK(CFWriteStreamOpen(output) && CFReadStreamOpen(input));
    NSData *request = Bytes(@"GET /plain HTTP/1.1\r\n\r\n");
    CHECK(CFWriteStreamWrite(output, request.bytes, (CFIndex)request.length) == (CFIndex)request.length);
    UInt8 bytes[8];
    CHECK(CFReadStreamRead(input, bytes, 8) == 8 && memcmp(bytes, "HTTP/1.1", 8) == 0);
    CFReadStreamClose(input);
    CFWriteStreamClose(output);
    CFRelease(input);
    CFRelease(output);
    CFRelease(host);
}

#if TARGET_OS_OSX
/// The interactive examination opens a program, so that it isn't called.
static void TestDiagnostics(void) {
    CFNetDiagnosticRef diagnostic = CFNetDiagnosticCreateWithURL(kCFAllocatorDefault, (__bridge CFURLRef)At(@"/"));
    CHECK(CFGetTypeID(diagnostic) == CFDictionaryGetTypeID());
    CFNetDiagnosticSetName(diagnostic, CFSTR("name"));
    CFStringRef text = NULL;
    CHECK(CFNetDiagnosticCopyNetworkStatusPassively(diagnostic, &text) == kCFNetDiagnosticConnectionUp);
    if (text) CFRelease(text);
    CFRelease(diagnostic);
}
#endif

static NSString *Said(CFStreamError *error) { return [NSString stringWithFormat:@"%ld %d", error->domain, error->error]; }
static void HeardService(CFNetServiceRef service, CFStreamError *error, void *info) { [answers addObject:[NSString stringWithFormat:@"%@ %@", (__bridge id)CFNetServiceGetName(service), Said(error)]]; }
static void HeardBrowser(CFNetServiceBrowserRef browser, CFOptionFlags flags, CFTypeRef found, CFStreamError *error, void *info) {
    BOOL isService = found && CFGetTypeID(found) == CFNetServiceGetTypeID();
    [answers addObject:[NSString stringWithFormat:@"%lu %@ %@", flags, isService ? (__bridge id)CFNetServiceGetName((CFNetServiceRef)found) : (__bridge id)found, Said(error)]];
}
static void HeardMonitor(CFNetServiceMonitorRef monitor, CFNetServiceRef service, CFNetServiceMonitorType type, CFDataRef text, CFStreamError *error, void *info) {
    [answers addObject:[NSString stringWithFormat:@"%d %@ %@", type, [Text((__bridge NSData *)text) substringFromIndex:1], Said(error)]];
}
/// Waits for what the callbacks are to be told, and forgets it.
#define TOLD(...) do { NSArray *lines = (__VA_ARGS__); Wait(^BOOL{ return answers.count >= lines.count; }); Pause(0.05); SAME([answers copy], lines); [answers removeAllObjects]; } while (0)

static void TestNetServices(void) {
    answers = [NSMutableArray array];
    CFRunLoopRef loop = CFRunLoopGetMain();
    CFNetServiceClientContext context = {0};
    CFStreamError error = {0, 0};
    CFNetServiceRef service = CFNetServiceCreate(NULL, CFSTR("local."), CFSTR("_x._tcp"), CFSTR("n"), 80), copy = CFNetServiceCreateCopy(NULL, service);
    CHECK(CFGetTypeID(service) == CFNetServiceGetTypeID() && CFEqual(service, copy) && CFNetServiceGetPortNumber(service) == 80);
    CHECK(!CFNetServiceGetTargetHost(service) && !CFNetServiceGetAddressing(service) && !CFNetServiceGetTXTData(service));
    CFRelease(copy);
    CHECK(CFNetServiceSetClient(service, HeardService, &context));
    CFNetServiceScheduleWithRunLoop(service, loop, kCFRunLoopDefaultMode);

    // Publishing.
    CHECK(CFNetServiceSetTXTData(service, (__bridge CFDataRef)Bytes(@"\3a=1")));
    CHECK(CFNetServiceRegisterWithOptions(service, 0, &error));
    TOLD(@[@"n 0 0"]);
    CHECK([Asked(@"register") hasPrefix:@"register 0 n _x._tcp "]);
    CHECK(CFNetServiceSetTXTData(service, (__bridge CFDataRef)Bytes(@"\3a=2")));
    WAIT([Asked(@"update") isEqual:@"update \3a=2"]);
    CHECK(!CFNetServiceResolveWithTimeout(service, 1, &error));
    SAME(Said(&error), @"10 -72003");
    CFNetServiceCancel(service);
    CFNetServiceCancel(service);
    TOLD(@[@"n 10 -72005"]);
    MockAnswers[@"suffix"] = @" (2)";
    CHECK(CFNetServiceRegisterWithOptions(service, kCFNetServiceFlagNoAutoRename, &error));
    TOLD(@[@"n (2) 0 0"]);
    CHECK([Asked(@"register") hasPrefix:@"register 8 "]);
    CFNetServiceCancel(service);
    TOLD(@[@"n (2) 10 -72005"]);
    MockAnswers[@"suffix"] = nil;
    MockAnswers[@"register"] = @-1;
    CHECK(!CFNetServiceRegisterWithOptions(service, 0, &error));
    SAME(Said(&error), @"10 -72004");
    MockAnswers[@"register"] = nil;
    CFNetServiceSetClient(service, NULL, NULL);
    CFRelease(service);

    // Resolving, with a client and without one.
    service = CFNetServiceCreate(NULL, CFSTR("local."), CFSTR("_x._tcp"), CFSTR("n"), -1);
    CFNetServiceSetClient(service, HeardService, &context);
    CFNetServiceScheduleWithRunLoop(service, loop, kCFRunLoopDefaultMode);
    CHECK(CFNetServiceResolveWithTimeout(service, 0.5, &error));
    // QUIRK: the time is over even after the answer.
    TOLD(@[@"n 0 0", @"n 10 -72007"]);
    SAME((__bridge id)CFNetServiceGetTargetHost(service), @"host.local.");
    CHECK(CFNetServiceGetPortNumber(service) == 8080 && CFArrayGetCount(CFNetServiceGetAddressing(service)) == 2);
    SAME((__bridge id)CFNetServiceGetTXTData(service), Bytes(@"\3a=1"));
    CFNetServiceSetClient(service, NULL, NULL);
    CHECK(CFNetServiceResolveWithTimeout(service, 5, &error));
    CFRelease(service);
    service = CFNetServiceCreate(NULL, CFSTR("local."), CFSTR("_x._tcp"), CFSTR("n"), -1);
    MockAnswers[@"resolve"] = @1;
    CHECK(!CFNetServiceResolveWithTimeout(service, 0.2, &error) && !CFNetServiceGetTargetHost(service));
    SAME(Said(&error), @"10 -72007");
    MockAnswers[@"resolve"] = nil;

    // A monitor.
    MockAnswers[@"text"] = @[Bytes(@"\3a=1"), Bytes(@"\3a=2")];
    CFNetServiceMonitorRef monitor = CFNetServiceMonitorCreate(NULL, service, HeardMonitor, &context);
    CHECK(CFGetTypeID(monitor) == CFNetServiceMonitorGetTypeID());
    CFNetServiceMonitorScheduleWithRunLoop(monitor, loop, kCFRunLoopDefaultMode);
    CHECK(CFNetServiceMonitorStart(monitor, kCFNetServiceMonitorTXT, &error));
    TOLD(@[@"1 a=1 0 0", @"1 a=2 0 0"]);
    CHECK(!CFNetServiceMonitorStart(monitor, kCFNetServiceMonitorTXT, &error));
    SAME(Said(&error), @"10 -72003");
    error = (CFStreamError){9, 7};
    CFNetServiceMonitorStop(monitor, &error);
    TOLD(@[@"0 (null) 9 7"]);
    CFNetServiceMonitorInvalidate(monitor);
    CFRelease(monitor);
    CFRelease(service);

    // A browser.
    MockAnswers[@"found"] = @[@[@(kDNSServiceFlagsAdd), @1, @"one"], @[@(kDNSServiceFlagsAdd), @2, @"one"], @[@(kDNSServiceFlagsAdd), @1, @"two"], @[@0, @1, @"one"], @[@0, @2, @"one"]];
    CFNetServiceBrowserRef browser = CFNetServiceBrowserCreate(NULL, HeardBrowser, &context);
    CHECK(CFGetTypeID(browser) == CFNetServiceBrowserGetTypeID());
    CFNetServiceBrowserScheduleWithRunLoop(browser, loop, kCFRunLoopDefaultMode);
    CHECK(CFNetServiceBrowserSearchForServices(browser, CFSTR("local."), CFSTR("_x._tcp"), &error));
    TOLD(@[@"0 one 0 0", @"0 two 0 0", @"8 one 0 0"]);
    CHECK(!CFNetServiceBrowserSearchForDomains(browser, false, &error));
    SAME(Said(&error), @"10 -72003");
    error = (CFStreamError){0, 7};
    CFNetServiceBrowserStopSearch(browser, &error);
    TOLD(@[@"0 (null) 0 7"]);
    MockAnswers[@"domains"] = @[@[@(kDNSServiceFlagsAdd | kDNSServiceFlagsDefault), @"local."], @[@(kDNSServiceFlagsAdd), @"b."], @[@0, @"b."]];
    error = (CFStreamError){0, 0};
    CHECK(CFNetServiceBrowserSearchForDomains(browser, true, &error));
    SAME(Asked(@"domains"), @"domains 80");
    TOLD(@[@"6 local. 0 0", @"2 b. 0 0", @"10 b. 0 0"]);
    CFNetServiceBrowserStopSearch(browser, &error);
    TOLD(@[@"0 (null) 0 0"]);
    MockAnswers[@"browse"] = @-1;
    CHECK(!CFNetServiceBrowserSearchForServices(browser, CFSTR("local."), CFSTR("_x._tcp"), &error));
    SAME(Said(&error), @"10 -72004");
    MockAnswers[@"browse"] = nil;
    CFNetServiceBrowserInvalidate(browser);
    CHECK(!CFNetServiceBrowserSearchForServices(browser, CFSTR("local."), CFSTR("_x._tcp"), &error));
    SAME(Said(&error), @"10 -72006");
    CFRelease(browser);
    [MockAnswers removeAllObjects];

    SAME(TAKE(CFNetServiceCreateDictionaryWithTXTData(NULL, (__bridge CFDataRef)Bytes(@"\3a=1\1b\2c="))), (@{@"a": Bytes(@"1"), @"b": NSNull.null, @"c": NSData.data}));
    SAME(TAKE(CFNetServiceCreateTXTDataWithDictionary(NULL, (__bridge CFDictionaryRef)@{@"a": @"s"})), Bytes(@"\3a=s"));
}

/// Whether MockSystem.m has the place of the daemon's functions, without which the tests of Bonjour would reach the network.
static BOOL IsMocked(void) {
    DNSServiceRef reference = NULL;
    MockAnswers[@"browse"] = @-1;
    DNSServiceErrorType error = DNSServiceBrowse(&reference, 0, kDNSServiceInterfaceIndexLocalOnly, "_x._tcp", NULL, NULL, NULL);
    MockAnswers[@"browse"] = nil;
    return error == kDNSServiceErr_BadParam && Asked(@"browse");
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        StartServer();
#define RUN(test) do { @autoreleasepool { int before = failures; test(); printf("%s %s\n", #test, failures == before ? "passed" : "failed"); } } while (0)
        RUN(TestHidden); RUN(TestRequests); RUN(TestResponses); RUN(TestCookies); RUN(TestCredentials); RUN(TestCache); RUN(TestConfiguration);
        RUN(TestLoads); RUN(TestRedirects); RUN(TestDispositions); RUN(TestErrors); RUN(TestProtocols); RUN(TestStorages); RUN(TestPasswords);
        RUN(TestHandlers); RUN(TestDownloads); RUN(TestWebSockets); RUN(TestStreams); RUN(TestConnections);
        RUN(TestMessages); RUN(TestListings); RUN(TestHTTPStreams); RUN(TestGuards); RUN(TestProxies); RUN(TestHostLookups);
#if TARGET_OS_OSX
        RUN(TestHosts); RUN(TestDiagnostics);
#endif
        RUN(TestServiceTexts);
        CHECK(IsMocked());
        if (IsMocked()) { RUN(TestServices); RUN(TestResolving); RUN(TestBrowsers); RUN(TestNetServices); }
        [NSURLCache.sharedURLCache removeAllCachedResponses];
    }
    return failures != 0;
}
