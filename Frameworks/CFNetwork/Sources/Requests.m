#import "Internal.h"

// The header marks other initializers than the ones that do the work here.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

/// The timeout of requests that are made without one, for the whole program.
static _Atomic(NSTimeInterval) DefaultTimeout = 60;

/// What a request holds. Copies of a request don't share it.
HIDDEN @interface NSURLRequestInternal : NSObject <NSCopying>
@property (copy) NSURL *url;
@property (copy) NSURL *mainDocumentURL;
@property NSURLRequestCachePolicy cachePolicy;
@property NSTimeInterval timeout;
@property NSURLRequestNetworkServiceType serviceType;
@property NSURLRequestAttribution attribution;
@property BOOL cellular, expensive, constrained, ultraConstrained, http3, dnssec, persistentDNS, cookies, pipelining;
@property (copy) NSString *partition;
@property (copy) NSString *method;
/// nil until a field is set.
@property (strong) NSMutableDictionary<NSString *, NSString *> *fields;
@property (copy) NSData *body;
@property (strong) NSInputStream *stream;
@property BOOL streamWasTaken;
@property (strong) NSMutableDictionary<NSString *, id> *properties;
@end

@implementation NSURLRequestInternal
- (instancetype)init {
    if ((self = [super init])) {
        _timeout = DefaultTimeout;
        _cellular = _expensive = _constrained = _cookies = YES;
        _method = @"GET";
        _properties = [NSMutableDictionary dictionary];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    NSURLRequestInternal *copy = [NSURLRequestInternal new];
    copy.url = _url; copy.mainDocumentURL = _mainDocumentURL; copy.cachePolicy = _cachePolicy; copy.timeout = _timeout;
    copy.serviceType = _serviceType; copy.attribution = _attribution; copy.partition = _partition; copy.method = _method;
    copy.cellular = _cellular; copy.expensive = _expensive; copy.constrained = _constrained; copy.ultraConstrained = _ultraConstrained;
    copy.http3 = _http3; copy.dnssec = _dnssec; copy.persistentDNS = _persistentDNS; copy.cookies = _cookies; copy.pipelining = _pipelining;
    copy.fields = _fields.mutableCopy; copy.body = _body; copy.stream = _stream; copy.streamWasTaken = _streamWasTaken; copy.properties = _properties.mutableCopy;
    return copy;
}
- (NSString *)nameOfField:(NSString *)name {
    for (NSString *key in _fields) if ([key caseInsensitiveCompare:name] == NSOrderedSame) return key;
    return nil;
}
- (void)setField:(NSString *)name to:(NSString *)value {
    NSString *old = [self nameOfField:name];
    if (old) [_fields removeObjectForKey:old];
    if (!value) return;
    if (!_fields) _fields = [NSMutableDictionary dictionary];
    _fields[CFNCanonicalHeader(name)] = [value copy];
}
@end

#define SAME(a, b) ((a) == (b) || [(a) isEqual:(b)])

@implementation NSURLRequest
/// QUIRK: a request made with no URL still has the usual timeout. Observed on macOS 27.0; the public test pins it.
- (instancetype)init {
    if ((self = [super init])) _internal = [NSURLRequestInternal new];
    return self;
}
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithURL:URL cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:DefaultTimeout]; }
- (instancetype)initWithURL:(NSURL *)URL cachePolicy:(NSURLRequestCachePolicy)cachePolicy timeoutInterval:(NSTimeInterval)timeoutInterval {
    if ((self = [self init])) {
        _internal.url = URL;
        _internal.cachePolicy = cachePolicy;
        _internal.timeout = timeoutInterval;
    }
    return self;
}
+ (instancetype)requestWithURL:(NSURL *)URL { return [[self alloc] initWithURL:URL]; }
+ (instancetype)requestWithURL:(NSURL *)URL cachePolicy:(NSURLRequestCachePolicy)cachePolicy timeoutInterval:(NSTimeInterval)timeoutInterval {
    return [[self alloc] initWithURL:URL cachePolicy:cachePolicy timeoutInterval:timeoutInterval];
}

/// QUIRK: no header declares these two. The timeout they set is that of requests made later, not of session configurations, and a negative
/// one is 0. Observed on macOS 27.0; the public test pins it.
+ (NSTimeInterval)defaultTimeoutInterval { return DefaultTimeout; }
+ (void)setDefaultTimeoutInterval:(NSTimeInterval)interval { DefaultTimeout = MAX(interval, 0); }

- (NSURLRequestInternal *)cfn_state { return _internal; }
- (instancetype)cfn_initWithState:(NSURLRequestInternal *)state INITIALIZER {
    if ((self = [super init])) _internal = [state copy];
    return self;
}
- (NSMutableDictionary *)cfn_properties { return _internal.properties; }
- (NSInputStream *)cfn_bodyStream {
    @synchronized (_internal) {
        if (_internal.streamWasTaken) return nil;
        _internal.streamWasTaken = _internal.stream != nil;
        return _internal.stream;
    }
}

