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
    /// Nothing special.
    kJSPropertyAttributeNone = 0,
    /// The property can't be changed.
    kJSPropertyAttributeReadOnly = 1 << 1,
    /// The property is left out when properties are listed.
    kJSPropertyAttributeDontEnum = 1 << 2,
    /// The property can't be deleted.
    kJSPropertyAttributeDontDelete = 1 << 3
};
/// What scripts may do with a property.
typedef unsigned int JSPropertyAttributes;

/// How a class behaves.
enum {
    /// Nothing special.
    kJSClassAttributeNone = 0,
    /// The class gets no prototype of its own for its functions.
    kJSClassAttributeNoAutomaticPrototype = 1 << 1
};
/// How a class behaves.
typedef unsigned int JSClassAttributes;
/// Called when an object of the class was made.
typedef void (*JSObjectInitializeCallback)(JSContextRef, JSObjectRef);
/// Called when an object goes away. It must not use any context.
typedef void (*JSObjectFinalizeCallback)(JSObjectRef);
/// Answers whether an object has a property.
typedef bool (*JSObjectHasPropertyCallback)(JSContextRef, JSObjectRef, JSStringRef);
/// Answers with a property's value, or NULL to let others answer.
typedef JSValueRef (*JSObjectGetPropertyCallback)(JSContextRef, JSObjectRef, JSStringRef, JSValueRef *);
/// Sets a property, or returns false to let others do it.
typedef bool (*JSObjectSetPropertyCallback)(JSContextRef, JSObjectRef, JSStringRef, JSValueRef, JSValueRef *);
/// Deletes a property, or returns false to let others do it.
typedef bool (*JSObjectDeletePropertyCallback)(JSContextRef, JSObjectRef, JSStringRef, JSValueRef *);
/// Adds the names of an object's properties to the list.
typedef void (*JSObjectGetPropertyNamesCallback)(JSContextRef, JSObjectRef, JSPropertyNameAccumulatorRef);
/// Called when a script calls the object. Returns the result.
typedef JSValueRef (*JSObjectCallAsFunctionCallback)(JSContextRef, JSObjectRef, JSObjectRef, size_t, const JSValueRef *, JSValueRef *);
/// Called when a script uses the object with `new`. Returns the new object.
typedef JSObjectRef (*JSObjectCallAsConstructorCallback)(JSContextRef, JSObjectRef, size_t, const JSValueRef *, JSValueRef *);
/// Answers whether a value is an instance of the object.
typedef bool (*JSObjectHasInstanceCallback)(JSContextRef, JSObjectRef, JSValueRef, JSValueRef *);
/// Converts an object to a value of a type, or returns NULL to let others do it.
typedef JSValueRef (*JSObjectConvertToTypeCallback)(JSContextRef, JSObjectRef, JSType, JSValueRef *);

/// A property that all objects of a class have.
typedef struct {
    /// The name.
    const char *name;
    /// Gives the value.
    JSObjectGetPropertyCallback getProperty;
    /// Changes the value.
    JSObjectSetPropertyCallback setProperty;
    /// What scripts may do with it.
    JSPropertyAttributes attributes;
} JSStaticValue;

/// A function that all objects of a class have.
typedef struct {
    /// The name.
    const char *name;
    /// What it does.
    JSObjectCallAsFunctionCallback callAsFunction;
    /// What scripts may do with it.
    JSPropertyAttributes attributes;
} JSStaticFunction;

