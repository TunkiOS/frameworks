/*
 * Sending messages from C: the functions the compiler calls for a message
 * expression. Each finds the method and jumps to it with the arguments as
 * they are, so call it through a pointer to a function of the method's type
 * (objc-api.h says why it is declared as it is).
 */
#ifndef _SYSROOT_OBJC_MESSAGE_H
#define _SYSROOT_OBJC_MESSAGE_H

#include <objc/objc.h>
#include <objc/runtime.h>

/* A message to super: the object, and the class to look from, which is the
 * superclass of the one the calling method is in. */
struct objc_super {
    __unsafe_unretained _Nonnull id receiver;
    __unsafe_unretained _Nonnull Class super_class;
};

#if OBJC_OLD_DISPATCH_PROTOTYPES
OBJC_EXPORT id _Nullable objc_msgSend(id _Nullable object, SEL _Nonnull selector, ...);
OBJC_EXPORT id _Nullable objc_msgSendSuper(struct objc_super *_Nonnull super, SEL _Nonnull selector, ...);
#else
OBJC_EXPORT void objc_msgSend(void);
OBJC_EXPORT void objc_msgSendSuper(void);
#endif

/* For a method that returns a structure in memory. arm64 returns those
 * through a register of its own, and needs no other function. */
#ifdef __arm64__
#define _SYSROOT_OBJC_STRET __attribute__((__unavailable__("objc_msgSend() serves on arm64")))
#else
#define _SYSROOT_OBJC_STRET
#endif
#if OBJC_OLD_DISPATCH_PROTOTYPES
OBJC_EXPORT void objc_msgSend_stret(id _Nullable object, SEL _Nonnull selector, ...) _SYSROOT_OBJC_STRET;
OBJC_EXPORT void objc_msgSendSuper_stret(struct objc_super *_Nonnull super, SEL _Nonnull selector, ...)
    _SYSROOT_OBJC_STRET;
#else
OBJC_EXPORT void objc_msgSend_stret(void) _SYSROOT_OBJC_STRET;
OBJC_EXPORT void objc_msgSendSuper_stret(void) _SYSROOT_OBJC_STRET;
#endif

/* On x86_64, for a method that returns one or two long doubles, which are
 * 0 in answer to nil. */
#ifdef __x86_64__
#if OBJC_OLD_DISPATCH_PROTOTYPES
OBJC_EXPORT long double objc_msgSend_fpret(id _Nullable object, SEL _Nonnull selector, ...);
#ifndef __cplusplus
OBJC_EXPORT _Complex long double objc_msgSend_fp2ret(id _Nullable object, SEL _Nonnull selector, ...);
#endif
#else
OBJC_EXPORT void objc_msgSend_fpret(void);
OBJC_EXPORT void objc_msgSend_fp2ret(void);
#endif
#endif

#endif