- (NSURL *)URL { return _internal.url; }
- (NSURLRequestCachePolicy)cachePolicy { return _internal.cachePolicy; }
- (NSTimeInterval)timeoutInterval { return _internal.timeout; }
- (NSURL *)mainDocumentURL { return _internal.mainDocumentURL; }
- (NSURLRequestNetworkServiceType)networkServiceType { return _internal.serviceType; }
- (BOOL)allowsCellularAccess { return _internal.cellular; }
- (BOOL)allowsExpensiveNetworkAccess { return _internal.expensive; }
- (BOOL)allowsConstrainedNetworkAccess { return _internal.constrained; }
- (BOOL)allowsUltraConstrainedNetworkAccess { return _internal.ultraConstrained; }
- (BOOL)assumesHTTP3Capable { return _internal.http3; }
- (NSURLRequestAttribution)attribution { return _internal.attribution; }
- (BOOL)requiresDNSSECValidation { return _internal.dnssec; }
- (BOOL)allowsPersistentDNS { return _internal.persistentDNS; }
- (NSString *)cookiePartitionIdentifier { return _internal.partition; }
- (NSString *)HTTPMethod { return _internal.method; }
- (NSDictionary<NSString *, NSString *> *)allHTTPHeaderFields { return [_internal.fields copy]; }
- (NSString *)valueForHTTPHeaderField:(NSString *)field {
    NSString *name = field ? [_internal nameOfField:field] : nil;
    return name ? _internal.fields[name] : nil;
}
- (NSData *)HTTPBody { return _internal.body; }
- (NSInputStream *)HTTPBodyStream { return _internal.stream; }
- (BOOL)HTTPShouldHandleCookies { return _internal.cookies; }
- (BOOL)HTTPShouldUsePipelining { return _internal.pipelining; }

/// A copy is of the same class: a mutable request's can be changed too.
- (id)copyWithZone:(NSZone *)zone {
    return [self isKindOfClass:NSMutableURLRequest.class] ? [[self.class alloc] cfn_initWithState:_internal] : self;
}
- (id)mutableCopyWithZone:(NSZone *)zone { return [[NSMutableURLRequest alloc] cfn_initWithState:_internal]; }

// QUIRK: a request is its own CFURLRequest, and one made from that is a copy. No header declares these. Observed on macOS 27.0.1;
// the public test pins it.
- (const void *)_CFURLRequest { return (__bridge const void *)self; }
- (instancetype)_initWithCFURLRequest:(const void *)request {
    id source = (__bridge id)request;
    return [source isKindOfClass:NSURLRequest.class] ? [self cfn_initWithState:((NSURLRequest *)source)->_internal] : nil;
}