/// What a class is made from. All functions may be NULL.
typedef struct {
    /// The version of this structure, which is 0.
    int version;
    /// How the class behaves.
    JSClassAttributes attributes;
    /// The name of the class.
    const char *className;
    /// The class that this one builds on.
    JSClassRef parentClass;
    /// The properties, up to one with no name.
    const JSStaticValue *staticValues;
    /// The functions, up to one with no name.
    const JSStaticFunction *staticFunctions;
    /// Called when an object was made, after the one of the parent class.
    JSObjectInitializeCallback initialize;
    /// Called when an object goes away, before the one of the parent class.
    JSObjectFinalizeCallback finalize;
    /// Answers whether an object has a property.
    JSObjectHasPropertyCallback hasProperty;
    /// Gives a property's value.
    JSObjectGetPropertyCallback getProperty;
    /// Changes a property's value.
    JSObjectSetPropertyCallback setProperty;
    /// Deletes a property.
    JSObjectDeletePropertyCallback deleteProperty;
    /// Lists the properties.
    JSObjectGetPropertyNamesCallback getPropertyNames;
    /// Called when an object is called.
    JSObjectCallAsFunctionCallback callAsFunction;
    /// Called when an object is used with `new`.
    JSObjectCallAsConstructorCallback callAsConstructor;
    /// Answers whether a value is an instance of an object.
    JSObjectHasInstanceCallback hasInstance;
    /// Converts an object to a string or number.
    JSObjectConvertToTypeCallback convertToType;
} JSClassDefinition;
/// A definition with nothing in it, to start from.
__attribute__((visibility("default"))) extern const JSClassDefinition kJSClassDefinitionEmpty;
/// Makes a class from a definition.
__attribute__((visibility("default"))) JSClassRef JSClassCreate(const JSClassDefinition *definition);
/// Keeps a class.
__attribute__((visibility("default"))) JSClassRef JSClassRetain(JSClassRef jsClass);
/// Lets go of a class.
__attribute__((visibility("default"))) void JSClassRelease(JSClassRef jsClass);
/// Makes an object of a class, or a plain one if that is NULL, with a pointer of the program's.
__attribute__((visibility("default"))) JSObjectRef JSObjectMake(JSContextRef ctx, JSClassRef jsClass, void *data);
/// Makes a function that calls one of the program's.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeFunctionWithCallback(JSContextRef ctx, JSStringRef name, JSObjectCallAsFunctionCallback callAsFunction);
/// Makes a constructor for objects of a class, with a function of the program's or without.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeConstructor(JSContextRef ctx, JSClassRef jsClass, JSObjectCallAsConstructorCallback callAsConstructor);
/// Makes an array.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeArray(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
/// Makes a date, as `new Date` would with the same arguments.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeDate(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
/// Makes an error, as `new Error` would with the same arguments.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeError(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
/// Makes a regular expression, as `new RegExp` would with the same arguments.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeRegExp(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) API_AVAILABLE(macos(10.6), ios(7.0));
/// Makes a promise, and the two functions that settle it.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeDeferredPromise(JSContextRef ctx, JSObjectRef *resolve, JSObjectRef *reject, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
/// Makes a function from the names of its parameters and the text of its body.
__attribute__((visibility("default"))) JSObjectRef JSObjectMakeFunction(JSContextRef ctx, JSStringRef name, unsigned int parameterCount, const JSStringRef parameterNames[], JSStringRef body, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception);
/// An object's prototype.
__attribute__((visibility("default"))) JSValueRef JSObjectGetPrototype(JSContextRef ctx, JSObjectRef object);
/// Changes an object's prototype.
__attribute__((visibility("default"))) void JSObjectSetPrototype(JSContextRef ctx, JSObjectRef object, JSValueRef value);
/// Whether an object or its prototypes have a property.
__attribute__((visibility("default"))) bool JSObjectHasProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName);
/// A property's value, or undefined.
__attribute__((visibility("default"))) JSValueRef JSObjectGetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception);
/// Sets a property. The attributes count only if it is new.
__attribute__((visibility("default"))) void JSObjectSetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception);
/// Deletes a property, and returns whether that worked.
__attribute__((visibility("default"))) bool JSObjectDeleteProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception);
/// Whether an object has a property, whose key is any value.
__attribute__((visibility("default"))) bool JSObjectHasPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
/// The value of a property, whose key is any value.
__attribute__((visibility("default"))) JSValueRef JSObjectGetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
/// Sets a property, whose key is any value.
__attribute__((visibility("default"))) void JSObjectSetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
/// Deletes a property, whose key is any value.
__attribute__((visibility("default"))) bool JSObjectDeletePropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) API_AVAILABLE(macos(10.15), ios(13.0));
/// The value of a property whose name is a number.
__attribute__((visibility("default"))) JSValueRef JSObjectGetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef *exception);
/// Sets a property whose name is a number.
__attribute__((visibility("default"))) void JSObjectSetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef value, JSValueRef *exception);
/// The pointer that the program gave an object.
__attribute__((visibility("default"))) void *JSObjectGetPrivate(JSObjectRef object);
/// Gives an object a pointer, and returns whether it can have one.
__attribute__((visibility("default"))) bool JSObjectSetPrivate(JSObjectRef object, void *data);
/// Whether an object can be called.
__attribute__((visibility("default"))) bool JSObjectIsFunction(JSContextRef ctx, JSObjectRef object);
/// Calls a function, and returns its result, or NULL if it threw something.
__attribute__((visibility("default"))) JSValueRef JSObjectCallAsFunction(JSContextRef ctx, JSObjectRef object, JSObjectRef thisObject, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception);
/// Whether an object can be used with `new`.
__attribute__((visibility("default"))) bool JSObjectIsConstructor(JSContextRef ctx, JSObjectRef object);
/// Makes an object with a constructor, or returns NULL if it threw something.
__attribute__((visibility("default"))) JSObjectRef JSObjectCallAsConstructor(JSContextRef ctx, JSObjectRef object, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception);
/// The names of the properties that a script would list.
__attribute__((visibility("default"))) JSPropertyNameArrayRef JSObjectCopyPropertyNames(JSContextRef ctx, JSObjectRef object);
/// Keeps a list of names.
__attribute__((visibility("default"))) JSPropertyNameArrayRef JSPropertyNameArrayRetain(JSPropertyNameArrayRef array);
/// Lets go of a list of names.
__attribute__((visibility("default"))) void JSPropertyNameArrayRelease(JSPropertyNameArrayRef array);
/// How many names there are.
__attribute__((visibility("default"))) size_t JSPropertyNameArrayGetCount(JSPropertyNameArrayRef array);
/// One of the names.
__attribute__((visibility("default"))) JSStringRef JSPropertyNameArrayGetNameAtIndex(JSPropertyNameArrayRef array, size_t index);
/// Adds a name to the list.
__attribute__((visibility("default"))) void JSPropertyNameAccumulatorAddName(JSPropertyNameAccumulatorRef accumulator, JSStringRef propertyName);

#ifdef __cplusplus
}
#endif
