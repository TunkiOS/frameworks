#import "Internal.h"

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@interface NSURLSessionConfiguration ()
@property (nullable, readwrite, copy) NSString *identifier;
// Not in the headers for macOS. Nothing here reads them.
/// The program that the loads are made for.
@property (nullable, copy) NSString *_sourceApplicationBundleIdentifier;
/// Where the other services that servers offer are remembered.
@property (nullable, strong) id _alternativeServicesStorage;
@end

/// The properties hold what they are given; the loads read them.
@implementation NSURLSessionConfiguration
@synthesize identifier = _identifier, requestCachePolicy = _requestCachePolicy, timeoutIntervalForRequest = _timeoutIntervalForRequest, timeoutIntervalForResource = _timeoutIntervalForResource,
    networkServiceType = _networkServiceType, allowsCellularAccess = _allowsCellularAccess, allowsExpensiveNetworkAccess = _allowsExpensiveNetworkAccess,
    allowsConstrainedNetworkAccess = _allowsConstrainedNetworkAccess, allowsUltraConstrainedNetworkAccess = _allowsUltraConstrainedNetworkAccess, requiresDNSSECValidation = _requiresDNSSECValidation,
    waitsForConnectivity = _waitsForConnectivity, discretionary = _discretionary, sharedContainerIdentifier = _sharedContainerIdentifier, sessionSendsLaunchEvents = _sessionSendsLaunchEvents,
    connectionProxyDictionary = _connectionProxyDictionary, HTTPShouldUsePipelining = _HTTPShouldUsePipelining, HTTPShouldSetCookies = _HTTPShouldSetCookies,
    HTTPCookieAcceptPolicy = _HTTPCookieAcceptPolicy, HTTPAdditionalHeaders = _HTTPAdditionalHeaders, HTTPMaximumConnectionsPerHost = _HTTPMaximumConnectionsPerHost,
    HTTPCookieStorage = _HTTPCookieStorage, URLCredentialStorage = _URLCredentialStorage, URLCache = _URLCache, shouldUseExtendedBackgroundIdleMode = _shouldUseExtendedBackgroundIdleMode,
    protocolClasses = _protocolClasses, usesClassicLoadingMode = _usesClassicLoadingMode, enablesEarlyData = _enablesEarlyData,
    TLSMinimumSupportedProtocol = _TLSMinimumSupportedProtocol, TLSMaximumSupportedProtocol = _TLSMaximumSupportedProtocol,
    TLSMinimumSupportedProtocolVersion = _TLSMinimumSupportedProtocolVersion, TLSMaximumSupportedProtocolVersion = _TLSMaximumSupportedProtocolVersion;

/// QUIRK: these are the settings of a new configuration, with the older TLS maximum unset. Observed on macOS 27.0; the public test pins
/// them.
- (instancetype)init {
    if ((self = [super init])) {
        _timeoutIntervalForRequest = 60;
        _timeoutIntervalForResource = 7 * 24 * 60 * 60;
        _allowsCellularAccess = _allowsExpensiveNetworkAccess = _allowsConstrainedNetworkAccess = _HTTPShouldSetCookies = _usesClassicLoadingMode = YES;
        _HTTPCookieAcceptPolicy = NSHTTPCookieAcceptPolicyOnlyFromMainDocumentDomain;
        _HTTPMaximumConnectionsPerHost = 6;
        _TLSMinimumSupportedProtocol = kTLSProtocol12;
        _TLSMaximumSupportedProtocol = kSSLProtocolUnknown;
        _TLSMinimumSupportedProtocolVersion = tls_protocol_version_TLSv12;
        _TLSMaximumSupportedProtocolVersion = tls_protocol_version_TLSv13;
        _protocolClasses = CFNBuiltInClasses();
        _HTTPCookieStorage = NSHTTPCookieStorage.sharedHTTPCookieStorage;
        _URLCredentialStorage = NSURLCredentialStorage.sharedCredentialStorage;
        _URLCache = NSURLCache.sharedURLCache;
    }
    return self;
}
+ (instancetype)new { return [[self alloc] init]; }
+ (NSURLSessionConfiguration *)defaultSessionConfiguration { return [NSURLSessionConfiguration new]; }
/// One whose cookies, passwords and cache are its own, in memory.
+ (NSURLSessionConfiguration *)ephemeralSessionConfiguration {
    NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration new];
    configuration.HTTPCookieStorage = [NSHTTPCookieStorage cfn_ephemeralStorage];
    configuration.URLCredentialStorage = [NSURLCredentialStorage cfn_ephemeralStorage];
    configuration.URLCache = [[NSURLCache alloc] initWithMemoryCapacity:512000 diskCapacity:0 directoryURL:nil];
    return configuration;
}
/// One for a session that goes by an identifier. Its loads run in this process, and stop with it.
+ (NSURLSessionConfiguration *)backgroundSessionConfigurationWithIdentifier:(NSString *)identifier {
    NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration new];
    configuration.identifier = identifier;
    configuration.URLCache = nil;
    configuration.waitsForConnectivity = YES;
    configuration.sessionSendsLaunchEvents = YES;
    return configuration;
}
+ (NSURLSessionConfiguration *)backgroundSessionConfiguration:(NSString *)identifier { return [self backgroundSessionConfigurationWithIdentifier:identifier]; }

