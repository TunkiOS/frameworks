#import "Internal.h"
#import <Network/Network.h>
#import <arpa/inet.h>

__asm__(".linker_option \"-framework\", \"Network\"");
__asm__(".linker_option \"-framework\", \"Security\"");

dispatch_queue_t CFNQueue(void) {
    static dispatch_queue_t queue;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ queue = dispatch_queue_create("URL loading", DISPATCH_QUEUE_SERIAL); });
    return queue;
}

/// The error of a load for one of Network's.
static NSError *Error(nw_error_t error) {
    if (!error) return nil;
    int code = nw_error_get_error_code(error);
    NSError *cause = (__bridge_transfer NSError *)nw_error_copy_cf_error(error);
    switch (nw_error_get_error_domain(error)) {
        case nw_error_domain_dns: return CFNError(NSURLErrorCannotFindHost, nil, cause);
        case nw_error_domain_tls: return CFNError(NSURLErrorSecureConnectionFailed, nil, cause);
        case nw_error_domain_posix:
            if (code == ETIMEDOUT) return CFNError(NSURLErrorTimedOut, nil, cause);
            if (code == ENETDOWN || code == ENETUNREACH) return CFNError(NSURLErrorNotConnectedToInternet, nil, cause);
            if (code == ECONNREFUSED || code == EHOSTUNREACH || code == EHOSTDOWN || code == EADDRNOTAVAIL) return CFNError(NSURLErrorCannotConnectToHost, nil, cause);
            return CFNError(NSURLErrorNetworkConnectionLost, nil, cause);
        default: return CFNError(NSURLErrorNetworkConnectionLost, nil, cause);
    }
}

static NSData *Bytes(dispatch_data_t data) {
    if (!data) return nil;
    NSMutableData *bytes = [NSMutableData dataWithCapacity:dispatch_data_get_size(data)];
    dispatch_data_apply(data, ^bool(dispatch_data_t region, size_t offset, const void *buffer, size_t size) { [bytes appendBytes:buffer length:size]; return true; });
    return bytes;
}

void CFNEvaluateTrust(SecTrustRef trust, void (^answer)(NSError *error)) {
    id kept = (__bridge id)trust;
    dispatch_queue_t queue = dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0);
    // The system may ask the certificate's issuer, which takes time.
    dispatch_async(queue, ^{
        CFErrorRef error = NULL;
        bool isTrusted = SecTrustEvaluateWithError((__bridge SecTrustRef)kept, &error);
        NSError *cause = (__bridge_transfer NSError *)error;
        dispatch_async(CFNQueue(), ^{ answer(isTrusted ? nil : cause ?: [NSError errorWithDomain:NSOSStatusErrorDomain code:errSecNotTrusted userInfo:nil]); });
    });
}

NSError *CFNTrustError(NSError *cause, NSURL *url, SecTrustRef trust) {
    NSInteger code = cause.code == errSecCertificateExpired ? NSURLErrorServerCertificateHasBadDate : cause.code == errSecCertificateNotValidYet ? NSURLErrorServerCertificateNotYetValid : NSURLErrorServerCertificateUntrusted;
    NSMutableDictionary *info = [CFNError(code, url, cause).userInfo mutableCopy];
    info[NSURLErrorFailingURLPeerTrustErrorKey] = (__bridge id)trust;
    NSArray *chain = (__bridge_transfer NSArray *)SecTrustCopyCertificateChain(trust);
    // QUIRK: these keys and the question come with every refusal. Observed on macOS 27.0; it needs a server with TLS, so no test pins it.
    if (chain) info[@"NSErrorPeerCertificateChainKey"] = chain;
    info[@"NSErrorClientCertificateStateKey"] = @0;
    info[NSLocalizedRecoverySuggestionErrorKey] = @"Would you like to connect to the server anyway?";
    if (code == NSURLErrorServerCertificateUntrusted) {
        info[NSLocalizedDescriptionKey] = [NSString stringWithFormat:@"The certificate for this server is invalid. You might be connecting to a server that is pretending to be “%@” which could put your confidential information at risk.", url.host];
    }
    return [NSError errorWithDomain:NSURLErrorDomain code:code userInfo:info];
}

NSInteger CFNPort(NSURL *url) { return url.port ? url.port.integerValue : [@[@"https", @"wss"] containsObject:url.scheme.lowercaseString ?: @""] ? 443 : 80; }

