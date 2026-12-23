#import "Objects.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import <SystemConfiguration/SystemConfiguration.h>
#import <dlfcn.h>
#import <netdb.h>

__asm__(".linker_option \"-framework\", \"SystemConfiguration\"");

// MARK: - Routes

/// The dictionaries of routes: see ProxyRoutes.swift for what the arrays hold.
static NSArray<NSDictionary *> *Dictionaries(NSArray<NSArray *> *routes) {
    NSDictionary<NSString *, NSString *> *types = @{
        @"None": (__bridge id)kCFProxyTypeNone, @"HTTP": (__bridge id)kCFProxyTypeHTTP, @"HTTPS": (__bridge id)kCFProxyTypeHTTPS, @"FTP": (__bridge id)kCFProxyTypeFTP,
        @"SOCKS": (__bridge id)kCFProxyTypeSOCKS, @"AutoConfigurationURL": (__bridge id)kCFProxyTypeAutoConfigurationURL,
        @"AutoConfigurationJavaScript": (__bridge id)kCFProxyTypeAutoConfigurationJavaScript,
    };
    NSMutableArray *result = [NSMutableArray array];
    for (NSArray *route in routes) {
        NSMutableDictionary *proxy = [NSMutableDictionary dictionaryWithObject:types[route[0]] forKey:(__bridge id)kCFProxyTypeKey];
        if ([route[0] isEqual:@"AutoConfigurationURL"]) {
            NSURL *url = [NSURL URLWithString:route[1]];
            if (!url) continue;
            proxy[(__bridge id)kCFProxyAutoConfigurationURLKey] = url;
        } else if ([route[0] isEqual:@"AutoConfigurationJavaScript"]) {
            proxy[(__bridge id)kCFProxyAutoConfigurationJavaScriptKey] = route[1];
        } else if (route.count == 3) {
            proxy[(__bridge id)kCFProxyHostNameKey] = route[1];
            proxy[(__bridge id)kCFProxyPortNumberKey] = route[2];
        }
        [result addObject:proxy];
    }
    return result;
}

CFArrayRef CFNetworkCopyProxiesForURL(CFURLRef url, CFDictionaryRef settings) {
    return (__bridge_retained CFArrayRef)Dictionaries(CFNProxyRoutes((__bridge NSURL *)url, (__bridge NSDictionary *)settings));
}

CFDictionaryRef CFNetworkCopySystemProxySettings(void) {
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
    return SCDynamicStoreCopyProxies(NULL);
#else
    return (__bridge_retained CFDictionaryRef)@{};
#endif
}

// MARK: - Scripts

/// JavaScriptCore's C functions. It is over this library, so that it is opened only when there is a script to run.
#define FUNCTIONS(X) X(JSContextGetGlobalObject) X(JSEvaluateScript) X(JSGlobalContextCreate) X(JSGlobalContextRelease) X(JSObjectCallAsFunction) X(JSObjectGetProperty) \
    X(JSObjectIsFunction) X(JSObjectMakeFunctionWithCallback) X(JSObjectSetProperty) X(JSStringCopyCFString) X(JSStringCreateWithCFString) X(JSStringRelease) \
    X(JSValueIsObject) X(JSValueIsString) X(JSValueMakeNull) X(JSValueMakeString) X(JSValueToStringCopy)
#define FIELD(name) __typeof__(&name) name;
typedef struct { FUNCTIONS(FIELD) } JavaScript;

static const JavaScript *Engine(void) {
    static JavaScript engine;
    static BOOL isThere;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        void *library = dlopen("/System/Library/Frameworks/JavaScriptCore.framework/JavaScriptCore", RTLD_LAZY | RTLD_LOCAL);
        isThere = library != NULL;
#define FIND(name) if (library) { engine.name = (__typeof__(engine.name))dlsym(library, #name); isThere = isThere && engine.name; }
        FUNCTIONS(FIND)
    });
    return isThere ? &engine : NULL;
}

static JSStringRef Make(const JavaScript *js, NSString *text) { return js->JSStringCreateWithCFString((__bridge CFStringRef)text); }
static NSString *Take(const JavaScript *js, JSStringRef string) {
    if (!string) return nil;
    NSString *text = CFBridgingRelease(js->JSStringCopyCFString(NULL, string));
    js->JSStringRelease(string);
    return text;
}