/// QUIRK: requests with different timeouts are equal, and those with different properties of NSURLProtocol aren't. Observed on macOS
/// 27.0; the public test pins it.
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:NSURLRequest.class]) return NO;
    NSURLRequestInternal *a = _internal, *b = [object cfn_state];
    return SAME(a.url, b.url) && a.cachePolicy == b.cachePolicy && SAME(a.mainDocumentURL, b.mainDocumentURL) && SAME(a.method, b.method)
        && a.cellular == b.cellular && a.cookies == b.cookies && SAME(a.body, b.body) && a.stream == b.stream && SAME(a.properties, b.properties)
        && (a.fields.count == 0 ? b.fields.count == 0 : [a.fields isEqual:b.fields]);
}
- (NSUInteger)hash { return _internal.url.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p> { URL: %@ }", self.class, self, self.URL]; }

+ (BOOL)supportsSecureCoding { return YES; }
/// The body's stream isn't archived, nor are properties that can't be.
- (void)encodeWithCoder:(NSCoder *)coder {
    NSURLRequestInternal *state = _internal;
    [coder encodeObject:state.url forKey:@"URL"];
    [coder encodeObject:state.mainDocumentURL forKey:@"mainDocumentURL"];
    [coder encodeInteger:state.cachePolicy forKey:@"cachePolicy"];
    [coder encodeDouble:state.timeout forKey:@"timeout"];
    [coder encodeInteger:state.serviceType forKey:@"serviceType"];
    [coder encodeInteger:state.attribution forKey:@"attribution"];
    [coder encodeObject:state.partition forKey:@"partition"];
    [coder encodeObject:state.method forKey:@"method"];
    [coder encodeObject:[state.fields copy] forKey:@"fields"];
    [coder encodeObject:state.body forKey:@"body"];
    NSInteger bits = 0, bit = 1;
    for (NSNumber *flag in [self cfn_flags]) { if (flag.boolValue) bits |= bit; bit <<= 1; }
    [coder encodeInteger:bits forKey:@"flags"];
}
- (NSArray<NSNumber *> *)cfn_flags {
    NSURLRequestInternal *state = _internal;
    return @[@(state.cellular), @(state.expensive), @(state.constrained), @(state.ultraConstrained), @(state.http3), @(state.dnssec), @(state.persistentDNS), @(state.cookies), @(state.pipelining)];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSURLRequestInternal *state = _internal;
    state.url = [coder decodeObjectOfClass:NSURL.class forKey:@"URL"];
    state.mainDocumentURL = [coder decodeObjectOfClass:NSURL.class forKey:@"mainDocumentURL"];
    state.cachePolicy = [coder decodeIntegerForKey:@"cachePolicy"];
    state.timeout = [coder decodeDoubleForKey:@"timeout"];
    state.serviceType = [coder decodeIntegerForKey:@"serviceType"];
    state.attribution = [coder decodeIntegerForKey:@"attribution"];
    state.partition = [coder decodeObjectOfClass:NSString.class forKey:@"partition"];
    state.method = [coder decodeObjectOfClass:NSString.class forKey:@"method"];
    state.fields = [[coder decodeObjectOfClasses:[NSSet setWithObjects:NSDictionary.class, NSString.class, nil] forKey:@"fields"] mutableCopy];
    state.body = [coder decodeObjectOfClass:NSData.class forKey:@"body"];
    NSInteger bits = [coder decodeIntegerForKey:@"flags"];
    state.cellular = bits & 1; state.expensive = (bits & 2) != 0; state.constrained = (bits & 4) != 0; state.ultraConstrained = (bits & 8) != 0;
    state.http3 = (bits & 16) != 0; state.dnssec = (bits & 32) != 0; state.persistentDNS = (bits & 64) != 0; state.cookies = (bits & 128) != 0; state.pipelining = (bits & 256) != 0;
    return self;
}
@end

#define STATE (self.cfn_state)

@implementation NSMutableURLRequest
@dynamic URL, cachePolicy, timeoutInterval, mainDocumentURL, networkServiceType, allowsCellularAccess, allowsExpensiveNetworkAccess, allowsConstrainedNetworkAccess, allowsUltraConstrainedNetworkAccess, assumesHTTP3Capable, attribution, requiresDNSSECValidation, allowsPersistentDNS, cookiePartitionIdentifier;
- (void)setURL:(NSURL *)value { STATE.url = value; }
- (void)setCachePolicy:(NSURLRequestCachePolicy)value { STATE.cachePolicy = value; }
- (void)setTimeoutInterval:(NSTimeInterval)value { STATE.timeout = value; }
- (void)setMainDocumentURL:(NSURL *)value { STATE.mainDocumentURL = value; }
- (void)setNetworkServiceType:(NSURLRequestNetworkServiceType)value { STATE.serviceType = value; }
- (void)setAllowsCellularAccess:(BOOL)value { STATE.cellular = value; }
- (void)setAllowsExpensiveNetworkAccess:(BOOL)value { STATE.expensive = value; }
- (void)setAllowsConstrainedNetworkAccess:(BOOL)value { STATE.constrained = value; }
- (void)setAllowsUltraConstrainedNetworkAccess:(BOOL)value { STATE.ultraConstrained = value; }
- (void)setAssumesHTTP3Capable:(BOOL)value { STATE.http3 = value; }
- (void)setAttribution:(NSURLRequestAttribution)value { STATE.attribution = value; }
- (void)setRequiresDNSSECValidation:(BOOL)value { STATE.dnssec = value; }
- (void)setAllowsPersistentDNS:(BOOL)value { STATE.persistentDNS = value; }
- (void)setCookiePartitionIdentifier:(NSString *)value { STATE.partition = value; }
- (void)setHTTPMethod:(NSString *)value { STATE.method = value ? CFNCanonicalMethod(value) : nil; }
/// QUIRK: this adds the fields to those that are there. Observed on macOS 27.0; the public test pins it.
- (void)setAllHTTPHeaderFields:(NSDictionary<NSString *, NSString *> *)value {
    [value enumerateKeysAndObjectsUsingBlock:^(NSString *name, NSString *text, BOOL *stop) { [STATE setField:name to:text]; }];
}
- (void)setValue:(NSString *)value forHTTPHeaderField:(NSString *)field { if (field) [STATE setField:field to:value]; }
- (void)addValue:(NSString *)value forHTTPHeaderField:(NSString *)field {
    if (!field || !value) return;
    NSString *old = [self valueForHTTPHeaderField:field];
    [STATE setField:field to:old ? [NSString stringWithFormat:@"%@,%@", old, value] : value];
}
/// The body is data or a stream: setting one takes the other away.
- (void)setHTTPBody:(NSData *)value { STATE.body = value; STATE.stream = nil; STATE.streamWasTaken = NO; }
- (void)setHTTPBodyStream:(NSInputStream *)value { STATE.stream = value; STATE.body = nil; STATE.streamWasTaken = NO; }
- (void)setHTTPShouldHandleCookies:(BOOL)value { STATE.cookies = value; }
- (void)setHTTPShouldUsePipelining:(BOOL)value { STATE.pipelining = value; }
@end
