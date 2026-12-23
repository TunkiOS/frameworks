#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _CFHTTPAuthentication;
/// What a server asks of those who want its resources: a method, a realm, and the places where they hold.
typedef struct _CFHTTPAuthentication *CFHTTPAuthenticationRef;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFStreamErrorHTTPAuthentication : int;
/// The errors of applying a password, in the domain kCFStreamErrorDomainHTTP.
typedef enum CFStreamErrorHTTPAuthentication CFStreamErrorHTTPAuthentication;

enum CFStreamErrorHTTPAuthentication : int {
    /// The server asks for a method that isn't supported.
    kCFStreamErrorHTTPAuthenticationTypeUnsupported = -1000,
    /// The user's name is missing or was refused.
    kCFStreamErrorHTTPAuthenticationBadUserName = -1001,
    /// The password is missing or was refused.
    kCFStreamErrorHTTPAuthenticationBadPassword = -1002
};
#else
typedef int CFStreamErrorHTTPAuthentication;

enum {
    /// The server asks for a method that isn't supported.
    kCFStreamErrorHTTPAuthenticationTypeUnsupported = -1000,
    /// The user's name is missing or was refused.
    kCFStreamErrorHTTPAuthenticationBadUserName = -1001,
    /// The password is missing or was refused.
    kCFStreamErrorHTTPAuthenticationBadPassword = -1002
};
#endif
/// The user's name in a dictionary of credentials.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationUsername API_AVAILABLE(macos(10.4));
/// The password in a dictionary of credentials.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationPassword API_AVAILABLE(macos(10.4));
/// The account's domain in a dictionary of credentials, for NTLM.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationAccountDomain API_AVAILABLE(macos(10.4));
/// The type of CFHTTPAuthenticationRef.
__attribute__((visibility("default"))) extern CFTypeID CFHTTPAuthenticationGetTypeID(void) API_AVAILABLE(macos(10.2));
/// Reads what a response with the status 401 or 407 asks for.
__attribute__((visibility("default"))) extern CFHTTPAuthenticationRef _Nonnull CFHTTPAuthenticationCreateFromResponse(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull response) API_AVAILABLE(macos(10.2));
/// Whether the object can still be used to answer the server; if not, `error` says why.
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationIsValid(CFHTTPAuthenticationRef _Nonnull auth, CFStreamError * _Nullable error) API_AVAILABLE(macos(10.2));
/// Whether a request is for a place that the object is about.
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationAppliesToRequest(CFHTTPAuthenticationRef _Nonnull auth, CFHTTPMessageRef _Nonnull request) API_AVAILABLE(macos(10.2));
/// Whether the requests have to be sent one after the other, in the order in which they got their passwords.
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationRequiresOrderedRequests(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
/// Adds the field with a name and password to a request.
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageApplyCredentials(CFHTTPMessageRef _Nonnull request, CFHTTPAuthenticationRef _Nonnull auth, CFStringRef _Nullable username, CFStringRef _Nullable password, CFStreamError * _Nullable error) API_AVAILABLE(macos(10.2));
/// Adds the field with the credentials of a dictionary to a request.
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageApplyCredentialDictionary(CFHTTPMessageRef _Nonnull request, CFHTTPAuthenticationRef _Nonnull auth, CFDictionaryRef _Nonnull dict, CFStreamError * _Nullable error) API_AVAILABLE(macos(10.4));
/// The realm, which tells the user what the password is for.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFHTTPAuthenticationCopyRealm(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
/// The URLs below which the password holds.
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CFHTTPAuthenticationCopyDomains(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
/// The method, such as kCFHTTPAuthenticationSchemeBasic.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFHTTPAuthenticationCopyMethod(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.2));
/// Whether the method needs a name and a password.
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationRequiresUserNameAndPassword(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.3));
/// Whether the method needs the domain of the account.
__attribute__((visibility("default"))) extern Boolean CFHTTPAuthenticationRequiresAccountDomain(CFHTTPAuthenticationRef _Nonnull auth) API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