/// The function `dnsResolve`: the first IPv4 address of a host, or null.
static JSValueRef ResolveName(JSContextRef context, JSObjectRef function, JSObjectRef this, size_t count, const JSValueRef arguments[], JSValueRef *exception) {
    const JavaScript *js = Engine();
    NSString *host = count > 0 ? Take(js, js->JSValueToStringCopy(context, arguments[0], NULL)) : nil;
    struct addrinfo wanted = {.ai_family = AF_INET, .ai_socktype = SOCK_STREAM}, *found = NULL;
    char text[NI_MAXHOST];
    BOOL isKnown = host.length && getaddrinfo(host.UTF8String, NULL, &wanted, &found) == 0 && getnameinfo(found->ai_addr, found->ai_addrlen, text, sizeof text, NULL, 0, NI_NUMERICHOST) == 0;
    if (found) freeaddrinfo(found);
    if (!isKnown) return js->JSValueMakeNull(context);
    JSStringRef string = Make(js, @(text));
    JSValueRef value = js->JSValueMakeString(context, string);
    js->JSStringRelease(string);
    return value;
}

/// What a script answers for a URL, or nil if it doesn't work or answers no string.
static NSString *RunScript(NSString *script, NSURL *url) {
    const JavaScript *js = Engine();
    if (!js) return nil;
    JSGlobalContextRef context = js->JSGlobalContextCreate(NULL);
    JSObjectRef global = js->JSContextGetGlobalObject(context);
    JSStringRef resolve = Make(js, @"dnsResolve"), main = Make(js, @"FindProxyForURL");
    js->JSObjectSetProperty(context, global, resolve, js->JSObjectMakeFunctionWithCallback(context, resolve, ResolveName), 0, NULL);
    BOOL works = YES;
    for (NSString *source in @[CFNProxyFunctions(), script]) {
        JSStringRef string = Make(js, source);
        works = works && js->JSEvaluateScript(context, string, NULL, NULL, 1, NULL);
        js->JSStringRelease(string);
    }
    JSValueRef function = works ? js->JSObjectGetProperty(context, global, main, NULL) : NULL, answer = NULL;
    if (function && js->JSValueIsObject(context, function) && js->JSObjectIsFunction(context, (JSObjectRef)function)) {
        JSStringRef address = Make(js, CFNProxyURL(url)), host = Make(js, url.host ?: @"");
        JSValueRef arguments[] = {js->JSValueMakeString(context, address), js->JSValueMakeString(context, host)};
        answer = js->JSObjectCallAsFunction(context, (JSObjectRef)function, NULL, 2, arguments, NULL);
        js->JSStringRelease(address);
        js->JSStringRelease(host);
    }
    NSString *text = answer && js->JSValueIsString(context, answer) ? Take(js, js->JSValueToStringCopy(context, answer, NULL)) : nil;
    js->JSStringRelease(resolve);
    js->JSStringRelease(main);
    js->JSGlobalContextRelease(context);
    return text;
}

/// QUIRK: every failure of a script is the error of a bad script file. Observed on macOS 27.0; TestProxies pins it.
static NSError *ScriptError(void) { return [NSError errorWithDomain:(__bridge NSString *)kCFErrorDomainCFNetwork code:kCFErrorPACFileError userInfo:nil]; }

static NSArray<NSDictionary *> *Routes(NSString *script, NSURL *url, NSError **error) {
    NSString *answer = RunScript(script, url);
    if (!answer) { *error = ScriptError(); return nil; }
    NSMutableArray<NSDictionary *> *routes = [Dictionaries(CFNProxyAnswer(answer)) mutableCopy];
    for (NSMutableDictionary *route in routes)
        if ([route[(__bridge id)kCFProxyTypeKey] isEqual:(__bridge id)kCFProxyTypeSOCKS]) route[(__bridge id)kCFStreamPropertySOCKSVersion] = (__bridge id)kCFStreamSocketSOCKSVersion5;
    return routes;
}