void CFNSetChallenges(CFNTransport *transport, NSURL *url, NSInteger port, NSInteger cancelledCode, void (^ask)(NSURLProtectionSpace *, CFNChallengeAnswer)) {
    __weak CFNTransport *weakTransport = transport;
    transport.trustHandler = ^(SecTrustRef trust, void (^answer)(BOOL)) {
        id kept = (__bridge id)trust;
        ask([[NSURLProtectionSpace alloc] cfn_initWithHost:url.host port:port protocol:NSURLProtectionSpaceHTTPS method:NSURLAuthenticationMethodServerTrust trust:trust names:nil], ^(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential) {
            if (disposition == NSURLSessionAuthChallengeUseCredential && credential) { answer(YES); return; }
            if (disposition == NSURLSessionAuthChallengeCancelAuthenticationChallenge) {
                weakTransport.refusal = CFNError(cancelledCode, url, nil);
                answer(NO);
                return;
            }
            CFNEvaluateTrust((__bridge SecTrustRef)kept, ^(NSError *error) {
                if (error) weakTransport.refusal = CFNTrustError(error, url, (__bridge SecTrustRef)kept);
                answer(error == nil);
            });
        });
    };
    transport.identityHandler = ^(NSArray<NSData *> *names, void (^answer)(NSURLCredential *)) {
        ask([[NSURLProtectionSpace alloc] cfn_initWithHost:url.host port:port protocol:NSURLProtectionSpaceHTTPS method:NSURLAuthenticationMethodClientCertificate trust:NULL names:names], ^(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *credential) {
            if (disposition == NSURLSessionAuthChallengeCancelAuthenticationChallenge) weakTransport.refusal = CFNError(cancelledCode, url, nil);
            answer(disposition == NSURLSessionAuthChallengeUseCredential ? credential : nil);
        });
    };
}

@interface CFNTransport ()
@property (strong, readwrite) NSDate *started, *resolved, *connected, *ready;
@property (copy, readwrite) NSString *localAddress, *remoteAddress;
@property (copy, readwrite) NSNumber *localPort, *remotePort, *tlsVersion, *tlsCipher;
@property (readwrite) BOOL isExpensive, isConstrained, isCellular;
@end

@implementation CFNTransport {
    nw_connection_t _connection;
    void (^_opened)(NSError *);
    void (^_receiver)(NSData *, NSError *);
    BOOL _isReceiving, _isAtEnd, _waits;
    NSData *_early;
    NSError *_failure;
}

