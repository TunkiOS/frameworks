/*
 * The system library's objects: dispatch queues, logs, workgroups. Each is
 * an Objective-C object too, so in Objective-C its type is a pointer to one,
 * which reference counting handles, and in C a pointer to a structure
 * nobody sees into. os_retain() and os_release() count by hand.
 */
#ifndef _SYSROOT_OS_OBJECT_H
#define _SYSROOT_OS_OBJECT_H

#include <os/base.h>

/* Whether the types are Objective-C's. A program may say 0 before it
 * includes this. In Swift they are classes, and in Objective-C protocols. */
#ifdef __OBJC__
#define OS_OBJECT_HAVE_OBJC_SUPPORT 1
#else
#define OS_OBJECT_HAVE_OBJC_SUPPORT 0
#endif
#ifndef OS_OBJECT_USE_OBJC
#define OS_OBJECT_USE_OBJC OS_OBJECT_HAVE_OBJC_SUPPORT
#endif
#if OS_OBJECT_USE_OBJC && defined(__swift__)
#define OS_OBJECT_SWIFT3 1
#else
#define OS_OBJECT_SWIFT3 0
#endif

#if OS_OBJECT_USE_OBJC
#include <objc/NSObject.h>

#define OS_OBJECT_RETURNS_RETAINED __attribute__((__ns_returns_retained__))

/* The class of them all. */
OS_EXPORT
@interface OS_object : NSObject
- (instancetype)init;
@end

/* What a structure in the library's data is as an object of type "type". */
#define _SYSROOT_OS_GLOBAL(type, structure) ((__bridge type)(void *)&(structure))
#else
#define OS_OBJECT_RETURNS_RETAINED
#define _SYSROOT_OS_GLOBAL(type, structure) ((type)&(structure))
#endif

/* A class that nobody makes with -init. */
#define _SYSROOT_OS_CLASS(name, ...) \
    OS_EXPORT \
    @interface OS_##name : __VA_ARGS__ \
    - (instancetype)init OS_SWIFT_UNAVAILABLE("make it with the function for it"); \
    @end

/* A structure in the library's data. */
#ifdef __cplusplus
#define _SYSROOT_OS_DATA(...) extern "C" { extern __attribute__((__visibility__("default"))) __VA_ARGS__; }
#else
#define _SYSROOT_OS_DATA(...) extern __attribute__((__visibility__("default"))) __VA_ARGS__;
#endif

/* An Objective-C type of object that is a protocol, in Swift too. */
#define _SYSROOT_OS_PROTOCOL(name) \
    @protocol OS_##name <NSObject> \
    @end \
    typedef NSObject<OS_##name> *name##_t

/* Declares name_t, a type of object. */
#if OS_OBJECT_SWIFT3
#define OS_OBJECT_DECL_CLASS(name) \
    _SYSROOT_OS_CLASS(name, NSObject) \
    typedef OS_##name *name##_t
#elif OS_OBJECT_USE_OBJC
#define OS_OBJECT_DECL_CLASS(name) _SYSROOT_OS_PROTOCOL(name)
#else
#define OS_OBJECT_DECL_CLASS(name) typedef struct name##_s *name##_t
#endif

/* Each takes any of them, and os_retain() returns it. */
OS_EXPORT void *os_retain(void *object);
OS_EXPORT void os_release(void *object);
#if OS_OBJECT_USE_OBJC && !__has_feature(objc_arc)
#define os_retain(object) [(object) retain]
#define os_release(object) [(object) release]
#endif

#endif
