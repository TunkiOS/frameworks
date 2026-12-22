#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _CFHTTPAuthentication;
typedef struct _CFHTTPAuthentication *CFHTTPAuthenticationRef;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFStreamErrorHTTPAuthentication : int;
typedef enum CFStreamErrorHTTPAuthentication CFStreamErrorHTTPAuthentication;

enum CFStreamErrorHTTPAuthentication : int {
    kCFStreamErrorHTTPAuthenticationTypeUnsupported = -1000,
    kCFStreamErrorHTTPAuthenticationBadUserName = -1001,
    kCFStreamErrorHTTPAuthenticationBadPassword = -1002
};
#else
typedef int CFStreamErrorHTTPAuthentication;

enum {
    kCFStreamErrorHTTPAuthenticationTypeUnsupported = -1000,
    kCFStreamErrorHTTPAuthenticationBadUserName = -1001,
    kCFStreamErrorHTTPAuthenticationBadPassword = -1002
};
#endif
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationUsername API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationPassword API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationAccountDomain API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFTypeID CFHTTPAuthenticationGetTypeID(void) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern CFHTTPAuthenticationRef _Nonnull CFHTTPAuthenticationCreateFromResponse(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull response) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationIsValid(CFHTTPAuthenticationRef _Nonnull auth, CFStreamError * _Nullable error) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationAppliesToRequest(CFHTTPAuthenticationRef _Nonnull auth, CFHTTPMessageRef _Nonnull request) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationRequiresOrderedRequests(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageApplyCredentials(CFHTTPMessageRef _Nonnull request, CFHTTPAuthenticationRef _Nonnull auth, CFStringRef _Nullable username, CFStringRef _Nullable password, CFStreamError * _Nullable error) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageApplyCredentialDictionary(CFHTTPMessageRef _Nonnull request, CFHTTPAuthenticationRef _Nonnull auth, CFDictionaryRef _Nonnull dict, CFStreamError * _Nullable error) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFHTTPAuthenticationCopyRealm(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CFHTTPAuthenticationCopyDomains(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFHTTPAuthenticationCopyMethod(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationRequiresUserNameAndPassword(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.3));
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationRequiresAccountDomain(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
