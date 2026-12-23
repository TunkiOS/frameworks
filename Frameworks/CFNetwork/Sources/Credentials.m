#import "Internal.h"

#define SAME(a, b) ((a) == (b) || [(a) isEqual:(b)])

HIDDEN @interface NSURLProtectionSpaceInternal : NSObject
@property (copy) NSString *host, *protocol, *realm, *method;
@property NSInteger port;
@property BOOL isProxy;
@property (copy) NSArray<NSData *> *names;
@property (strong) id trust;
@end
@implementation NSURLProtectionSpaceInternal
@end

@implementation NSURLProtectionSpace
- (instancetype)initWithHost:(NSString *)host port:(NSInteger)port protocol:(NSString *)protocol realm:(NSString *)realm authenticationMethod:(NSString *)authenticationMethod {
    if ((self = [super init])) {
        _internal = [NSURLProtectionSpaceInternal new];
        _internal.host = host;
        _internal.port = port;
        _internal.protocol = protocol;
        _internal.realm = realm;
        _internal.method = authenticationMethod ?: NSURLAuthenticationMethodDefault;
    }
    return self;
}
- (instancetype)initWithProxyHost:(NSString *)host port:(NSInteger)port type:(NSString *)type realm:(NSString *)realm authenticationMethod:(NSString *)authenticationMethod {
    if ((self = [self initWithHost:host port:port protocol:type realm:realm authenticationMethod:authenticationMethod])) _internal.isProxy = YES;
    return self;
}
- (instancetype)cfn_initWithHost:(NSString *)host port:(NSInteger)port protocol:(NSString *)protocol method:(NSString *)method trust:(SecTrustRef)trust names:(NSArray<NSData *> *)names {
    if ((self = [self initWithHost:host port:port protocol:protocol realm:nil authenticationMethod:method])) {
        _internal.trust = (__bridge id)trust;
        _internal.names = names;
    }
    return self;
}
- (NSString *)realm { return _internal.realm; }
/// Whether a password can't be read on its way: the connection is encrypted, or the method doesn't send it.
- (BOOL)receivesCredentialSecurely {
    return [self.protocol isEqual:NSURLProtectionSpaceHTTPS]
        || [@[NSURLAuthenticationMethodHTTPDigest, NSURLAuthenticationMethodNTLM, NSURLAuthenticationMethodNegotiate, NSURLAuthenticationMethodClientCertificate, NSURLAuthenticationMethodServerTrust] containsObject:self.authenticationMethod];
}
- (BOOL)isProxy { return _internal.isProxy; }
- (NSString *)host { return _internal.host; }
- (NSInteger)port { return _internal.port; }
- (NSString *)proxyType { return _internal.isProxy ? _internal.protocol : nil; }
- (NSString *)protocol { return _internal.protocol; }
- (NSString *)authenticationMethod { return _internal.method; }
- (NSArray<NSData *> *)distinguishedNames { return _internal.names; }
- (SecTrustRef)serverTrust { return (__bridge SecTrustRef)_internal.trust; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:NSURLProtectionSpace.class]) return NO;
    NSURLProtectionSpace *other = object;
    return SAME(self.host, other.host) && self.port == other.port && SAME(self.protocol, other.protocol) && SAME(self.realm, other.realm)
        && SAME(self.authenticationMethod, other.authenticationMethod) && self.isProxy == other.isProxy;
}
- (NSUInteger)hash { return self.host.hash ^ self.realm.hash ^ (NSUInteger)self.port; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p>: Host:%@, Server:%@, Auth-Scheme:%@, Realm:%@, Port:%ld, Proxy:%@, Proxy-Type:%@", self.class, self,
        self.host, self.protocol, self.authenticationMethod, self.realm, (long)self.port, self.isProxy ? @"YES" : @"NO", self.proxyType];
}
+ (BOOL)supportsSecureCoding { return YES; }
/// A server's trust isn't archived: it is for one connection.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.host forKey:@"host"];
    [coder encodeInteger:self.port forKey:@"port"];
    [coder encodeObject:self.protocol forKey:@"protocol"];
    [coder encodeObject:self.realm forKey:@"realm"];
    [coder encodeObject:self.authenticationMethod forKey:@"method"];
    [coder encodeBool:self.isProxy forKey:@"proxy"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [self initWithHost:[coder decodeObjectOfClass:NSString.class forKey:@"host"] port:[coder decodeIntegerForKey:@"port"] protocol:[coder decodeObjectOfClass:NSString.class forKey:@"protocol"]
        realm:[coder decodeObjectOfClass:NSString.class forKey:@"realm"] authenticationMethod:[coder decodeObjectOfClass:NSString.class forKey:@"method"]];
    _internal.isProxy = [coder decodeBoolForKey:@"proxy"];
    return self;
}
@end