- (instancetype)initWithHost:(NSString *)host port:(NSInteger)port isSecure:(BOOL)isSecure request:(NSURLRequest *)request context:(CFNContext *)context {
    if (!(self = [super init])) return nil;
    NSURLSessionConfiguration *settings = context.configuration;
    // The connection holds these blocks, and this object the connection.
    __weak CFNTransport *weakSelf = self;
    nw_parameters_configure_protocol_block_t tls = NW_PARAMETERS_DISABLE_PROTOCOL;
    if (isSecure) tls = ^(nw_protocol_options_t options) {
        sec_protocol_options_t security = nw_tls_copy_sec_protocol_options(options);
        sec_protocol_options_set_min_tls_protocol_version(security, settings.TLSMinimumSupportedProtocolVersion);
        sec_protocol_options_set_max_tls_protocol_version(security, settings.TLSMaximumSupportedProtocolVersion);
        sec_protocol_options_add_tls_application_protocol(security, "http/1.1");
        sec_protocol_options_set_verify_block(security, ^(sec_protocol_metadata_t metadata, sec_trust_t trust, sec_protocol_verify_complete_t complete) {
            id reference = (__bridge_transfer id)sec_trust_copy_ref(trust);
            CFNTransport *self = weakSelf;
            if (self.trustHandler) self.trustHandler((__bridge SecTrustRef)reference, ^(BOOL isTrusted) { complete(isTrusted); });
            else CFNEvaluateTrust((__bridge SecTrustRef)reference, ^(NSError *error) { complete(error == nil); });
        }, CFNQueue());
        sec_protocol_options_set_challenge_block(security, ^(sec_protocol_metadata_t metadata, sec_protocol_challenge_complete_t complete) {
            NSMutableArray<NSData *> *names = [NSMutableArray array];
            sec_protocol_metadata_access_distinguished_names(metadata, ^(dispatch_data_t name) { [names addObject:Bytes(name)]; });
            CFNTransport *self = weakSelf;
            if (!self.identityHandler) { complete(nil); return; }
            self.identityHandler(names, ^(NSURLCredential *credential) {
                if (!credential.identity) { complete(nil); return; }
                complete(credential.certificates.count ? sec_identity_create_with_certificates(credential.identity, (__bridge CFArrayRef)credential.certificates) : sec_identity_create(credential.identity));
            });
        }, CFNQueue());
    };
    nw_parameters_t parameters = nw_parameters_create_secure_tcp(tls, ^(nw_protocol_options_t options) { nw_tcp_options_set_no_delay(options, true); });
    if (!settings.allowsCellularAccess || (request && !request.allowsCellularAccess)) nw_parameters_prohibit_interface_type(parameters, nw_interface_type_cellular);
    nw_parameters_set_prohibit_expensive(parameters, !settings.allowsExpensiveNetworkAccess || (request && !request.allowsExpensiveNetworkAccess));
    nw_parameters_set_prohibit_constrained(parameters, !settings.allowsConstrainedNetworkAccess || (request && !request.allowsConstrainedNetworkAccess));
    _waits = settings.waitsForConnectivity;
    NSString *name = [host hasPrefix:@"["] ? [host substringWithRange:NSMakeRange(1, host.length - 2)] : host;
    _connection = nw_connection_create(nw_endpoint_create_host(name.UTF8String, [NSString stringWithFormat:@"%ld", (long)port].UTF8String), parameters);
    nw_connection_set_queue(_connection, CFNQueue());
    return self;
}

- (void)dealloc { nw_connection_cancel(_connection); }

- (void)openWithHandler:(void (^)(NSError *))handler {
    _opened = [handler copy];
    self.started = NSDate.date;
    __weak CFNTransport *weakSelf = self;
    nw_connection_set_state_changed_handler(_connection, ^(nw_connection_state_t state, nw_error_t error) { [weakSelf changedTo:state error:error]; });
    nw_connection_start(_connection);
}

- (void)changedTo:(nw_connection_state_t)state error:(nw_error_t)error {
    NSError *failure = nil;
    switch (state) {
        case nw_connection_state_preparing: return;
        case nw_connection_state_waiting:
            // Network would try again when the network changes; a load only does if it was told to.
            if (_waits && !self.refusal && nw_error_get_error_domain(error) != nw_error_domain_tls) { if (self.waitingHandler) self.waitingHandler(); return; }
            failure = Error(error);
            break;
        case nw_connection_state_ready: [self opened]; break;
        case nw_connection_state_failed: failure = Error(error) ?: CFNError(NSURLErrorNetworkConnectionLost, nil, nil); break;
        case nw_connection_state_cancelled: failure = CFNError(NSURLErrorCancelled, nil, nil); break;
        default: return;
    }
    if (failure) {
        _failure = self.refusal ?: failure;
        _isClosed = YES;
        nw_connection_cancel(_connection);
    }
    void (^handler)(NSError *) = _opened;
    _opened = nil;
    if (handler) handler(_failure);
}

static void ReadEndpoint(nw_endpoint_t endpoint, NSString **address, NSNumber **port) {
    if (!endpoint || nw_endpoint_get_type(endpoint) != nw_endpoint_type_address) return;
    char *text = nw_endpoint_copy_address_string(endpoint);
    if (text) *address = @(text);
    free(text);
    *port = @(nw_endpoint_get_port(endpoint));
}

