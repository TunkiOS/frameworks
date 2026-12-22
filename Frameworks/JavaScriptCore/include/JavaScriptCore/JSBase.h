#pragma once
#include <os/availability.h>
#include <stdbool.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueJSContextGroup;
typedef const struct OpaqueJSContextGroup *JSContextGroupRef;
struct OpaqueJSContext;
typedef const struct OpaqueJSContext *JSContextRef;
typedef struct OpaqueJSContext *JSGlobalContextRef;
struct OpaqueJSString;
typedef struct OpaqueJSString *JSStringRef;
struct OpaqueJSClass;
typedef struct OpaqueJSClass *JSClassRef;
struct OpaqueJSPropertyNameArray;
typedef struct OpaqueJSPropertyNameArray *JSPropertyNameArrayRef;
struct OpaqueJSPropertyNameAccumulator;
typedef struct OpaqueJSPropertyNameAccumulator *JSPropertyNameAccumulatorRef;
typedef void (*JSTypedArrayBytesDeallocator)(void *, void *);
struct OpaqueJSValue;
typedef const struct OpaqueJSValue *JSValueRef;
typedef struct OpaqueJSValue *JSObjectRef;
__attribute__((visibility("default"))) JSValueRef JSEvaluateScript(JSContextRef ctx, JSStringRef script, JSObjectRef thisObject, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception);
__attribute__((visibility("default"))) bool JSCheckScriptSyntax(JSContextRef ctx, JSStringRef script, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception);
__attribute__((visibility("default"))) void JSGarbageCollect(JSContextRef ctx);
#ifdef __OBJC__

#define JSC_OBJC_API_ENABLED 1
#else
#define JSC_OBJC_API_ENABLED 0
#endif

#ifdef __cplusplus
}
#endif