HIDDEN @interface NSURLCredentialInternal : NSObject
@property (copy) NSString *user, *password;
@property NSURLCredentialPersistence persistence;
@property (strong) id identity, trust;
@property (copy) NSArray *certificates;
@end
@implementation NSURLCredentialInternal
@end

@implementation NSURLCredential
- (instancetype)init {
    if ((self = [super init])) _internal = [NSURLCredentialInternal new];
    return self;
}
- (instancetype)initWithUser:(NSString *)user password:(NSString *)password persistence:(NSURLCredentialPersistence)persistence {
    if ((self = [self init])) {
        _internal.user = user;
        _internal.password = password;
        _internal.persistence = persistence;
    }
    return self;
}
+ (NSURLCredential *)credentialWithUser:(NSString *)user password:(NSString *)password persistence:(NSURLCredentialPersistence)persistence {
    return [[self alloc] initWithUser:user password:password persistence:persistence];
}
- (instancetype)initWithIdentity:(SecIdentityRef)identity certificates:(NSArray *)certArray persistence:(NSURLCredentialPersistence)persistence {
    if ((self = [self init])) {
        _internal.identity = (__bridge id)identity;
        _internal.certificates = certArray;
        _internal.persistence = persistence;
    }
    return self;
}
+ (NSURLCredential *)credentialWithIdentity:(SecIdentityRef)identity certificates:(NSArray *)certArray persistence:(NSURLCredentialPersistence)persistence {
    return [[self alloc] initWithIdentity:identity certificates:certArray persistence:persistence];
}
- (instancetype)initWithTrust:(SecTrustRef)trust {
    if ((self = [self init])) {
        _internal.trust = (__bridge id)trust;
        _internal.persistence = NSURLCredentialPersistenceForSession;
    }
    return self;
}
+ (NSURLCredential *)credentialForTrust:(SecTrustRef)trust { return [[self alloc] initWithTrust:trust]; }
- (id)cfn_trust { return _internal.trust; }
- (NSURLCredentialPersistence)persistence { return _internal.persistence; }
- (NSString *)user { return _internal.user; }
- (NSString *)password { return _internal.password; }
- (BOOL)hasPassword { return _internal.password != nil; }
- (SecIdentityRef)identity { return (__bridge SecIdentityRef)_internal.identity; }
- (NSArray *)certificates { return _internal.certificates; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:NSURLCredential.class]) return NO;
    NSURLCredential *other = object;
    return SAME(self.user, other.user) && SAME(self.password, other.password) && self.persistence == other.persistence
        && SAME((__bridge id)self.identity, (__bridge id)other.identity) && SAME(self.certificates, other.certificates) && SAME(_internal.trust, other.cfn_trust);
}
- (NSUInteger)hash { return self.user.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p>: %@", self.class, self, self.user]; }
+ (BOOL)supportsSecureCoding { return YES; }
/// Names and passwords are archived; identities and trusts aren't.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.user forKey:@"user"];
    [coder encodeObject:self.password forKey:@"password"];
    [coder encodeInteger:self.persistence forKey:@"persistence"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithUser:[coder decodeObjectOfClass:NSString.class forKey:@"user"] password:[coder decodeObjectOfClass:NSString.class forKey:@"password"] persistence:[coder decodeIntegerForKey:@"persistence"]];
}
@end

HIDDEN @interface NSURLCredentialStorageInternal : NSObject
@property (strong) NSMutableDictionary<NSURLProtectionSpace *, NSMutableDictionary<NSString *, NSURLCredential *> *> *spaces;
@property (strong) NSMutableDictionary<NSURLProtectionSpace *, NSURLCredential *> *defaults;
@end
@implementation NSURLCredentialStorageInternal
@end

