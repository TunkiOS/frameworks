/*
 * The Objective-C runtime: classes, methods, instance variables, properties
 * and protocols as data, to read and to make while the program runs. See
 * "Objective-C Runtime" in Apple's documentation.
 *
 * A function whose name has "copy" in it gives memory that the caller
 * frees with free(3); a list ends with a null, and its length without that
 * goes to the count. Looking something up in nil, or by an unknown name,
 * gives null, NO or 0; the name of nil is "nil", and that of a null selector
 * "<null selector>".
 */
#ifndef _SYSROOT_OBJC_RUNTIME_H
#define _SYSROOT_OBJC_RUNTIME_H

#include <_darwin/types.h>
#include <objc/objc.h>
#include <stdint.h>

typedef __PTRDIFF_TYPE__ ptrdiff_t;
typedef __darwin_size_t size_t;

/* The parts of a class, known only by pointer. */
typedef struct objc_method *Method;
typedef struct objc_ivar *Ivar;
typedef struct objc_category *Category;
typedef struct objc_property *objc_property_t;

#ifdef __OBJC__
@class Protocol;
#else
typedef struct objc_object Protocol;
#endif

/* A method a protocol asks for: its name, and its types as @encode writes
 * them. */
struct objc_method_description {
    SEL _Nullable name;
    char *_Nullable types;
};

/* One part of a property's declaration: "T" and its type, "R" for read-only
 * and so on. */
typedef struct {
    const char *_Nonnull name;
    const char *_Nonnull value;
} objc_property_attribute_t;

#pragma clang assume_nonnull begin

/* Objects. */
OBJC_EXPORT Class _Nullable object_getClass(id _Nullable object);
OBJC_EXPORT Class _Nullable object_setClass(id _Nullable object, Class type);
OBJC_EXPORT BOOL object_isClass(id _Nullable object);
OBJC_EXPORT id _Nullable object_copy(id _Nullable object, size_t size) OBJC_ARC_UNAVAILABLE;
OBJC_EXPORT id _Nullable object_dispose(id _Nullable object) OBJC_ARC_UNAVAILABLE;
OBJC_EXPORT id _Nullable object_getIvar(id _Nullable object, Ivar variable);
OBJC_EXPORT void object_setIvar(id _Nullable object, Ivar variable, id _Nullable value);
OBJC_EXPORT void object_setIvarWithStrongDefault(id _Nullable object, Ivar variable, id _Nullable value);
OBJC_EXPORT Ivar _Nullable object_getInstanceVariable(id _Nullable object, const char *name,
                                                      void *_Nullable *_Nullable value) OBJC_ARC_UNAVAILABLE;
OBJC_EXPORT Ivar _Nullable object_setInstanceVariable(id _Nullable object, const char *name, void *_Nullable value)
    OBJC_ARC_UNAVAILABLE;

/* Finding a class by its name. The first two give a class as an object. */
#ifdef __cplusplus
OBJC_EXPORT Class _Nullable objc_getClass(const char *name);
OBJC_EXPORT Class _Nullable objc_getMetaClass(const char *name);
#else
OBJC_EXPORT id _Nullable objc_getClass(const char *name);
OBJC_EXPORT id _Nullable objc_getMetaClass(const char *name);
#endif
OBJC_EXPORT Class _Nullable objc_lookUpClass(const char *name);
OBJC_EXPORT Class objc_getRequiredClass(const char *name);

/* All classes; and those of an image that match a prefix, a protocol and a
 * superclass, each if given. The image is a handle from dlopen(3), or a
 * header, or null for the caller's own. */
OBJC_EXPORT int objc_getClassList(Class _Nonnull __unsafe_unretained *_Nullable classes, int capacity);
OBJC_EXPORT Class _Nonnull __unsafe_unretained *_Nullable objc_copyClassList(unsigned int *_Nullable count);
#ifdef __BLOCKS__
OBJC_EXPORT void objc_enumerateClasses(const void *_Nullable image, const char *_Nullable prefix,
                                       Protocol *_Nullable conforming, Class _Nullable subclassing,
                                       void (^visit)(Class type, BOOL *stop) OBJC_NOESCAPE)
    __attribute__((__swift_private__));
#endif

