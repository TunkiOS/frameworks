#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>

#ifdef __cplusplus
extern "C" {
#endif

/// HTTP/1.0.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion1_0 API_AVAILABLE(macos(10.1));
/// HTTP/1.1.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion1_1 API_AVAILABLE(macos(10.1));
/// HTTP/2.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion2_0 API_AVAILABLE(macos(10.10));
/// HTTP/3.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPVersion3_0 API_AVAILABLE(macos(10.15));
/// The name and password as they are (RFC 7617).
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeBasic API_AVAILABLE(macos(10.2));
/// A digest of the name, the password and the request (RFC 7616).
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeDigest API_AVAILABLE(macos(10.2));
/// The challenge and response of Windows.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeNTLM API_AVAILABLE(macos(10.5));
/// A Kerberos ticket.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeKerberos API_AVAILABLE(macos(10.5));
/// Kerberos or NTLM, as both sides agree (RFC 4559).
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeNegotiate API_AVAILABLE(macos(10.5));
/// The second version of Negotiate.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeNegotiate2 API_AVAILABLE(macos(10.6));
/// The token of the former MobileMe service.
__attribute__((visibility("default"))) extern const CFStringRef kCFHTTPAuthenticationSchemeXMobileMeAuthToken API_AVAILABLE(macos(10.6));
struct __CFHTTPMessage;
/// An HTTP request or response: a first line, fields and a body.
typedef struct __CFHTTPMessage *CFHTTPMessageRef;
/// The type of CFHTTPMessageRef.
__attribute__((visibility("default"))) extern CFTypeID CFHTTPMessageGetTypeID(void) API_AVAILABLE(macos(10.1));
/// Makes a request without fields or body.
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateRequest(CFAllocatorRef _Nullable alloc, CFStringRef _Nonnull requestMethod, CFURLRef _Nonnull url, CFStringRef _Nonnull httpVersion) API_AVAILABLE(macos(10.1));
/// Makes a response without fields or body. Without a description it gets the usual one of its status.
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateResponse(CFAllocatorRef _Nullable alloc, CFIndex statusCode, CFStringRef _Nullable statusDescription, CFStringRef _Nonnull httpVersion) API_AVAILABLE(macos(10.1));
/// Makes a message that is to be read with CFHTTPMessageAppendBytes().
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateEmpty(CFAllocatorRef _Nullable alloc, Boolean isRequest) API_AVAILABLE(macos(10.1));
/// Makes a message like another one, which changes on its own.
__attribute__((visibility("default"))) extern CFHTTPMessageRef _Nonnull CFHTTPMessageCreateCopy(CFAllocatorRef _Nullable alloc, CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
/// Whether the message is a request, and not a response.
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageIsRequest(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
/// The version of HTTP in the first line.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFHTTPMessageCopyVersion(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
/// The body, or NULL if it has none.
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFHTTPMessageCopyBody(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
/// Replaces the body. No field changes with it.
__attribute__((visibility("default"))) extern void CFHTTPMessageSetBody(CFHTTPMessageRef _Nonnull message, CFDataRef _Nonnull bodyData) API_AVAILABLE(macos(10.1));
/// The value of a field, whose name is compared without case, or NULL.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFHTTPMessageCopyHeaderFieldValue(CFHTTPMessageRef _Nonnull message, CFStringRef _Nonnull headerField) API_AVAILABLE(macos(10.1));
/// All fields, by their names.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CFHTTPMessageCopyAllHeaderFields(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
/// Sets the value of a field, or removes the field for NULL.
__attribute__((visibility("default"))) extern void CFHTTPMessageSetHeaderFieldValue(CFHTTPMessageRef _Nonnull message, CFStringRef _Nonnull headerField, CFStringRef _Nullable value) API_AVAILABLE(macos(10.1));
/// Reads more of a message, in pieces of any size. Returns false for bytes that can't be part of it.
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageAppendBytes(CFHTTPMessageRef _Nonnull message, const UInt8 * _Nonnull newBytes, CFIndex numBytes) API_AVAILABLE(macos(10.1));
/// Whether the first line and all fields were read.
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageIsHeaderComplete(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
/// The message as it is sent, or NULL for a request that has no first line yet.
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFHTTPMessageCopySerializedMessage(CFHTTPMessageRef _Nonnull message) API_AVAILABLE(macos(10.1));
/// The URL of a request.
__attribute__((visibility("default"))) extern CFURLRef _Nullable CFHTTPMessageCopyRequestURL(CFHTTPMessageRef _Nonnull request) API_AVAILABLE(macos(10.1));
/// The method of a request, such as GET.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFHTTPMessageCopyRequestMethod(CFHTTPMessageRef _Nonnull request) API_AVAILABLE(macos(10.1));
/// Adds a name and password to a request, as the response that refused it asks. Without a scheme the best one of the response is used.
__attribute__((visibility("default"))) extern Boolean CFHTTPMessageAddAuthentication(CFHTTPMessageRef _Nonnull request, CFHTTPMessageRef _Nullable authenticationFailureResponse, CFStringRef _Nonnull username, CFStringRef _Nonnull password, CFStringRef _Nullable authenticationScheme, Boolean forProxy) API_AVAILABLE(macos(10.1));
/// The status of a response.
__attribute__((visibility("default"))) extern CFIndex CFHTTPMessageGetResponseStatusCode(CFHTTPMessageRef _Nonnull response) API_AVAILABLE(macos(10.1));
/// The first line of a response.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFHTTPMessageCopyResponseStatusLine(CFHTTPMessageRef _Nonnull response) API_AVAILABLE(macos(10.1));

#ifdef __cplusplus
}
#endif
