#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaqueWSProtocolHandlerRef;
typedef struct OpaqueWSProtocolHandlerRef *WSProtocolHandlerRef;
extern CFTypeID WSProtocolHandlerGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern WSProtocolHandlerRef WSProtocolHandlerCreate(CFAllocatorRef allocator, CFStringRef protocol) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDictionaryRef WSProtocolHandlerCopyRequestDictionary(WSProtocolHandlerRef ref, CFDataRef data) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDictionaryRef WSProtocolHandlerCopyReplyDictionary(WSProtocolHandlerRef ref, CFStringRef methodName, CFDataRef data) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDataRef WSProtocolHandlerCopyReplyDocument(WSProtocolHandlerRef ref, CFDictionaryRef methodContext, CFTypeRef resultValue) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDataRef WSProtocolHandlerCopyFaultDocument(WSProtocolHandlerRef ref, CFDictionaryRef methodContext, CFDictionaryRef faultDict) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFDataRef WSProtocolHandlerCopyRequestDocument(WSProtocolHandlerRef ref, CFStringRef methodName, CFDictionaryRef methodParams, CFArrayRef methodParamOrder, CFDictionaryRef methodExtras) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFTypeRef WSProtocolHandlerCopyProperty(WSProtocolHandlerRef ref, CFStringRef propertyName) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSProtocolHandlerSetProperty(WSProtocolHandlerRef ref, CFStringRef propertyName, CFTypeRef propertyValue) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
typedef CFStringRef (*WSProtocolHandlerSerializationProcPtr)(WSProtocolHandlerRef, CFTypeRef, void *) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSProtocolHandlerSetSerializationOverride(WSProtocolHandlerRef protocol, CFTypeID objType, WSProtocolHandlerSerializationProcPtr serializationProc, WSClientContext *context) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
typedef CFTypeRef (*WSProtocolHandlerDeserializationProcPtr)(WSProtocolHandlerRef, CFXMLTreeRef, CFXMLTreeRef, void *) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern void WSProtocolHandlerSetDeserializationOverride(WSProtocolHandlerRef protocol, CFStringRef typeNamespace, CFStringRef typeName, WSProtocolHandlerDeserializationProcPtr deserializationProc, WSClientContext *context) API_DEPRECATED("No longer supported.", macos(10.3, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);

#define kWSMethodName CFSTR("/WSMethodName")
#define kWSMethodParameters CFSTR("/WSMethodParameters")
#define kWSMethodParameterOrder CFSTR("/WSMethodParameterOrder")

#ifdef __cplusplus
}
#endif
