#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of a stream's errors of HTTP.
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainHTTP API_AVAILABLE(macos(10.1));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFStreamErrorHTTP : int;
/// The errors in the domain kCFStreamErrorDomainHTTP.
typedef enum CFStreamErrorHTTP CFStreamErrorHTTP;

enum CFStreamErrorHTTP : int {
    /// The response isn't HTTP.
    kCFStreamErrorHTTPParseFailure = -1,
    /// The server sent the request on too many times.
    kCFStreamErrorHTTPRedirectionLoop = -2,
    /// The URL has no host.
    kCFStreamErrorHTTPBadURL = -3
};
#else
typedef int CFStreamErrorHTTP;

enum {
    /// The response isn't HTTP.
    kCFStreamErrorHTTPParseFailure = -1,
    /// The server sent the request on too many times.
    kCFStreamErrorHTTPRedirectionLoop = -2,
    /// The URL has no host.
    kCFStreamErrorHTTPBadURL = -3
};
#endif
/// The response without its body, a CFHTTPMessageRef, once it was received.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPResponseHeader API_DEPRECATED("No longer supported.", macos(10.1, 10.11));
/// The URL of the last request, after redirects.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPFinalURL API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// The last request as it was sent, a CFHTTPMessageRef.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPFinalRequest API_DEPRECATED("No longer supported.", macos(10.5, 10.11));
/// The proxies to use, a dictionary with the keys below.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPProxy API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// The host of the proxy for HTTP, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPProxyHost API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// The port of the proxy for HTTP, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPProxyPort API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// The host of the proxy for HTTPS, a string.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPSProxyHost API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// The port of the proxy for HTTPS, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPSProxyPort API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// Whether redirects are followed, a boolean. They aren't unless it is set.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPShouldAutoredirect API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// Whether the connection may serve another stream later, a boolean.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPAttemptPersistentConnection API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// How many bytes of the request's body were sent, a number.
__attribute__((visibility("default"))) extern const CFStringRef kCFStreamPropertyHTTPRequestBytesWrittenCount API_DEPRECATED("No longer supported.", macos(10.3, 10.11));
/// Makes a stream that sends a request when it is opened, and reads the body of the response.
__attribute__((visibility("default"))) extern CFReadStreamRef _Nonnull CFReadStreamCreateForHTTPRequest(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull request) API_DEPRECATED("No longer supported.", macos(10.2, 10.11));
/// The same for a request whose body is read from another stream. It is sent in chunks unless the request says how long it is.
__attribute__((visibility("default"))) extern CFReadStreamRef _Nonnull CFReadStreamCreateForStreamedHTTPRequest(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull requestHeaders, CFReadStreamRef _Nonnull requestBody) API_DEPRECATED("No longer supported.", macos(10.2, 10.11));

#ifdef __cplusplus
}
#endif
