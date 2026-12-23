#import "Internal.h"

// A protocol isn't made with init.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

HIDDEN @interface NSURLProtocolInternal : NSObject
@property (copy) NSURLRequest *request;
@property (strong) NSCachedURLResponse *cached;
@property (strong) id<NSURLProtocolClient> client;
@property (strong) NSURLSessionTask *task;
@end
@implementation NSURLProtocolInternal
@end

static NSMutableArray<Class> *Registered;
NSArray<Class> *CFNRegisteredClasses(void) { @synchronized (NSURLProtocol.class) { return [Registered copy] ?: @[]; } }
NSArray<Class> *CFNBuiltInClasses(void) { return @[CFNHTTPProtocol.class, CFNDataProtocol.class, CFNFileProtocol.class, CFNAboutProtocol.class]; }

@implementation NSURLProtocol
- (instancetype)initWithRequest:(NSURLRequest *)request cachedResponse:(NSCachedURLResponse *)cachedResponse client:(id<NSURLProtocolClient>)client {
    if ((self = [super init])) {
        _internal = [NSURLProtocolInternal new];
        _internal.request = request;
        _internal.cached = cachedResponse;
        _internal.client = client;
    }
    return self;
}
- (instancetype)initWithTask:(NSURLSessionTask *)task cachedResponse:(NSCachedURLResponse *)cachedResponse client:(id<NSURLProtocolClient>)client {
    if ((self = [self initWithRequest:[self.class canonicalRequestForRequest:task.currentRequest] cachedResponse:cachedResponse client:client])) _internal.task = task;
    return self;
}
- (id<NSURLProtocolClient>)client { return _internal.client; }
- (NSURLRequest *)request { return _internal.request; }
- (NSCachedURLResponse *)cachedResponse { return _internal.cached; }
- (NSURLSessionTask *)task { return _internal.task; }

static void MustOverride(id object, SEL selector) __attribute__((noreturn));
static void MustOverride(id object, SEL selector) {
    [NSException raise:NSInvalidArgumentException format:@"*** -%@ only defined for abstract class.  Define -[%@ %@]!", NSStringFromSelector(selector), [object class], NSStringFromSelector(selector)];
    abort();
}
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { MustOverride(self, _cmd); }
+ (BOOL)canInitWithTask:(NSURLSessionTask *)task { return task.currentRequest ? [self canInitWithRequest:task.currentRequest] : NO; }
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request { MustOverride(self, _cmd); }
- (void)startLoading { MustOverride(self, _cmd); }
- (void)stopLoading { MustOverride(self, _cmd); }
+ (BOOL)requestIsCacheEquivalent:(NSURLRequest *)a toRequest:(NSURLRequest *)b { return a == b || [[self canonicalRequestForRequest:a] isEqual:[self canonicalRequestForRequest:b]]; }

// The properties are the program's, and stay with a request and its copies.
+ (id)propertyForKey:(NSString *)key inRequest:(NSURLRequest *)request { return request.cfn_properties[key]; }
+ (void)setProperty:(id)value forKey:(NSString *)key inRequest:(NSMutableURLRequest *)request { request.cfn_properties[key] = value; }
+ (void)removePropertyForKey:(NSString *)key inRequest:(NSMutableURLRequest *)request { [request.cfn_properties removeObjectForKey:key]; }

/// The classes registered last are asked first, by the shared session and by connections.
+ (BOOL)registerClass:(Class)protocolClass {
    if (![protocolClass isSubclassOfClass:NSURLProtocol.class]) return NO;
    @synchronized (NSURLProtocol.class) {
        if (!Registered) Registered = [NSMutableArray array];
        [Registered insertObject:protocolClass atIndex:0];
    }
    return YES;
}
+ (void)unregisterClass:(Class)protocolClass {
    @synchronized (NSURLProtocol.class) {
        NSUInteger index = [Registered indexOfObjectIdenticalTo:protocolClass];
        if (Registered && index != NSNotFound) [Registered removeObjectAtIndex:index];
    }
}
/// The class that would load a request, or nil.
/// QUIRK: no header declares it. Registered classes come before the built-in ones. Observed on macOS 27.0; the public test pins it.
+ (Class)_protocolClassForRequest:(NSURLRequest *)request {
    if (!request) return nil;
    for (Class class in [CFNRegisteredClasses() arrayByAddingObjectsFromArray:CFNBuiltInClasses()]) if ([class canInitWithRequest:request]) return class;
    return nil;
}
@end

