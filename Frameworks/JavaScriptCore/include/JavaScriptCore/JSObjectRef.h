#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSBase.h>
#include <JavaScriptCore/JSValueRef.h>
#include <JavaScriptCore/WebKitAvailability.h>
#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kJSPropertyAttributeNone = 0,
    kJSPropertyAttributeReadOnly = 1 << 1,
    kJSPropertyAttributeDontEnum = 1 << 2,
    kJSPropertyAttributeDontDelete = 1 << 3
};
typedef unsigned int JSPropertyAttributes;

enum {
    kJSClassAttributeNone = 0,
    kJSClassAttributeNoAutomaticPrototype = 1 << 1
};
typedef unsigned int JSClassAttributes;
typedef void (*JSObjectInitializeCallback)(JSContextRef, JSObjectRef);
typedef void (*JSObjectFinalizeCallback)(JSObjectRef);
typedef bool (*JSObjectHasPropertyCallback)(JSContextRef, JSObjectRef, JSStringRef);
typedef JSValueRef (*JSObjectGetPropertyCallback)(JSContextRef, JSObjectRef, JSStringRef, JSValueRef *);
typedef bool (*JSObjectSetPropertyCallback)(JSContextRef, JSObjectRef, JSStringRef, JSValueRef, JSValueRef *);
typedef bool (*JSObjectDeletePropertyCallback)(JSContextRef, JSObjectRef, JSStringRef, JSValueRef *);
typedef void (*JSObjectGetPropertyNamesCallback)(JSContextRef, JSObjectRef, JSPropertyNameAccumulatorRef);
typedef JSValueRef (*JSObjectCallAsFunctionCallback)(JSContextRef, JSObjectRef, JSObjectRef, size_t, const JSValueRef *, JSValueRef *);
typedef JSObjectRef (*JSObjectCallAsConstructorCallback)(JSContextRef, JSObjectRef, size_t, const JSValueRef *, JSValueRef *);
typedef bool (*JSObjectHasInstanceCallback)(JSContextRef, JSObjectRef, JSValueRef, JSValueRef *);
typedef JSValueRef (*JSObjectConvertToTypeCallback)(JSContextRef, JSObjectRef, JSType, JSValueRef *);

typedef struct {
    const char *name;
    JSObjectGetPropertyCallback getProperty;
    JSObjectSetPropertyCallback setProperty;
    JSPropertyAttributes attributes;
} JSStaticValue;

typedef struct {
    const char *name;
    JSObjectCallAsFunctionCallback callAsFunction;
    JSPropertyAttributes attributes;
} JSStaticFunction;

typedef struct {
    int version;
    JSClassAttributes attributes;
    const char *className;
    JSClassRef parentClass;
    const JSStaticValue *staticValues;
    const JSStaticFunction *staticFunctions;
    JSObjectInitializeCallback initialize;
    JSObjectFinalizeCallback finalize;
    JSObjectHasPropertyCallback hasProperty;
    JSObjectGetPropertyCallback getProperty;
    JSObjectSetPropertyCallback setProperty;
    JSObjectDeletePropertyCallback deleteProperty;
    JSObjectGetPropertyNamesCallback getPropertyNames;
    JSObjectCallAsFunctionCallback callAsFunction;
    JSObjectCallAsConstructorCallback callAsConstructor;
    JSObjectHasInstanceCallback hasInstance;
    JSObjectConvertToTypeCallback convertToType;
} JSClassDefinition;
__attribute__((visibility("default"))) extern const JSClassDefinition kJSClassDefinitionEmpty;
__attribute__((visibility("default"))) JSClassRef JSClassCreate(const JSClassDefinition *definition);
__attribute__((visibility("default"))) JSClassRef JSClassRetain(JSClassRef jsClass);
__attribute__((visibility("default"))) void JSClassRelease(JSClassRef jsClass);
__attribute__((visibility("default"))) JSObjectRef JSObjectMake(JSContextRef ctx, JSClassRef jsClass, void *data);
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeFunctionWithCallback(JSContextRef ctx, JSStringRef name, JSObjectCallAsFunctionCallback callAsFunction);
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeConstructor(JSContextRef ctx, JSClassRef jsClass, JSObjectCallAsConstructorCallback callAsConstructor);
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeArray(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeDate(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeError(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeRegExp(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeDeferredPromise(JSContextRef ctx, JSObjectRef *resolve, JSObjectRef *reject, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeFunction(JSContextRef ctx, JSStringRef name, unsigned int parameterCount, const JSStringRef parameterNames[], JSStringRef body, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception);
__attribute__((visibility("default"))) JSValueRef JSObjectGetPrototype(JSContextRef ctx, JSObjectRef object);
__attribute__((visibility("default"))) void JSObjectSetPrototype(JSContextRef ctx, JSObjectRef object, JSValueRef value);
__attribute__((visibility("default"))) bool JSObjectHasProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName);
__attribute__((visibility("default"))) JSValueRef JSObjectGetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception);
__attribute__((visibility("default"))) void JSObjectSetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception);
__attribute__((visibility("default"))) bool JSObjectDeleteProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception);
__attribute__((visibility("default"))) bool JSObjectHasPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) JSValueRef JSObjectGetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) void JSObjectSetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) bool JSObjectDeletePropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) JSValueRef JSObjectGetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef *exception);
__attribute__((visibility("default"))) void JSObjectSetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef value, JSValueRef *exception);
__attribute__((visibility("default"))) void *JSObjectGetPrivate(JSObjectRef object);
__attribute__((visibility("default"))) bool JSObjectSetPrivate(JSObjectRef object, void *data);
__attribute__((visibility("default"))) bool JSObjectIsFunction(JSContextRef ctx, JSObjectRef object);
__attribute__((visibility("default"))) JSValueRef JSObjectCallAsFunction(JSContextRef ctx, JSObjectRef object, JSObjectRef thisObject, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception);
__attribute__((visibility("default"))) bool JSObjectIsConstructor(JSContextRef ctx, JSObjectRef object);
__attribute__((visibility("default"))) JSObjectRef JSObjectCallAsConstructor(JSContextRef ctx, JSObjectRef object, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception);
__attribute__((visibility("default"))) JSPropertyNameArrayRef JSObjectCopyPropertyNames(JSContextRef ctx, JSObjectRef object);
__attribute__((visibility("default"))) JSPropertyNameArrayRef JSPropertyNameArrayRetain(JSPropertyNameArrayRef array);
__attribute__((visibility("default"))) void JSPropertyNameArrayRelease(JSPropertyNameArrayRef array);
__attribute__((visibility("default"))) size_t JSPropertyNameArrayGetCount(JSPropertyNameArrayRef array);
__attribute__((visibility("default"))) JSStringRef JSPropertyNameArrayGetNameAtIndex(JSPropertyNameArrayRef array, size_t index);
__attribute__((visibility("default"))) void JSPropertyNameAccumulatorAddName(JSPropertyNameAccumulatorRef accumulator, JSStringRef propertyName);

#ifdef __cplusplus
}
#endif
