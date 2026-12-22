#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFArray.h>
#include <Security/SecProtocolOptions.h>
#include <Security/CipherSuite.h>
#include <Security/SecTrust.h>
#include <Security/SecBase.h>
#include <sys/types.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct SSLContext;
struct __attribute__((objc_bridge(id))) SSLContext;
typedef struct SSLContext *SSLContextRef;
typedef const void *SSLConnectionRef;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SSLSessionOption : int;
typedef enum SSLSessionOption SSLSessionOption;

enum SSLSessionOption : int {
    kSSLSessionOptionBreakOnServerAuth API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 0,
    kSSLSessionOptionBreakOnCertRequested API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 1,
    kSSLSessionOptionBreakOnClientAuth API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 2,
    kSSLSessionOptionFalseStart API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 3,
    kSSLSessionOptionSendOneByteRecord API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 4,
    kSSLSessionOptionAllowServerIdentityChange API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 5,
    kSSLSessionOptionFallback API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 6,
    kSSLSessionOptionBreakOnClientHello API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 7,
    kSSLSessionOptionAllowRenegotiation API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 8,
    kSSLSessionOptionEnableSessionTickets API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 9
};
#else
typedef int SSLSessionOption;

enum {
    kSSLSessionOptionBreakOnServerAuth API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 0,
    kSSLSessionOptionBreakOnCertRequested API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 1,
    kSSLSessionOptionBreakOnClientAuth API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 2,
    kSSLSessionOptionFalseStart API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 3,
    kSSLSessionOptionSendOneByteRecord API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 4,
    kSSLSessionOptionAllowServerIdentityChange API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 5,
    kSSLSessionOptionFallback API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 6,
    kSSLSessionOptionBreakOnClientHello API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 7,
    kSSLSessionOptionAllowRenegotiation API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 8,
    kSSLSessionOptionEnableSessionTickets API_DEPRECATED("No longer supported.", macos(10.2, 10.15)) = 9
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(closed))) SSLSessionState : int;
typedef enum SSLSessionState SSLSessionState;