@implementation CFNProtocol
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request { return request; }
- (void)stopLoading {}
- (void)refuseRedirect {}
/// Gives a whole response at once.
- (void)finishWithType:(NSString *)type charset:(NSString *)charset data:(NSData *)data {
    NSURLResponse *response = [[NSURLResponse alloc] initWithURL:self.request.URL MIMEType:type expectedContentLength:(NSInteger)data.length textEncodingName:charset];
    [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    [self.client URLProtocol:self didLoadData:data];
    [self.client URLProtocolDidFinishLoading:self];
}
- (void)failWithCode:(NSInteger)code { [self.client URLProtocol:self didFailWithError:CFNError(code, self.request.URL, nil)]; }
@end

static BOOL HasScheme(NSURLRequest *request, NSString *scheme) { return request.URL.scheme && [request.URL.scheme caseInsensitiveCompare:scheme] == NSOrderedSame; }

@implementation CFNDataProtocol
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { return HasScheme(request, @"data"); }
/// QUIRK: a URL that can't be read fails in CFNetwork's own domain. Observed on macOS 27.0; the public test pins it.
- (void)startLoading {
    NSArray *parts = CFNReadDataURL(self.request.URL.absoluteString);
    if (parts) [self finishWithType:parts[0] charset:parts[1] == NSNull.null ? nil : parts[1] data:parts[2]];
    else [self.client URLProtocol:self didFailWithError:[NSError errorWithDomain:@"kCFErrorDomainCFNetwork" code:-10 userInfo:nil]];
}
@end

@implementation CFNAboutProtocol
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { return HasScheme(request, @"about"); }
- (void)startLoading { [self finishWithType:@"text/html" charset:nil data:NSData.data]; }
@end

@implementation CFNFileProtocol {
    BOOL _isStopped;
}
+ (BOOL)canInitWithRequest:(NSURLRequest *)request { return HasScheme(request, @"file"); }
- (void)startLoading {
    NSString *path = self.request.URL.path;
    BOOL isDirectory = NO;
    if (![NSFileManager.defaultManager fileExistsAtPath:path isDirectory:&isDirectory]) { [self failWithCode:NSURLErrorFileDoesNotExist]; return; }
    if (isDirectory) { [self failWithCode:NSURLErrorFileIsDirectory]; return; }
    NSFileHandle *file = [NSFileHandle fileHandleForReadingAtPath:path];
    if (!file) { [self failWithCode:NSURLErrorNoPermissionsToReadFile]; return; }
    NSDictionary *attributes = [NSFileManager.defaultManager attributesOfItemAtPath:path error:NULL];
    [self read:file isFirst:YES size:attributes.fileSize];
}
/// Reads a piece at a time off the loading queue, each once the last one was taken.
- (void)read:(NSFileHandle *)file isFirst:(BOOL)isFirst size:(unsigned long long)size {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
        NSError *error = nil;
        NSData *data = [file readDataUpToLength:1 << 18 error:&error];
        dispatch_async(CFNQueue(), ^{
            if (self->_isStopped) return;
            if (!data) { [self failWithCode:NSURLErrorCannotOpenFile]; return; }
            if (isFirst) {
                NSString *type = CFNTypeOfExtension(self.request.URL.pathExtension) ?: CFNSniffedType(data);
                NSURLResponse *response = [[NSURLResponse alloc] initWithURL:self.request.URL MIMEType:type expectedContentLength:(NSInteger)size textEncodingName:nil];
                [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
            }
            if (data.length == 0) { [self.client URLProtocolDidFinishLoading:self]; return; }
            [self.client URLProtocol:self didLoadData:data];
            dispatch_async(CFNQueue(), ^{ [(CFNLoad *)self.client whenReady:^{ if (!self->_isStopped) [self read:file isFirst:NO size:size]; }]; });
        });
    });
}
- (void)stopLoading { _isStopped = YES; }
@end
