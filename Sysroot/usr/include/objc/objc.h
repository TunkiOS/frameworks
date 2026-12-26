/* The Objective-C runtime's basic types: objects, classes, selectors and
 * the truth value. See "Objective-C Runtime" in Apple's documentation. */
#ifndef _SYSROOT_OBJC_OBJC_H
#define _SYSROOT_OBJC_OBJC_H

#include <objc/objc-api.h>
#include <stdbool.h>
#include <stdint.h>

typedef struct objc_class *Class;

/* Every object begins with its class. Read it with object_getClass(): the
 * field may hold more than a pointer. */
#define OBJC_ISA_AVAILABILITY __attribute__((__deprecated__))
struct objc_object {
    Class _Nonnull isa OBJC_ISA_AVAILABILITY;
};
typedef struct objc_object *id;

/* A method's name, one pointer for each, and its code: a function of the
 * object, the selector and the method's arguments. */
typedef struct objc_selector *SEL;
#if OBJC_OLD_DISPATCH_PROTOTYPES
typedef id _Nullable (*IMP)(id _Nonnull, SEL _Nonnull, ...);
#else
typedef void (*IMP)(void);
#endif

/* The truth value: the compiler says whether it is a bool or, on Intel
 * Macs, a signed char. */
#ifdef __OBJC_BOOL_IS_BOOL
#define OBJC_BOOL_IS_BOOL __OBJC_BOOL_IS_BOOL
#elif defined(__x86_64__)
#define OBJC_BOOL_IS_BOOL 0
#else
#define OBJC_BOOL_IS_BOOL 1
#endif
#if OBJC_BOOL_IS_BOOL
typedef bool BOOL;
#else
typedef signed char BOOL;
#endif
#define OBJC_BOOL_DEFINED

#ifdef __OBJC__
#define YES __objc_yes
#define NO __objc_no
#else
#define YES ((BOOL)1)
#define NO ((BOOL)0)
#endif

/* No object and no class. */
#ifndef nil
#if defined(__cplusplus) && __cplusplus >= 201103L
#define nil nullptr
#elif defined(__cplusplus)
#define nil __null
#else
#define nil ((void *)0)
#endif
#endif
#ifndef Nil
#define Nil nil
#endif

/* The ownership qualifiers mean nothing without reference counting. */
#ifndef __OBJC__
#undef __strong
#undef __weak
#undef __unsafe_unretained
#undef __autoreleasing
#define __strong
#define __weak
#define __unsafe_unretained
#define __autoreleasing
#endif

#pragma clang assume_nonnull begin

/* Selectors and their names. */
OBJC_EXPORT const char *sel_getName(SEL selector);
OBJC_EXPORT SEL sel_registerName(const char *name);
OBJC_EXPORT SEL sel_getUid(const char *name);
OBJC_EXPORT BOOL sel_isMapped(SEL selector);

OBJC_EXPORT const char *object_getClassName(id _Nullable object);
OBJC_EXPORT void *_Nullable object_getIndexedIvars(id _Nullable object) OBJC_ARC_UNAVAILABLE;

/* An object as a plain pointer, without a change of owner, and back. */
typedef const void *objc_objectptr_t;
OBJC_EXPORT id _Nullable objc_retainedObject(objc_objectptr_t _Nullable pointer);
OBJC_EXPORT id _Nullable objc_unretainedObject(objc_objectptr_t _Nullable pointer);
OBJC_EXPORT objc_objectptr_t _Nullable objc_unretainedPointer(id _Nullable object);

#pragma clang assume_nonnull end

#endif