- (void)opened {
    self.ready = NSDate.date;
    NSString *address = nil;
    NSNumber *port = nil;
    nw_path_t path = nw_connection_copy_current_path(_connection);
    if (path) {
        ReadEndpoint(nw_path_copy_effective_local_endpoint(path), &address, &port);
        self.localAddress = address; self.localPort = port;
        address = nil; port = nil;
        ReadEndpoint(nw_path_copy_effective_remote_endpoint(path), &address, &port);
        self.remoteAddress = address; self.remotePort = port;
        self.isExpensive = nw_path_is_expensive(path);
        self.isConstrained = nw_path_is_constrained(path);
        self.isCellular = nw_path_uses_interface_type(path, nw_interface_type_cellular);
    }
    nw_protocol_metadata_t tls = nw_connection_copy_protocol_metadata(_connection, nw_protocol_copy_tls_definition());
    if (tls) {
        sec_protocol_metadata_t security = nw_tls_copy_sec_protocol_metadata(tls);
        self.tlsVersion = @(sec_protocol_metadata_get_negotiated_tls_protocol_version(security));
        self.tlsCipher = @(sec_protocol_metadata_get_negotiated_tls_ciphersuite(security));
    }
    nw_connection_access_establishment_report(_connection, CFNQueue(), ^(nw_establishment_report_t report) {
        if (!report) return;
        __block NSTimeInterval lookup = 0, handshake = 0;
        nw_establishment_report_enumerate_resolutions(report, ^bool(nw_report_resolution_source_t source, uint64_t milliseconds, uint32_t count, nw_endpoint_t endpoint, nw_endpoint_t preferred) { lookup += milliseconds / 1000.0; return true; });
        nw_establishment_report_enumerate_protocols(report, ^bool(nw_protocol_definition_t protocol, uint64_t milliseconds, uint64_t roundTrip) {
            if (nw_protocol_definition_is_equal(protocol, nw_protocol_copy_tls_definition())) handshake = milliseconds / 1000.0;
            return true;
        });
        self.resolved = [self.started dateByAddingTimeInterval:lookup];
        self.connected = [self.ready dateByAddingTimeInterval:-handshake];
    });
}

- (void)send:(NSData *)data isLast:(BOOL)isLast handler:(void (^)(NSError *))handler {
    if (_failure) { handler(_failure); return; }
    dispatch_data_t bytes = data ? dispatch_data_create(data.bytes, data.length, CFNQueue(), DISPATCH_DATA_DESTRUCTOR_DEFAULT) : nil;
    nw_connection_send(_connection, bytes, isLast ? NW_CONNECTION_FINAL_MESSAGE_CONTEXT : NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, isLast || !data ? isLast : false, ^(nw_error_t error) { handler(Error(error)); });
}

/// There is one receiver. When a connection goes from one request to the next, a read may still be going on from the first; what it
/// gets is for whoever is the receiver then.
- (void)receiveWithHandler:(void (^)(NSData *, NSError *))handler {
    _receiver = [handler copy];
    if (!handler) return;
    if (_early || _isAtEnd || _failure) {
        NSData *early = _early;
        _early = nil;
        [self give:early error:early || _isAtEnd ? nil : _failure];
        return;
    }
    if (_isReceiving) return;
    _isReceiving = YES;
    __weak CFNTransport *weakSelf = self;
    nw_connection_receive(_connection, 1, 65536, ^(dispatch_data_t content, nw_content_context_t context, bool isComplete, nw_error_t error) { [weakSelf received:Bytes(content) isAtEnd:isComplete error:error]; });
}
- (void)received:(NSData *)data isAtEnd:(BOOL)isAtEnd error:(nw_error_t)error {
    _isReceiving = NO;
    _isAtEnd = isAtEnd;
    if (error && !_isAtEnd) { _failure = _failure ?: Error(error); _isClosed = YES; }
    if (!_receiver) { _early = data; return; }
    [self give:data error:data ? nil : _isAtEnd ? nil : _failure];
}
- (void)give:(NSData *)data error:(NSError *)error {
    void (^receiver)(NSData *, NSError *) = _receiver;
    _receiver = nil;
    receiver(data.length ? data : nil, error);
}

- (void)close {
    if (_isClosed) return;
    _isClosed = YES;
    _failure = _failure ?: CFNError(NSURLErrorCancelled, nil, nil);
    self.trustHandler = nil;
    self.identityHandler = nil;
    self.waitingHandler = nil;
    _receiver = nil;
    _opened = nil;
    nw_connection_cancel(_connection);
}
@end

/// The connections to one server.
HIDDEN @interface CFNServer : NSObject {
@public
    NSInteger _turns;
    NSMutableArray<CFNTransport *> *_idle;
    NSMutableArray<void (^)(void)> *_waiting;
}
@end
@implementation CFNServer
- (instancetype)init {
    if ((self = [super init])) { _idle = [NSMutableArray array]; _waiting = [NSMutableArray array]; }
    return self;
}
@end

