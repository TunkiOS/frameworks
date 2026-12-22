#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainHTTP API_AVAILABLE(macos(10.1));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFStreamErrorHTTP : int;
typedef enum CFStreamErrorHTTP CFStreamErrorHTTP;

enum CFStreamErrorHTTP : int {
    kCFStreamErrorHTTPParseFailure = -1,
    kCFStreamErrorHTTPRedirectionLoop = -2,
    kCFStreamErrorHTTPBadURL = -3
};
#else
typedef int CFStreamErrorHTTP;

enum {
    kCFStreamErrorHTTPParseFailure = -1,
    kCFStreamErrorHTTPRedirectionLoop = -2,
    kCFStreamErrorHTTPBadURL = -3
};
#endif
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPResponseHeader API_DEPRECATED("No longer supported.", macos(10.1, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPFinalURL API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPFinalRequest API_DEPRECATED("No longer supported.", macos(10.5, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPProxy API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPProxyHost API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPProxyPort API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPSProxyHost API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPSProxyPort API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPShouldAutoredirect API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPAttemptPersistentConnection API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPRequestBytesWrittenCount API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
__attribute__((visibility("default"))) extern CFReadStreamRef _Nonnull CFReadStreamCreateForHTTPRequest(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull request) API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
__attribute__((visibility("default"))) extern CFReadStreamRef _Nonnull CFReadStreamCreateForStreamedHTTPRequest(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull requestHeaders, CFReadStreamRef _Nonnull requestBody) API_DEPRECATED("No longer supported.", macos(10.2, 10.11));

#ifdef __cplusplus
}
#endif