/* What a class is. */
OBJC_EXPORT const char *class_getName(Class _Nullable type);
OBJC_EXPORT BOOL class_isMetaClass(Class _Nullable type);
OBJC_EXPORT Class _Nullable class_getSuperclass(Class _Nullable type);
OBJC_EXPORT Class class_setSuperclass(Class type, Class superclass);
OBJC_EXPORT int class_getVersion(Class _Nullable type);
OBJC_EXPORT void class_setVersion(Class _Nullable type, int version);
OBJC_EXPORT size_t class_getInstanceSize(Class _Nullable type);
OBJC_EXPORT const char *_Nullable class_getImageName(Class _Nullable type);

/* What it has. The lists are of the class's own, not of its superclass's. */
OBJC_EXPORT Ivar _Nullable class_getInstanceVariable(Class _Nullable type, const char *name);
OBJC_EXPORT Ivar _Nullable class_getClassVariable(Class _Nullable type, const char *name);
OBJC_EXPORT Ivar _Nonnull *_Nullable class_copyIvarList(Class _Nullable type, unsigned int *_Nullable count);
OBJC_EXPORT const uint8_t *_Nullable class_getIvarLayout(Class _Nullable type);
OBJC_EXPORT const uint8_t *_Nullable class_getWeakIvarLayout(Class _Nullable type);
OBJC_EXPORT Method _Nullable class_getInstanceMethod(Class _Nullable type, SEL name);
OBJC_EXPORT Method _Nullable class_getClassMethod(Class _Nullable type, SEL name);
OBJC_EXPORT IMP _Nullable class_getMethodImplementation(Class _Nullable type, SEL name);
OBJC_EXPORT IMP _Nullable class_getMethodImplementation_stret(Class _Nullable type, SEL name)
#ifdef __arm64__
    __attribute__((__unavailable__("class_getMethodImplementation() serves on arm64")))
#endif
    ;
OBJC_EXPORT BOOL class_respondsToSelector(Class _Nullable type, SEL name);
OBJC_EXPORT Method _Nonnull *_Nullable class_copyMethodList(Class _Nullable type, unsigned int *_Nullable count);
OBJC_EXPORT BOOL class_conformsToProtocol(Class _Nullable type, Protocol *_Nullable protocol);
OBJC_EXPORT Protocol *__unsafe_unretained _Nonnull *_Nullable class_copyProtocolList(Class _Nullable type,
                                                                                    unsigned int *_Nullable count);
OBJC_EXPORT objc_property_t _Nullable class_getProperty(Class _Nullable type, const char *name);
OBJC_EXPORT objc_property_t _Nonnull *_Nullable class_copyPropertyList(Class _Nullable type,
                                                                       unsigned int *_Nullable count);

/* Adding to it. An instance variable's alignment is given as the power of
 * two that it is, 3 for a pointer's 8 bytes, and only a class not yet
 * registered can get one. */
OBJC_EXPORT BOOL class_addMethod(Class _Nullable type, SEL name, IMP code, const char *_Nullable types);
OBJC_EXPORT IMP _Nullable class_replaceMethod(Class _Nullable type, SEL name, IMP code, const char *_Nullable types);
OBJC_EXPORT BOOL class_addIvar(Class _Nullable type, const char *name, size_t size, uint8_t alignment,
                               const char *_Nullable types);
OBJC_EXPORT void class_setIvarLayout(Class _Nullable type, const uint8_t *_Nullable layout);
OBJC_EXPORT void class_setWeakIvarLayout(Class _Nullable type, const uint8_t *_Nullable layout);
OBJC_EXPORT BOOL class_addProtocol(Class _Nullable type, Protocol *protocol);
OBJC_EXPORT BOOL class_addProperty(Class _Nullable type, const char *name,
                                   const objc_property_attribute_t *_Nullable attributes, unsigned int count);
OBJC_EXPORT void class_replaceProperty(Class _Nullable type, const char *name,
                                       const objc_property_attribute_t *_Nullable attributes, unsigned int count);

/* Instances, with bytes to spare after them or in memory of the caller's. */
OBJC_EXPORT id _Nullable class_createInstance(Class _Nullable type, size_t extra) OBJC_RETURNS_RETAINED;
OBJC_EXPORT id _Nullable objc_constructInstance(Class _Nullable type, void *_Nullable bytes) OBJC_ARC_UNAVAILABLE;
OBJC_EXPORT void *_Nullable objc_destructInstance(id _Nullable object) OBJC_ARC_UNAVAILABLE;