@implementation CFNContext {
    NSMutableDictionary<NSString *, CFNServer *> *_servers;
    /// For each origin, what worked: `folder`, `challenge`, `credential` and how often it was used.
    NSMutableDictionary<NSString *, NSMutableDictionary *> *_passwords;
}
- (instancetype)initWithConfiguration:(NSURLSessionConfiguration *)configuration {
    if ((self = [super init])) {
        _configuration = configuration;
        _servers = [NSMutableDictionary dictionary];
        _passwords = [NSMutableDictionary dictionary];
    }
    return self;
}
+ (CFNContext *)sharedContext {
    static CFNContext *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        shared = [[CFNContext alloc] initWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration];
        shared.usesRegisteredClasses = YES;
    });
    return shared;
}

- (dispatch_block_t)takeConnectionTo:(NSString *)origin isFresh:(BOOL)isFresh handler:(void (^)(CFNTransport *))handler {
    CFNServer *server = _servers[origin] ?: (_servers[origin] = [CFNServer new]);
    __block BOOL isCancelled = NO;
    void (^turn)(void) = ^{
        if (isCancelled) { [self endTurn:origin keeping:nil]; return; }
        CFNTransport *idle = nil;
        while (!isFresh && !idle && server->_idle.count) {
            idle = server->_idle.lastObject;
            [server->_idle removeLastObject];
            if (idle.isClosed) idle = nil;
        }
        [idle receiveWithHandler:nil];
        handler(idle);
    };
    if (server->_turns < MAX(1, self.configuration.HTTPMaximumConnectionsPerHost)) { server->_turns++; turn(); } else [server->_waiting addObject:turn];
    return ^{ isCancelled = YES; };
}
- (void)endTurn:(NSString *)origin keeping:(CFNTransport *)transport {
    CFNServer *server = _servers[origin];
    if (transport && !transport.isClosed) {
        [server->_idle addObject:transport];
        // A server that has had enough closes the connection, and one that says something unasked can't be trusted with the next request.
        __weak CFNTransport *weakTransport = transport;
        __weak CFNServer *weakServer = server;
        dispatch_block_t drop = ^{
            CFNServer *server = weakServer;
            CFNTransport *transport = weakTransport;
            if (!transport || !server || ![server->_idle containsObject:transport]) return;
            [server->_idle removeObject:transport];
            [transport close];
        };
        [transport receiveWithHandler:^(NSData *data, NSError *error) { drop(); }];
        NSInteger uses = transport.uses;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 60 * NSEC_PER_SEC), CFNQueue(), ^{ if (weakTransport.uses == uses) drop(); });
    }
    if (server->_waiting.count == 0) { server->_turns--; return; }
    void (^next)(void) = server->_waiting.firstObject;
    [server->_waiting removeObjectAtIndex:0];
    next();
}
- (void)closeConnections {
    for (CFNServer *server in _servers.allValues) {
        for (CFNTransport *transport in server->_idle) [transport close];
        [server->_idle removeAllObjects];
    }
}

- (NSString *)authorizationForURL:(NSURL *)url method:(NSString *)method {
    NSMutableDictionary *entry = _passwords[CFNOrigin(url)];
    NSString *path = url.path.length ? url.path : @"/";
    if (!entry || ![path hasPrefix:entry[@"folder"]]) return nil;
    entry[@"count"] = @([entry[@"count"] integerValue] + 1);
    NSURLCredential *credential = entry[@"credential"];
    return CFNAnswerChallenge(entry[@"challenge"], credential.user, credential.password ?: @"", method, url, [entry[@"count"] integerValue]);
}
- (void)rememberChallenge:(NSDictionary *)challenge credential:(NSURLCredential *)credential forURL:(NSURL *)url {
    NSString *folder = url.path.length ? url.path : @"/";
    if (![folder hasSuffix:@"/"]) folder = folder.stringByDeletingLastPathComponent;
    if (![folder hasSuffix:@"/"]) folder = [folder stringByAppendingString:@"/"];
    _passwords[CFNOrigin(url)] = [@{@"folder": folder, @"challenge": challenge, @"credential": credential, @"count": @1} mutableCopy];
}
- (void)forgetPasswords { [_passwords removeAllObjects]; }
@end