- (id)copyWithZone:(NSZone *)zone {
    NSURLSessionConfiguration *copy = [NSURLSessionConfiguration new];
    copy.identifier = self.identifier;
    copy.requestCachePolicy = self.requestCachePolicy;
    copy.timeoutIntervalForRequest = self.timeoutIntervalForRequest;
    copy.timeoutIntervalForResource = self.timeoutIntervalForResource;
    copy.networkServiceType = self.networkServiceType;
    copy.allowsCellularAccess = self.allowsCellularAccess;
    copy.allowsExpensiveNetworkAccess = self.allowsExpensiveNetworkAccess;
    copy.allowsConstrainedNetworkAccess = self.allowsConstrainedNetworkAccess;
    copy->_allowsUltraConstrainedNetworkAccess = _allowsUltraConstrainedNetworkAccess;
    copy.requiresDNSSECValidation = self.requiresDNSSECValidation;
    copy.waitsForConnectivity = self.waitsForConnectivity;
    copy.discretionary = self.isDiscretionary;
    copy.sharedContainerIdentifier = self.sharedContainerIdentifier;
    copy.sessionSendsLaunchEvents = self.sessionSendsLaunchEvents;
    copy.connectionProxyDictionary = self.connectionProxyDictionary;
    copy->_TLSMinimumSupportedProtocol = _TLSMinimumSupportedProtocol;
    copy->_TLSMaximumSupportedProtocol = _TLSMaximumSupportedProtocol;
    copy->_TLSMinimumSupportedProtocolVersion = _TLSMinimumSupportedProtocolVersion;
    copy->_TLSMaximumSupportedProtocolVersion = _TLSMaximumSupportedProtocolVersion;
    copy.HTTPShouldUsePipelining = self.HTTPShouldUsePipelining;
    copy.HTTPShouldSetCookies = self.HTTPShouldSetCookies;
    copy.HTTPCookieAcceptPolicy = self.HTTPCookieAcceptPolicy;
    copy.HTTPAdditionalHeaders = self.HTTPAdditionalHeaders;
    copy.HTTPMaximumConnectionsPerHost = self.HTTPMaximumConnectionsPerHost;
    copy.HTTPCookieStorage = self.HTTPCookieStorage;
    copy.URLCredentialStorage = self.URLCredentialStorage;
    copy.URLCache = self.URLCache;
    copy.shouldUseExtendedBackgroundIdleMode = self.shouldUseExtendedBackgroundIdleMode;
    copy.protocolClasses = self.protocolClasses;
    copy->_usesClassicLoadingMode = _usesClassicLoadingMode;
    copy->_enablesEarlyData = _enablesEarlyData;
    // QUIRK: a copy has no multipath type. Observed on macOS 27.0; the public test pins it.
    copy._sourceApplicationBundleIdentifier = self._sourceApplicationBundleIdentifier;
    copy._alternativeServicesStorage = self._alternativeServicesStorage;
    return copy;
}

// The older names of the TLS versions, and the newer: setting one sets the other.
static tls_protocol_version_t Version(SSLProtocol protocol, tls_protocol_version_t other) {
    switch (protocol) {
        case kTLSProtocol1: return tls_protocol_version_TLSv10;
        case kTLSProtocol11: return tls_protocol_version_TLSv11;
        case kTLSProtocol12: return tls_protocol_version_TLSv12;
        case kTLSProtocol13: return tls_protocol_version_TLSv13;
        default: return other;
    }
}
static SSLProtocol OldVersion(tls_protocol_version_t version) {
    switch (version) {
        case tls_protocol_version_TLSv10: return kTLSProtocol1;
        case tls_protocol_version_TLSv11: return kTLSProtocol11;
        case tls_protocol_version_TLSv12: return kTLSProtocol12;
        case tls_protocol_version_TLSv13: return kTLSProtocol13;
        default: return kSSLProtocolUnknown;
    }
}
- (SSLProtocol)TLSMinimumSupportedProtocol { return _TLSMinimumSupportedProtocol; }
- (void)setTLSMinimumSupportedProtocol:(SSLProtocol)value { _TLSMinimumSupportedProtocol = value; _TLSMinimumSupportedProtocolVersion = Version(value, tls_protocol_version_TLSv12); }
- (SSLProtocol)TLSMaximumSupportedProtocol { return _TLSMaximumSupportedProtocol; }
- (void)setTLSMaximumSupportedProtocol:(SSLProtocol)value { _TLSMaximumSupportedProtocol = value; _TLSMaximumSupportedProtocolVersion = Version(value, tls_protocol_version_TLSv13); }
- (tls_protocol_version_t)TLSMinimumSupportedProtocolVersion { return _TLSMinimumSupportedProtocolVersion; }
- (void)setTLSMinimumSupportedProtocolVersion:(tls_protocol_version_t)value { _TLSMinimumSupportedProtocolVersion = value; _TLSMinimumSupportedProtocol = OldVersion(value); }
- (tls_protocol_version_t)TLSMaximumSupportedProtocolVersion { return _TLSMaximumSupportedProtocolVersion; }
- (void)setTLSMaximumSupportedProtocolVersion:(tls_protocol_version_t)value { _TLSMaximumSupportedProtocolVersion = value; _TLSMaximumSupportedProtocol = OldVersion(value); }
@end