/* A new class and its metaclass: made, then filled, then registered. */
OBJC_EXPORT Class _Nullable objc_allocateClassPair(Class _Nullable superclass, const char *name, size_t extra);
OBJC_EXPORT void objc_registerClassPair(Class type);
OBJC_EXPORT void objc_disposeClassPair(Class type);

/* Methods. An argument's index counts the object and the selector. */
OBJC_EXPORT SEL method_getName(Method method);
OBJC_EXPORT IMP method_getImplementation(Method method);
OBJC_EXPORT IMP method_setImplementation(Method method, IMP code);
OBJC_EXPORT void method_exchangeImplementations(Method one, Method other);
OBJC_EXPORT const char *_Nullable method_getTypeEncoding(Method method);
OBJC_EXPORT unsigned int method_getNumberOfArguments(Method method);
OBJC_EXPORT char *method_copyReturnType(Method method);
OBJC_EXPORT char *_Nullable method_copyArgumentType(Method method, unsigned int index);
OBJC_EXPORT void method_getReturnType(Method method, char *type, size_t size);
OBJC_EXPORT void method_getArgumentType(Method method, unsigned int index, char *_Nullable type, size_t size);
OBJC_EXPORT struct objc_method_description *method_getDescription(Method method);

/* Instance variables: name, type and place in the object. */
OBJC_EXPORT const char *_Nullable ivar_getName(Ivar variable);
OBJC_EXPORT const char *_Nullable ivar_getTypeEncoding(Ivar variable);
OBJC_EXPORT ptrdiff_t ivar_getOffset(Ivar variable);

/* Properties. */
OBJC_EXPORT const char *property_getName(objc_property_t property);
OBJC_EXPORT const char *_Nullable property_getAttributes(objc_property_t property);
OBJC_EXPORT objc_property_attribute_t *_Nullable property_copyAttributeList(objc_property_t property,
                                                                            unsigned int *_Nullable count);
OBJC_EXPORT char *_Nullable property_copyAttributeValue(objc_property_t property, const char *name);

/* Protocols, whose methods are required or not, and of instances or of the
 * class. */
OBJC_EXPORT Protocol *_Nullable objc_getProtocol(const char *name);
OBJC_EXPORT Protocol *__unsafe_unretained _Nonnull *_Nullable objc_copyProtocolList(unsigned int *_Nullable count);
OBJC_EXPORT const char *protocol_getName(Protocol *protocol);
OBJC_EXPORT BOOL protocol_isEqual(Protocol *_Nullable one, Protocol *_Nullable other);
OBJC_EXPORT BOOL protocol_conformsToProtocol(Protocol *_Nullable protocol, Protocol *_Nullable other);
OBJC_EXPORT Protocol *__unsafe_unretained _Nonnull *_Nullable protocol_copyProtocolList(
    Protocol *protocol, unsigned int *_Nullable count);
OBJC_EXPORT struct objc_method_description protocol_getMethodDescription(Protocol *protocol, SEL name, BOOL required,
                                                                         BOOL instance);
OBJC_EXPORT struct objc_method_description *_Nullable protocol_copyMethodDescriptionList(
    Protocol *protocol, BOOL required, BOOL instance, unsigned int *_Nullable count);
OBJC_EXPORT objc_property_t _Nullable protocol_getProperty(Protocol *protocol, const char *name, BOOL required,
                                                           BOOL instance);
OBJC_EXPORT objc_property_t _Nonnull *_Nullable protocol_copyPropertyList(Protocol *protocol,
                                                                          unsigned int *_Nullable count);

/* A new protocol: made, then filled, then registered. */
OBJC_EXPORT Protocol *_Nullable objc_allocateProtocol(const char *name);
OBJC_EXPORT void objc_registerProtocol(Protocol *protocol);
OBJC_EXPORT void protocol_addMethodDescription(Protocol *protocol, SEL name, const char *_Nullable types,
                                               BOOL required, BOOL instance);
OBJC_EXPORT void protocol_addProtocol(Protocol *protocol, Protocol *added);
OBJC_EXPORT void protocol_addProperty(Protocol *protocol, const char *name,
                                      const objc_property_attribute_t *_Nullable attributes, unsigned int count,
                                      BOOL required, BOOL instance);

