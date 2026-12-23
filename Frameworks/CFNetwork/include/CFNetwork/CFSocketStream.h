#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>
#include <CFNetwork/CFHost.h>
#include <CFNetwork/CFNetServices.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The SSLContextRef of a stream.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLContext API_AVAILABLE(macos(10.9));
/// The other side's certificates, a SecTrustRef.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLPeerTrust API_AVAILABLE(macos(10.5));
/// Whether the other side's certificates have to be trusted, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLValidatesCertificateChain API_AVAILABLE(macos(10.4));
/// How TLS is set up, a dictionary with the keys below that begin with kCFStreamSSL.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLSettings API_AVAILABLE(macos(10.4));
/// The version of TLS, one of the levels of CFStream.h.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLLevel API_AVAILABLE(macos(10.4));
/// The name that the other side's certificate has to have, or null for any.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLPeerName API_AVAILABLE(macos(10.4));
/// The certificates to show, an array that begins with a SecIdentityRef.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLCertificates API_AVAILABLE(macos(10.4));
/// Whether this side is the server, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLIsServer API_AVAILABLE(macos(10.4));
/// What a stream is for, one of the values below.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceType API_AVAILABLE(macos(10.7));
/// Live video.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeVideo API_AVAILABLE(macos(10.7));
/// Live voice.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeVoice API_AVAILABLE(macos(10.7));
/// Something that the user doesn't wait for.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeBackground API_AVAILABLE(macos(10.7));
/// Data that the user waits for.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeResponsiveData API_AVAILABLE(macos(10.8));
/// Setting up a call.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeCallSignaling API_AVAILABLE(macos(10.12));
/// Audio or video that is played while it is loaded.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeAVStreaming API_AVAILABLE(macos(10.8));
/// Audio or video that has to follow the user at once.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeResponsiveAV API_AVAILABLE(macos(10.8));
/// Control of a call over the network.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeVoIP API_DEPRECATED("No longer supported.", macos(10.7, 10.11));
/// Whether the cellular network may not be used, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyNoCellular API_AVAILABLE(macos(10.8));
/// Whether the connection goes over the cellular network, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyConnectionIsCellular API_AVAILABLE(macos(10.8));
/// Whether a network that costs money may be used, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCFStreamPropertyAllowExpensiveNetworkAccess API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
/// Whether the connection goes over a network that costs money, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCFStreamPropertyConnectionIsExpensive API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
/// Whether a network may be used on which the user wants to save data, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCFStreamPropertyAllowConstrainedNetworkAccess API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
/// The domain of errors that are numbers of Windows' sockets.
__attribute__((visibility("default"))) extern const CFIndex kCFStreamErrorDomainWinSock API_AVAILABLE(macos(10.5));

enum {
    /// The number is one of the client's own.
    kCFStreamErrorSOCKSSubDomainNone = 0,
    /// The number is the server's version.
    kCFStreamErrorSOCKSSubDomainVersionCode = 1,
    /// The number is the answer of a SOCKS 4 server.
    kCFStreamErrorSOCKS4SubDomainResponse = 2,
    /// The number is a SOCKS 5 server's answer to the password.
    kCFStreamErrorSOCKS5SubDomainUserPass = 3,
    /// The number is the method that a SOCKS 5 server wants.
    kCFStreamErrorSOCKS5SubDomainMethod = 4,
    /// The number is the answer of a SOCKS 5 server.
    kCFStreamErrorSOCKS5SubDomainResponse = 5
};

enum {
    /// The server gave an address of an unknown kind.
    kCFStreamErrorSOCKS5BadResponseAddr = 1,
    /// The connection was in a state that doesn't allow the request.
    kCFStreamErrorSOCKS5BadState = 2,
    /// The server doesn't know the client's version.
    kCFStreamErrorSOCKSUnknownClientVersion = 3
};

enum {
    /// The server refused the request.
    kCFStreamErrorSOCKS4RequestFailed = 91,
    /// The server couldn't ask the client who the user is.
    kCFStreamErrorSOCKS4IdentdFailed = 92,
    /// The client gave another user than the program did.
    kCFStreamErrorSOCKS4IdConflict = 93
};

enum {
    /// The server accepts none of the client's methods.
    kSOCKS5NoAcceptableMethod = 255
};
/// Whether hosts of the local network are reached without the proxy, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyProxyLocalBypass API_AVAILABLE(macos(10.4));
/// The CFHostRef that a stream was made for.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySocketRemoteHost API_AVAILABLE(macos(10.3));
/// The CFNetServiceRef that a stream was made for.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySocketRemoteNetService API_AVAILABLE(macos(10.3));
/// Whether the connection is kept while the program is in the background, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySocketExtendedBackgroundIdleMode API_AVAILABLE(macos(10.11));
/// Makes the two streams of a connection to a host. Either one may be left out with NULL.
__attribute__((visibility("default"))) extern void CFStreamCreatePairWithSocketToCFHost(CFAllocatorRef _Nullable alloc, CFHostRef _Nonnull host, SInt32 port, CFReadStreamRef _Nullable * _Nullable readStream, CFWriteStreamRef _Nullable * _Nullable writeStream) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes the two streams of a connection to a service, which is resolved if it wasn't. Either one may be left out with NULL.
__attribute__((visibility("default"))) extern void CFStreamCreatePairWithSocketToNetService(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull service, CFReadStreamRef _Nullable * _Nullable readStream, CFWriteStreamRef _Nullable * _Nullable writeStream) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The other side's certificates, an array.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLPeerCertificates API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
/// Whether a certificate may have expired, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLAllowsExpiredCertificates API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
/// Whether an authority's certificate may have expired, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLAllowsExpiredRoots API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
/// Whether any authority is trusted, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLAllowsAnyRoot API_DEPRECATED("No longer supported.", macos(10.4, 10.6));

#ifdef __cplusplus
}
#endif