CFArrayRef CFNetworkCopyProxiesForAutoConfigurationScript(CFStringRef script, CFURLRef url, CFErrorRef *error) {
    NSError *failure;
    NSArray *routes = Routes((__bridge NSString *)script, (__bridge NSURL *)url, &failure);
    if (error) *error = (__bridge_retained CFErrorRef)failure;
    return (__bridge_retained CFArrayRef)routes;
}

// MARK: - In a run loop

/// A script that is run in the background, and tells its answer in the run loops that its source is in.
HIDDEN @interface CFNScriptRun : NSObject
@end
@implementation CFNScriptRun {
@public
    CFProxyAutoConfigurationResultCallback _callback;
    CFNClient *_client;
    NSMutableArray *_loops;
    NSArray *_routes;
    NSError *_error;
    BOOL _isReady, _isOver;
}
static void Entered(void *info, CFRunLoopRef loop, CFRunLoopMode mode) {
    CFNScriptRun *run = (__bridge CFNScriptRun *)info;
    @synchronized (run) {
        [run->_loops addObject:(__bridge id)loop];
        if (run->_isReady) CFRunLoopWakeUp(loop);
    }
}
static void Told(void *info) {
    CFNScriptRun *run = (__bridge CFNScriptRun *)info;
    @synchronized (run) {
        if (!run->_isReady || run->_isOver) return;
        run->_isOver = YES;
    }
    run->_callback(run->_client.info, (__bridge CFArrayRef)run->_routes, (__bridge CFErrorRef)run->_error);
}
- (CFRunLoopSourceRef)start:(void (^)(void (^done)(NSArray *routes, NSError *error)))work CF_RETURNS_RETAINED {
    _loops = [NSMutableArray array];
    CFRunLoopSourceContext context = {.info = (__bridge void *)self, .retain = CFRetain, .release = CFRelease, .schedule = Entered, .perform = Told};
    CFRunLoopSourceRef source = CFRunLoopSourceCreate(NULL, 0, &context);
    id kept = (__bridge id)source;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        work(^(NSArray *routes, NSError *error) {
            @synchronized (self) {
                self->_routes = routes;
                self->_error = error;
                self->_isReady = YES;
                CFRunLoopSourceSignal((__bridge CFRunLoopSourceRef)kept);
                for (id loop in self->_loops) CFRunLoopWakeUp((__bridge CFRunLoopRef)loop);
            }
        });
    });
    return source;
}
@end

static CFNScriptRun *Run(CFProxyAutoConfigurationResultCallback callback, CFStreamClientContext *context) {
    CFNScriptRun *run = [CFNScriptRun new];
    run->_callback = callback;
    run->_client = [[CFNClient alloc] initWithContext:context];
    return run;
}

CFRunLoopSourceRef CFNetworkExecuteProxyAutoConfigurationScript(CFStringRef text, CFURLRef target, CFProxyAutoConfigurationResultCallback callback, CFStreamClientContext *context) {
    NSString *script = [(__bridge NSString *)text copy];
    NSURL *url = (__bridge NSURL *)target;
    return [Run(callback, context) start:^(void (^done)(NSArray *, NSError *)) {
        NSError *error;
        NSArray *routes = Routes(script, url, &error);
        done(routes, error);
    }];
}

CFRunLoopSourceRef CFNetworkExecuteProxyAutoConfigurationURL(CFURLRef address, CFURLRef target, CFProxyAutoConfigurationResultCallback callback, CFStreamClientContext *context) {
    NSURL *source = (__bridge NSURL *)address, *url = (__bridge NSURL *)target;
    return [Run(callback, context) start:^(void (^done)(NSArray *, NSError *)) {
        NSURLSession *session = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.ephemeralSessionConfiguration];
        [[session dataTaskWithURL:source completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            BOOL isRefused = [response isKindOfClass:NSHTTPURLResponse.class] && ((NSHTTPURLResponse *)response).statusCode != 200;
            NSString *script = !data || isRefused ? nil : [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: [[NSString alloc] initWithData:data encoding:NSISOLatin1StringEncoding];
            NSArray *routes = nil;
            if (!error) { if (script) routes = Routes(script, url, &error); else error = ScriptError(); }
            done(routes, error);
        }] resume];
        [session finishTasksAndInvalidate];
    }];
}
