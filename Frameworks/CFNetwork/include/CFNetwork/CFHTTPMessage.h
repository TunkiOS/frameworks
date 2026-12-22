#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion1_0 API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion1_1 API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion2_0 API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion3_0 API_AVAILABLE(macos(10.15));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeBasic API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeDigest API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeNTLM API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeKerberos API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeNegotiate API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeNegotiate2 API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeXMobileMeAuthToken API_AVAILABLE(macos(10.6));
struct __CFHTTPMessage;
typedef struct __CFHTTPMessage *CFHTTPMessageRef;
__attribute__((visibility("default"))) extern CFTypeID CFHTTPMessageGetTypeID(void) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateRequest(CFAllocatorRef _Nullable alloc, CFStringRef _Nonnull requestMethod, CFURLRef _Nonnull url, CFStringRef _Nonnull httpVersion) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateResponse(CFAllocatorRef _Nullable alloc, CFIndex statusCode, CFStringRef _Nullable statusDescription, CFStringRef _Nonnull httpVersion) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateEmpty(CFAllocatorRef _Nullable alloc, Boolean isRequest) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateCopy(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageIsRequest(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFHTTPMessageCopyVersion(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFHTTPMessageCopyBody(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern void CFHTTPMessageSetBody(CFHTTPMessageRef _Nonnull message, CFDataRef _Nonnull bodyData) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFHTTPMessageCopyHeaderFieldValue(CFHTTPMessageRef _Nonnull message, CFStringRef _Nonnull headerField) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CFHTTPMessageCopyAllHeaderFields(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern void CFHTTPMessageSetHeaderFieldValue(CFHTTPMessageRef _Nonnull message, CFStringRef _Nonnull headerField, CFStringRef _Nullable value) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageAppendBytes(CFHTTPMessageRef _Nonnull message, const UInt8 * _Nonnull newBytes, CFIndex numBytes) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageIsHeaderComplete(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFHTTPMessageCopySerializedMessage(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFURLRef _Nullable CFHTTPMessageCopyRequestURL(CFHTTPMessageRef _Nonnull request) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFHTTPMessageCopyRequestMethod(CFHTTPMessageRef _Nonnull request) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageAddAuthentication(CFHTTPMessageRef _Nonnull request, CFHTTPMessageRef _Nullable authenticationFailureResponse, CFStringRef _Nonnull username, CFStringRef _Nonnull password, CFStringRef _Nullable authenticationScheme, Boolean forProxy) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFIndex CFHTTPMessageGetResponseStatusCode(CFHTTPMessageRef _Nonnull response) API_AVAILABLE(macos(10.1));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFHTTPMessageCopyResponseStatusLine(CFHTTPMessageRef _Nonnull response) API_AVAILABLE(macos(10.1));

#ifdef __cplusplus
}
#endif
