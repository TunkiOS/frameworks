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
/// Contexts that can share values, and that run one at a time.
typedef const struct OpaqueJSContextGroup *JSContextGroupRef;
struct OpaqueJSContext;
/// A place where scripts run: a global object and what belongs to it.
typedef const struct OpaqueJSContext *JSContextRef;
/// A context that a program made and has to release.
typedef struct OpaqueJSContext *JSGlobalContextRef;
struct OpaqueJSString;
/// Text in UTF-16 code units, which never changes.
typedef struct OpaqueJSString *JSStringRef;
struct OpaqueJSClass;
/// A kind of object with functions of the program behind it.
typedef struct OpaqueJSClass *JSClassRef;
struct OpaqueJSPropertyNameArray;
/// The names of an object's properties.
typedef struct OpaqueJSPropertyNameArray *JSPropertyNameArrayRef;
struct OpaqueJSPropertyNameAccumulator;
/// Collects the names of an object's properties while they are asked for.
typedef struct OpaqueJSPropertyNameAccumulator *JSPropertyNameAccumulatorRef;
/// Called when an array no longer needs the bytes it was made with.
typedef void (*JSTypedArrayBytesDeallocator)(void *, void *);
struct OpaqueJSValue;
/// A value of any type.
typedef const struct OpaqueJSValue *JSValueRef;
/// A value that is an object.
typedef struct OpaqueJSValue *JSObjectRef;
/// Runs a script and returns the value of its last statement, or NULL if it threw something.
__attribute__((visibility("default"))) JSValueRef JSEvaluateScript(JSContextRef ctx, JSStringRef script, JSObjectRef thisObject, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception);
/// Whether a script could run, as far as its syntax goes. It isn't run.
__attribute__((visibility("default"))) bool JSCheckScriptSyntax(JSContextRef ctx, JSStringRef script, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception);
/// Lets go of values that can't be reached any more.
__attribute__((visibility("default"))) void JSGarbageCollect(JSContextRef ctx);
#ifdef __OBJC__

#define JSC_OBJC_API_ENABLED 1
#else
#define JSC_OBJC_API_ENABLED 0
#endif

#ifdef __cplusplus
}
#endif