/// The storage is in memory: nothing is read from the keychain or written there.
@implementation NSURLCredentialStorage
- (instancetype)init {
    if ((self = [super init])) {
        _internal = [NSURLCredentialStorageInternal new];
        _internal.spaces = [NSMutableDictionary dictionary];
        _internal.defaults = [NSMutableDictionary dictionary];
    }
    return self;
}
+ (instancetype)cfn_ephemeralStorage { return [NSURLCredentialStorage new]; }
+ (NSURLCredentialStorage *)sharedCredentialStorage {
    static NSURLCredentialStorage *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [NSURLCredentialStorage new]; });
    return shared;
}
- (void)cfn_removeAll {
    @synchronized (_internal) { [_internal.spaces removeAllObjects]; [_internal.defaults removeAllObjects]; }
}
- (NSDictionary<NSString *, NSURLCredential *> *)credentialsForProtectionSpace:(NSURLProtectionSpace *)space { @synchronized (_internal) { return [_internal.spaces[space] copy]; } }
- (NSDictionary<NSURLProtectionSpace *, NSDictionary<NSString *, NSURLCredential *> *> *)allCredentials {
    @synchronized (_internal) {
        NSMutableDictionary *all = [NSMutableDictionary dictionary];
        [_internal.spaces enumerateKeysAndObjectsUsingBlock:^(NSURLProtectionSpace *space, NSMutableDictionary *credentials, BOOL *stop) { all[space] = [credentials copy]; }];
        return all;
    }
}
/// QUIRK: the credential becomes the space's default if there is none, and one that isn't to be kept isn't stored. Observed on macOS
/// 27.0; the public test pins it.
- (void)setCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space {
    if (!credential.user || credential.persistence == NSURLCredentialPersistenceNone) return;
    @synchronized (_internal) {
        if (!_internal.spaces[space]) _internal.spaces[space] = [NSMutableDictionary dictionary];
        NSURLCredential *old = _internal.spaces[space][credential.user];
        _internal.spaces[space][credential.user] = credential;
        if (!_internal.defaults[space] || _internal.defaults[space] == old) _internal.defaults[space] = credential;
    }
}
- (void)removeCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space { [self removeCredential:credential forProtectionSpace:space options:nil]; }
- (void)removeCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space options:(NSDictionary<NSString *, id> *)options {
    if (!credential.user) return;
    @synchronized (_internal) {
        [_internal.spaces[space] removeObjectForKey:credential.user];
        if (_internal.spaces[space].count == 0) [_internal.spaces removeObjectForKey:space];
        if ([_internal.defaults[space].user isEqual:credential.user]) [_internal.defaults removeObjectForKey:space];
    }
}
- (NSURLCredential *)defaultCredentialForProtectionSpace:(NSURLProtectionSpace *)space { @synchronized (_internal) { return _internal.defaults[space]; } }
- (void)setDefaultCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space {
    [self setCredential:credential forProtectionSpace:space];
    if (credential.user && credential.persistence != NSURLCredentialPersistenceNone) @synchronized (_internal) { _internal.defaults[space] = credential; }
}

// The methods for a task do the same: a storage has nothing else for one.
- (void)getCredentialsForProtectionSpace:(NSURLProtectionSpace *)protectionSpace task:(NSURLSessionTask *)task completionHandler:(void (^)(NSDictionary<NSString *, NSURLCredential *> *))completionHandler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ completionHandler([self credentialsForProtectionSpace:protectionSpace]); });
}
- (void)setCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)protectionSpace task:(NSURLSessionTask *)task { [self setCredential:credential forProtectionSpace:protectionSpace]; }
- (void)removeCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)protectionSpace options:(NSDictionary<NSString *, id> *)options task:(NSURLSessionTask *)task {
    [self removeCredential:credential forProtectionSpace:protectionSpace options:options];
}
- (void)getDefaultCredentialForProtectionSpace:(NSURLProtectionSpace *)space task:(NSURLSessionTask *)task completionHandler:(void (^)(NSURLCredential *))completionHandler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ completionHandler([self defaultCredentialForProtectionSpace:space]); });
}
- (void)setDefaultCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)protectionSpace task:(NSURLSessionTask *)task { [self setDefaultCredential:credential forProtectionSpace:protectionSpace]; }
@end