/* Images: their paths, and the names of the classes in one. */
OBJC_EXPORT const char *_Nonnull *_Nonnull objc_copyImageNames(unsigned int *_Nullable count);
OBJC_EXPORT const char *_Nonnull *_Nullable objc_copyClassNamesForImage(const char *image,
                                                                        unsigned int *_Nullable count);

/* More on selectors. */
OBJC_EXPORT BOOL sel_isEqual(SEL one, SEL other);

/* A block as a method: it gets the object and then the arguments, without
 * the selector. */
OBJC_EXPORT IMP imp_implementationWithBlock(id block);
OBJC_EXPORT id _Nullable imp_getBlock(IMP code);
OBJC_EXPORT BOOL imp_removeBlock(IMP code);

/* Weak references. */
OBJC_EXPORT id _Nullable objc_loadWeak(id _Nullable *_Nonnull location);
OBJC_EXPORT id _Nullable objc_storeWeak(id _Nullable *_Nonnull location, id _Nullable object);

/* What for...in calls when the collection changes under it. */
OBJC_EXPORT void objc_enumerationMutation(id collection);
OBJC_EXPORT void objc_setEnumerationMutationHandler(void (*_Nullable handler)(id collection));

/* Where messages go that no method answers. */
OBJC_EXPORT void objc_setForwardHandler(void *forward, void *forward_stret);
#if OBJC_OLD_DISPATCH_PROTOTYPES
OBJC_EXPORT id _Nullable _objc_msgForward(id object, SEL selector, ...);
#else
OBJC_EXPORT void _objc_msgForward(void);
#endif

/* Values kept with an object under a key, which is an address, for as long
 * as it lives; and what is done with each: kept as it is, retained or
 * copied, and, in the last two, read and written atomically. The runtime
 * reads the bits. */
enum __attribute__((__enum_extensibility__(open))) objc_AssociationPolicy : uintptr_t {
    OBJC_ASSOCIATION_ASSIGN = 0,
    OBJC_ASSOCIATION_RETAIN_NONATOMIC = 1,
    OBJC_ASSOCIATION_COPY_NONATOMIC = 3,
    OBJC_ASSOCIATION_RETAIN = 0x301,
    OBJC_ASSOCIATION_COPY = 0x303
};
typedef enum objc_AssociationPolicy objc_AssociationPolicy;
OBJC_EXPORT void objc_setAssociatedObject(id object, const void *key, id _Nullable value,
                                          objc_AssociationPolicy policy);
OBJC_EXPORT id _Nullable objc_getAssociatedObject(id object, const void *key);
OBJC_EXPORT void objc_removeAssociatedObjects(id object);

/*
 * What a language that makes classes of its own, as Swift does, plugs into:
 * naming a class's image, finding a class by a name the runtime does not
 * know, hearing of loaded images, naming a class whose name was put off, and
 * telling the runtime of a class. A hook that cannot answer calls the one it
 * replaced, which setting it gives back. The macros say that each is there.
 */
struct mach_header;
typedef BOOL (*objc_hook_getImageName)(Class type, const char *_Nullable *_Nonnull name);
OBJC_EXPORT void objc_setHook_getImageName(objc_hook_getImageName hook, objc_hook_getImageName _Nullable *_Nonnull previous);

#define OBJC_GETCLASSHOOK_DEFINED 1
typedef BOOL (*objc_hook_getClass)(const char *name, Class _Nullable __unsafe_unretained *_Nonnull type);
OBJC_EXPORT void objc_setHook_getClass(objc_hook_getClass hook, objc_hook_getClass _Nullable *_Nonnull previous);

#define OBJC_ADDLOADIMAGEFUNC_DEFINED 1
typedef void (*objc_func_loadImage)(const struct mach_header *header);
OBJC_EXPORT void objc_addLoadImageFunc(objc_func_loadImage loaded);

#define OBJC_SETHOOK_LAZYCLASSNAMER_DEFINED 1
typedef const char *_Nullable (*objc_hook_lazyClassNamer)(Class type);
OBJC_EXPORT void objc_setHook_lazyClassNamer(objc_hook_lazyClassNamer hook,
                                             objc_hook_lazyClassNamer _Nonnull *_Nonnull previous);

#define OBJC_REALIZECLASSFROMSWIFT_DEFINED 1
OBJC_EXPORT Class _Nullable _objc_realizeClassFromSwift(Class _Nullable type, void *_Nullable previously);

#pragma clang assume_nonnull end

#endif
