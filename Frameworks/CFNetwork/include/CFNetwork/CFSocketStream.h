#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>
#include <CFNetwork/CFHost.h>
#include <CFNetwork/CFNetServices.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLContext API_AVAILABLE(macos(10.9));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLPeerTrust API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLValidatesCertificateChain API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLSettings API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLLevel API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLPeerName API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLCertificates API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLIsServer API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceType API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeVideo API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeVoice API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeBackground API_AVAILABLE(macos(10.7));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeResponsiveData API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeCallSignaling API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeAVStreaming API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeResponsiveAV API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamNetworkServiceTypeVoIP API_DEPRECATED("No longer supported.", macos(10.7, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyNoCellular API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyConnectionIsCellular API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCFStreamPropertyAllowExpensiveNetworkAccess API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCFStreamPropertyConnectionIsExpensive API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCFStreamPropertyAllowConstrainedNetworkAccess API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
__attribute__((visibility("default"))) extern const CFIndex kCFStreamErrorDomainWinSock API_AVAILABLE(macos(10.5));

enum {
    kCFStreamErrorSOCKSSubDomainNone = 0,
    kCFStreamErrorSOCKSSubDomainVersionCode = 1,
    kCFStreamErrorSOCKS4SubDomainResponse = 2,
    kCFStreamErrorSOCKS5SubDomainUserPass = 3,
    kCFStreamErrorSOCKS5SubDomainMethod = 4,
    kCFStreamErrorSOCKS5SubDomainResponse = 5
};

enum {
    kCFStreamErrorSOCKS5BadResponseAddr = 1,
    kCFStreamErrorSOCKS5BadState = 2,
    kCFStreamErrorSOCKSUnknownClientVersion = 3
};

enum {
    kCFStreamErrorSOCKS4RequestFailed = 91,
    kCFStreamErrorSOCKS4IdentdFailed = 92,
    kCFStreamErrorSOCKS4IdConflict = 93
};

enum {
    kSOCKS5NoAcceptableMethod = 255
};
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyProxyLocalBypass API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySocketRemoteHost API_AVAILABLE(macos(10.3));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySocketRemoteNetService API_AVAILABLE(macos(10.3));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySocketExtendedBackgroundIdleMode API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern void CFStreamCreatePairWithSocketToCFHost(CFAllocatorRef _Nullable alloc, CFHostRef _Nonnull host, SInt32 port, CFReadStreamRef _Nullable * _Nullable readStream, CFWriteStreamRef _Nullable * _Nullable writeStream) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFStreamCreatePairWithSocketToNetService(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull service, CFReadStreamRef _Nullable * _Nullable readStream, CFWriteStreamRef _Nullable * _Nullable writeStream) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertySSLPeerCertificates API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLAllowsExpiredCertificates API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLAllowsExpiredRoots API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamSSLAllowsAnyRoot API_DEPRECATED("No longer supported.", macos(10.4, 10.6));

#ifdef __cplusplus
}
#endif
