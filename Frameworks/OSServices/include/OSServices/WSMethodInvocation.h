#pragma once
#include <os/availability.h>
#include <OSServices/WSTypes.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFStringRef kWSMethodInvocationResult API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSFaultString API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSFaultCode API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSFaultExtra API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSNetworkStreamFaultString API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSStreamErrorMessage API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSStreamErrorDomain API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSStreamErrorError API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSHTTPMessage API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSHTTPResponseMessage API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSHTTPExtraHeaders API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSHTTPVersion API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSHTTPProxy API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSHTTPFollowsRedirects API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSDebugOutgoingHeaders API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSDebugOutgoingBody API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSDebugIncomingHeaders API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSDebugIncomingBody API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSSOAPBodyEncodingStyle API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSSOAPMethodNamespaceURI API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSSOAPStyleDoc API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSSOAPStyleRPC API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSSOAPMessageHeaders API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSRecordParameterOrder API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSRecordNamespaceURI API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSRecordType API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSMethodInvocationResultParameterName API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSMethodInvocationTimeoutValue API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
struct __attribute__((objc_bridge(id))) OpaqueWSMethodInvocationRef;
typedef struct OpaqueWSMethodInvocationRef *WSMethodInvocationRef;
extern CFTypeID WSMethodInvocationGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern WSMethodInvocationRef WSMethodInvocationCreate(CFURLRef url, CFStringRef methodName, CFStringRef protocol) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern WSMethodInvocationRef WSMethodInvocationCreateFromSerialization(CFDataRef contract) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDataRef WSMethodInvocationCopySerialization(WSMethodInvocationRef invocation) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSMethodInvocationSetParameters(WSMethodInvocationRef invocation, CFDictionaryRef parameters, CFArrayRef parameterOrder) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDictionaryRef WSMethodInvocationCopyParameters(WSMethodInvocationRef invocation, CFArrayRef *parameterOrder) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSMethodInvocationSetProperty(WSMethodInvocationRef invocation, CFStringRef propertyName, CFTypeRef propertyValue) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFTypeRef WSMethodInvocationCopyProperty(WSMethodInvocationRef invocation, CFStringRef propertyName) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((cf_returns_retained)) extern CFDictionaryRef WSMethodInvocationInvoke(WSMethodInvocationRef invocation) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
typedef void (*WSMethodInvocationCallBackProcPtr)(WSMethodInvocationRef, void *, CFDictionaryRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSMethodInvocationSetCallBack(WSMethodInvocationRef invocation, WSMethodInvocationCallBackProcPtr clientCB, WSClientContext *context) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSMethodInvocationScheduleWithRunLoop(WSMethodInvocationRef invocation, CFRunLoopRef runLoop, CFStringRef runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSMethodInvocationUnscheduleFromRunLoop(WSMethodInvocationRef invocation, CFRunLoopRef runLoop, CFStringRef runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean WSMethodResultIsFault(CFDictionaryRef methodResult) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
typedef CFStringRef (*WSMethodInvocationSerializationProcPtr)(WSMethodInvocationRef, CFTypeRef, void *) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSMethodInvocationAddSerializationOverride(WSMethodInvocationRef invocation, CFTypeID objType, WSMethodInvocationSerializationProcPtr serializationProc, WSClientContext *context) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
typedef CFTypeRef (*WSMethodInvocationDeserializationProcPtr)(WSMethodInvocationRef, CFXMLTreeRef, CFXMLTreeRef, void *) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSMethodInvocationAddDeserializationOverride(WSMethodInvocationRef invocation, CFStringRef typeNamespace, CFStringRef typeName, WSMethodInvocationDeserializationProcPtr deserializationProc, WSClientContext *context) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
