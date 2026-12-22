#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSBase.h>
#include <JavaScriptCore/JSValueRef.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a typed array of zeros.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeTypedArray(JSContextRef ctx, JSTypedArrayType arrayType, size_t length, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// Makes a typed array over bytes of the program's, and calls a function when it is done with them.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeTypedArrayWithBytesNoCopy(JSContextRef ctx, JSTypedArrayType arrayType, void *bytes, size_t byteLength, JSTypedArrayBytesDeallocator bytesDeallocator, void *deallocatorContext, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// Makes a typed array over all of an array buffer.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeTypedArrayWithArrayBuffer(JSContextRef ctx, JSTypedArrayType arrayType, JSObjectRef buffer, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// Makes a typed array over a part of an array buffer.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeTypedArrayWithArrayBufferAndOffset(JSContextRef ctx, JSTypedArrayType arrayType, JSObjectRef buffer, size_t byteOffset, size_t length, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// The bytes of a typed array's buffer, until a script or this library runs again.
__attribute__((visibility("default"))) void *JSObjectGetTypedArrayBytesPtr(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// How many elements a typed array has.
__attribute__((visibility("default"))) size_t JSObjectGetTypedArrayLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// How many bytes a typed array has.
__attribute__((visibility("default"))) size_t JSObjectGetTypedArrayByteLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// Where in its buffer a typed array starts.
__attribute__((visibility("default"))) size_t JSObjectGetTypedArrayByteOffset(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// The array buffer of a typed array.
__attribute__((visibility("default"))) JSObjectRef JSObjectGetTypedArrayBuffer(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// Makes an array buffer over bytes of the program's, and calls a function when it is done with them.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeArrayBufferWithBytesNoCopy(JSContextRef ctx, void *bytes, size_t byteLength, JSTypedArrayBytesDeallocator bytesDeallocator, void *deallocatorContext, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// The bytes of an array buffer, until a script or this library runs again.
__attribute__((visibility("default"))) void *JSObjectGetArrayBufferBytesPtr(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));
/// How many bytes an array buffer has.
__attribute__((visibility("default"))) size_t JSObjectGetArrayBufferByteLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) API_AVAILABLE(macos(10.12), ios(10.0));

#ifdef __cplusplus
}
#endif