HIDDEN @interface NSURLAuthenticationChallengeInternal : NSObject
@property (strong) NSURLProtectionSpace *space;
@property (strong) NSURLCredential *credential;
@property NSInteger failures;
@property (strong) NSURLResponse *response;
@property (strong) NSError *error;
@property (strong) id<NSURLAuthenticationChallengeSender> sender;
@end
@implementation NSURLAuthenticationChallengeInternal
@end

@implementation NSURLAuthenticationChallenge
- (instancetype)initWithProtectionSpace:(NSURLProtectionSpace *)space proposedCredential:(NSURLCredential *)credential previousFailureCount:(NSInteger)previousFailureCount
    failureResponse:(NSURLResponse *)response error:(NSError *)error sender:(id<NSURLAuthenticationChallengeSender>)sender {
    if ((self = [super init])) {
        _internal = [NSURLAuthenticationChallengeInternal new];
        _internal.space = space;
        _internal.credential = credential;
        _internal.failures = previousFailureCount;
        _internal.response = response;
        _internal.error = error;
        _internal.sender = sender;
    }
    return self;
}
- (instancetype)initWithAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge sender:(id<NSURLAuthenticationChallengeSender>)sender {
    return [self initWithProtectionSpace:challenge.protectionSpace proposedCredential:challenge.proposedCredential previousFailureCount:challenge.previousFailureCount
        failureResponse:challenge.failureResponse error:challenge.error sender:sender];
}
- (NSURLProtectionSpace *)protectionSpace { return _internal.space; }
- (NSURLCredential *)proposedCredential { return _internal.credential; }
- (NSInteger)previousFailureCount { return _internal.failures; }
- (NSURLResponse *)failureResponse { return _internal.response; }
- (NSError *)error { return _internal.error; }
- (id<NSURLAuthenticationChallengeSender>)sender { return _internal.sender; }
+ (BOOL)supportsSecureCoding { return YES; }
/// An archived challenge can't be answered: it has no sender.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.protectionSpace forKey:@"space"];
    [coder encodeObject:self.proposedCredential forKey:@"credential"];
    [coder encodeInteger:self.previousFailureCount forKey:@"failures"];
    [coder encodeObject:self.failureResponse forKey:@"response"];
    [coder encodeObject:self.error forKey:@"error"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithProtectionSpace:[coder decodeObjectOfClass:NSURLProtectionSpace.class forKey:@"space"] proposedCredential:[coder decodeObjectOfClass:NSURLCredential.class forKey:@"credential"]
        previousFailureCount:[coder decodeIntegerForKey:@"failures"] failureResponse:[coder decodeObjectOfClasses:[NSSet setWithObjects:NSURLResponse.class, NSHTTPURLResponse.class, nil] forKey:@"response"]
        error:[coder decodeObjectOfClass:NSError.class forKey:@"error"] sender:(id<NSURLAuthenticationChallengeSender> _Nonnull)nil];
}
@end

@implementation CFNChallengeSender {
    void (^_handler)(NSURLSessionAuthChallengeDisposition, NSURLCredential *);
}
- (instancetype)initWithHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))handler {
    if ((self = [super init])) _handler = [handler copy];
    return self;
}
- (void)answer:(NSURLSessionAuthChallengeDisposition)disposition with:(NSURLCredential *)credential {
    void (^handler)(NSURLSessionAuthChallengeDisposition, NSURLCredential *);
    @synchronized (self) { handler = _handler; _handler = nil; }
    if (handler) dispatch_async(CFNQueue(), ^{ handler(disposition, credential); });
}
- (void)useCredential:(NSURLCredential *)credential forAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge { [self answer:NSURLSessionAuthChallengeUseCredential with:credential]; }
/// Going on without a credential is using none, which gives the program the server's refusal.
- (void)continueWithoutCredentialForAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge { [self answer:NSURLSessionAuthChallengeUseCredential with:nil]; }
- (void)cancelAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge { [self answer:NSURLSessionAuthChallengeCancelAuthenticationChallenge with:nil]; }
- (void)performDefaultHandlingForAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge { [self answer:NSURLSessionAuthChallengePerformDefaultHandling with:nil]; }
- (void)rejectProtectionSpaceAndContinueWithChallenge:(NSURLAuthenticationChallenge *)challenge { [self answer:NSURLSessionAuthChallengeRejectProtectionSpace with:nil]; }
@end