enum SSLSessionState : int {
    kSSLIdle API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLHandshake API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLConnected API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClosed API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLAborted API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#else
typedef int SSLSessionState;

enum {
    kSSLIdle API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLHandshake API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLConnected API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClosed API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLAborted API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SSLClientCertificateState : int;
typedef enum SSLClientCertificateState SSLClientCertificateState;

enum SSLClientCertificateState : int {
    kSSLClientCertNone API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientCertRequested API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientCertSent API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientCertRejected API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#else
typedef int SSLClientCertificateState;

enum {
    kSSLClientCertNone API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientCertRequested API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientCertSent API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientCertRejected API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#endif
typedef OSStatus (*SSLReadFunc)(SSLConnectionRef _Nonnull, void * _Nonnull, size_t * _Nonnull);
typedef OSStatus (*SSLWriteFunc)(SSLConnectionRef _Nonnull, const void * _Nonnull, size_t * _Nonnull);

#define errSSLServerAuthCompleted errSSLPeerAuthCompleted
#define errSSLClientAuthCompleted errSSLPeerAuthCompleted
#define errSSLLast errSSLUnexpectedRecord
#ifdef __OBJC__

enum __attribute__((enum_extensibility(closed))) SSLProtocolSide : int;
typedef enum SSLProtocolSide SSLProtocolSide;

enum SSLProtocolSide : int {
    kSSLServerSide API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientSide API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#else
typedef int SSLProtocolSide;

enum {
    kSSLServerSide API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLClientSide API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SSLConnectionType : int;
typedef enum SSLConnectionType SSLConnectionType;

enum SSLConnectionType : int {
    kSSLStreamType API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLDatagramType API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#else
typedef int SSLConnectionType;

enum {
    kSSLStreamType API_DEPRECATED("No longer supported.", macos(10.2, 10.15)),
    kSSLDatagramType API_DEPRECATED("No longer supported.", macos(10.2, 10.15))
};
#endif
extern const CFStringRef _Nonnull kSSLSessionConfig_default API_DEPRECATED("No longer supported.", macos(10.2, 10.13), ios(5.0, 11.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_ATSv1 API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_ATSv1_noPFS API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_standard API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_RC4_fallback API_DEPRECATED("No longer supported.", macos(10.2, 10.13), ios(5.0, 11.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_TLSv1_fallback API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_TLSv1_RC4_fallback API_DEPRECATED("No longer supported.", macos(10.2, 10.13), ios(5.0, 11.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_legacy API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_legacy_DHE API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_anonymous API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_3DES_fallback API_DEPRECATED("No longer supported.", macos(10.2, 10.13), ios(5.0, 11.0));
extern const CFStringRef _Nonnull kSSLSessionConfig_TLSv1_3DES_fallback API_DEPRECATED("No longer supported.", macos(10.2, 10.13), ios(5.0, 11.0));
CFTypeID SSLContextGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
SSLContextRef _Nullable SSLCreateContext(CFAllocatorRef _Nullable alloc, SSLProtocolSide protocolSide, SSLConnectionType connectionType) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLNewContext(Boolean isServer, __attribute__((cf_returns_retained)) SSLContextRef _Nullable *contextPtr) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLDisposeContext(SSLContextRef _Nonnull context) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLGetSessionState(SSLContextRef _Nonnull context, SSLSessionState * _Nonnull state) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetSessionOption(SSLContextRef _Nonnull context, SSLSessionOption option, Boolean value) API_DEPRECATED("No longer supported.", macos(10.6, 10.15), ios(5.0, 13.0));
OSStatus SSLGetSessionOption(SSLContextRef _Nonnull context, SSLSessionOption option, Boolean * _Nonnull value) API_DEPRECATED("No longer supported.", macos(10.6, 10.15), ios(5.0, 13.0));
OSStatus SSLSetIOFuncs(SSLContextRef _Nonnull context, SSLReadFunc _Nonnull readFunc, SSLWriteFunc _Nonnull writeFunc) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetSessionConfig(SSLContextRef _Nonnull context, CFStringRef _Nonnull config) API_DEPRECATED("No longer supported.", macos(10.12, 10.15), ios(10.0, 13.0));
OSStatus SSLSetProtocolVersionMin(SSLContextRef _Nonnull context, SSLProtocol minVersion) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLGetProtocolVersionMin(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull minVersion) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLSetProtocolVersionMax(SSLContextRef _Nonnull context, SSLProtocol maxVersion) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLGetProtocolVersionMax(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull maxVersion) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLSetProtocolVersionEnabled(SSLContextRef _Nonnull context, SSLProtocol protocol, Boolean enable) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLGetProtocolVersionEnabled(SSLContextRef _Nonnull context, SSLProtocol protocol, Boolean * _Nonnull enable) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLSetProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol version) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
OSStatus SSLGetProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull protocol) API_DEPRECATED("No longer supported.", macos(10.2, 10.8));
OSStatus SSLSetCertificate(SSLContextRef _Nonnull context, CFArrayRef _Nullable certRefs) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetConnection(SSLContextRef _Nonnull context, SSLConnectionRef _Nullable connection) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetConnection(SSLContextRef _Nonnull context, __attribute__((cf_returns_not_retained)) SSLConnectionRef _Nullable *connection) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetPeerDomainName(SSLContextRef _Nonnull context, const char * _Nullable peerName, size_t peerNameLen) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetPeerDomainNameLength(SSLContextRef _Nonnull context, size_t * _Nonnull peerNameLen) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetPeerDomainName(SSLContextRef _Nonnull context, char * _Nonnull peerName, size_t * _Nonnull peerNameLen) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLCopyRequestedPeerNameLength(SSLContextRef _Nonnull ctx, size_t * _Nonnull peerNameLen) API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0));
OSStatus SSLCopyRequestedPeerName(SSLContextRef _Nonnull context, char * _Nonnull peerName, size_t * _Nonnull peerNameLen) API_DEPRECATED("No longer supported.", macos(10.11, 10.15), ios(9.0, 13.0));
OSStatus SSLSetDatagramHelloCookie(SSLContextRef _Nonnull dtlsContext, const void * _Nullable cookie, size_t cookieLen) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLSetMaxDatagramRecordSize(SSLContextRef _Nonnull dtlsContext, size_t maxSize) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLGetMaxDatagramRecordSize(SSLContextRef _Nonnull dtlsContext, size_t * _Nonnull maxSize) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLGetNegotiatedProtocolVersion(SSLContextRef _Nonnull context, SSLProtocol * _Nonnull protocol) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetNumberSupportedCiphers(SSLContextRef _Nonnull context, size_t * _Nonnull numCiphers) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetSupportedCiphers(SSLContextRef _Nonnull context, SSLCipherSuite * _Nonnull ciphers, size_t * _Nonnull numCiphers) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetNumberEnabledCiphers(SSLContextRef _Nonnull context, size_t * _Nonnull numCiphers) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetEnabledCiphers(SSLContextRef _Nonnull context, const SSLCipherSuite * _Nonnull ciphers, size_t numCiphers) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetEnabledCiphers(SSLContextRef _Nonnull context, SSLCipherSuite * _Nonnull ciphers, size_t * _Nonnull numCiphers) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetSessionTicketsEnabled(SSLContextRef _Nonnull context, Boolean enabled) API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
OSStatus SSLSetEnableCertVerify(SSLContextRef _Nonnull context, Boolean enableVerify) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLGetEnableCertVerify(SSLContextRef _Nonnull context, Boolean * _Nonnull enableVerify) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLSetAllowsExpiredCerts(SSLContextRef _Nonnull context, Boolean allowsExpired) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLGetAllowsExpiredCerts(SSLContextRef _Nonnull context, Boolean * _Nonnull allowsExpired) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLSetAllowsExpiredRoots(SSLContextRef _Nonnull context, Boolean allowsExpired) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLGetAllowsExpiredRoots(SSLContextRef _Nonnull context, Boolean * _Nonnull allowsExpired) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLSetAllowsAnyRoot(SSLContextRef _Nonnull context, Boolean anyRoot) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLGetAllowsAnyRoot(SSLContextRef _Nonnull context, Boolean * _Nonnull anyRoot) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLSetTrustedRoots(SSLContextRef _Nonnull context, CFArrayRef _Nonnull trustedRoots, Boolean replaceExisting) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLCopyTrustedRoots(SSLContextRef _Nonnull context, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *trustedRoots) API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
OSStatus SSLCopyPeerCertificates(SSLContextRef _Nonnull context, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certs) API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
OSStatus SSLCopyPeerTrust(SSLContextRef _Nonnull context, __attribute__((cf_returns_retained)) SecTrustRef _Nullable *trust) API_DEPRECATED("No longer supported.", macos(10.6, 10.15), ios(5.0, 13.0));
OSStatus SSLSetPeerID(SSLContextRef _Nonnull context, const void * _Nullable peerID, size_t peerIDLen) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetPeerID(SSLContextRef _Nonnull context, const void * _Nullable * _Nonnull peerID, size_t * _Nonnull peerIDLen) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetNegotiatedCipher(SSLContextRef _Nonnull context, SSLCipherSuite * _Nonnull cipherSuite) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetALPNProtocols(SSLContextRef _Nonnull context, CFArrayRef _Nonnull protocols) API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
OSStatus SSLCopyALPNProtocols(SSLContextRef _Nonnull context, CFArrayRef _Nullable * _Nonnull protocols) API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
OSStatus SSLSetOCSPResponse(SSLContextRef _Nonnull context, CFDataRef _Nonnull response) API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));
OSStatus SSLSetEncryptionCertificate(SSLContextRef _Nonnull context, CFArrayRef _Nonnull certRefs) API_DEPRECATED("No longer supported.", macos(10.2, 10.11), ios(5.0, 9.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SSLAuthenticate : int;
typedef enum SSLAuthenticate SSLAuthenticate;

enum SSLAuthenticate : int {
    kNeverAuthenticate,
    kAlwaysAuthenticate,
    kTryAuthenticate
};
#else
typedef int SSLAuthenticate;

enum {
    kNeverAuthenticate,
    kAlwaysAuthenticate,
    kTryAuthenticate
};
#endif
OSStatus SSLSetClientSideAuthenticate(SSLContextRef _Nonnull context, SSLAuthenticate auth) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLAddDistinguishedName(SSLContextRef _Nonnull context, const void * _Nullable derDN, size_t derDNLen) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(5.0, 13.0));
OSStatus SSLSetCertificateAuthorities(SSLContextRef _Nonnull context, CFTypeRef _Nonnull certificateOrArray, Boolean replaceExisting) API_DEPRECATED("No longer supported.", macos(10.5, 10.15));
OSStatus SSLCopyCertificateAuthorities(SSLContextRef _Nonnull context, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *certificates) API_DEPRECATED("No longer supported.", macos(10.5, 10.15));
OSStatus SSLCopyDistinguishedNames(SSLContextRef _Nonnull context, __attribute__((cf_returns_retained)) CFArrayRef _Nullable *names) API_DEPRECATED("No longer supported.", macos(10.5, 10.15), ios(5.0, 13.0));
OSStatus SSLGetClientCertificateState(SSLContextRef _Nonnull context, SSLClientCertificateState * _Nonnull clientState) API_DEPRECATED("No longer supported.", macos(10.3, 10.15), ios(5.0, 13.0));
OSStatus SSLSetDiffieHellmanParams(SSLContextRef _Nonnull context, const void * _Nullable dhParams, size_t dhParamsLen) API_DEPRECATED("No longer supported.", macos(10.2, 10.15));
OSStatus SSLGetDiffieHellmanParams(SSLContextRef _Nonnull context, const void * _Nullable * _Nonnull dhParams, size_t * _Nonnull dhParamsLen) API_DEPRECATED("No longer supported.", macos(10.2, 10.15));
OSStatus SSLSetRsaBlinding(SSLContextRef _Nonnull context, Boolean blinding) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLGetRsaBlinding(SSLContextRef _Nonnull context, Boolean * _Nonnull blinding) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
OSStatus SSLHandshake(SSLContextRef _Nonnull context) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLReHandshake(SSLContextRef _Nonnull context) API_DEPRECATED("No longer supported.", macos(10.12, 10.15), ios(10.0, 13.0));
OSStatus SSLWrite(SSLContextRef _Nonnull context, const void * _Nullable data, size_t dataLength, size_t * _Nonnull processed) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLRead(SSLContextRef _Nonnull context, void * _Nonnull data, size_t dataLength, size_t * _Nonnull processed) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetBufferedReadSize(SSLContextRef _Nonnull context, size_t * _Nonnull bufferSize) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLGetDatagramWriteSize(SSLContextRef _Nonnull dtlsContext, size_t * _Nonnull bufSize) API_DEPRECATED("No longer supported.", macos(10.8, 10.15), ios(5.0, 13.0));
OSStatus SSLClose(SSLContextRef _Nonnull context) API_DEPRECATED("No longer supported.", macos(10.2, 10.15), ios(5.0, 13.0));
OSStatus SSLSetError(SSLContextRef _Nonnull context, OSStatus status) API_DEPRECATED("No longer supported.", macos(10.13, 10.15), ios(11.0, 13.0));

#ifdef __cplusplus
}
#endif
