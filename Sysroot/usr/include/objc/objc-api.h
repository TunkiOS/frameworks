/* Attributes for what the Objective-C runtime's headers declare. Each is an
 * attribute of clang's; see "Attributes in Clang". */
#ifndef _SYSROOT_OBJC_API_H
#define _SYSROOT_OBJC_API_H

#include <os/availability.h>

/* The language is Objective-C 2.0, and there is no garbage collector. */
#define OBJC_API_VERSION 2
#define OBJC_NO_GC 1

/* Linkage. */
#ifdef __cplusplus
#define OBJC_EXTERN extern "C"
#else
#define OBJC_EXTERN extern
#endif
#define OBJC_EXPORT OBJC_EXTERN __attribute__((__visibility__("default")))

/* objc_msgSend() and its like have the type of the method they call. They
 * are declared as void (void), for the caller to cast, unless the program
 * asks for the old variadic types; Swift reads those, and leaves out a
 * variadic function. */
#ifndef OBJC_OLD_DISPATCH_PROTOTYPES
#ifdef __swift__
#define OBJC_OLD_DISPATCH_PROTOTYPES 1
#else
#define OBJC_OLD_DISPATCH_PROTOTYPES 0
#endif
#endif

/* Classes, methods and arguments. */
#define OBJC_ROOT_CLASS __attribute__((__objc_root_class__))
#ifdef __OBJC__
#define OBJC_RETURNS_RETAINED __attribute__((__ns_returns_retained__))
#else
#define OBJC_RETURNS_RETAINED
#endif
#define OBJC_NOESCAPE __attribute__((__noescape__))

/* What cannot be used from Swift, with what to write instead, and what
 * automatic reference counting does itself. */
#define OBJC_SWIFT_UNAVAILABLE(instead) __attribute__((__availability__(swift, unavailable, message = instead)))
#if __has_feature(objc_arc)
#define OBJC_ARC_UNAVAILABLE __attribute__((__unavailable__("automatic reference counting does this")))
#else
#define OBJC_ARC_UNAVAILABLE
#endif

/* A result or an argument that is never nil, said to Swift alone: other
 * programs have never been told, and would get new warnings. */
#ifdef __swift__
#define _SYSROOT_SWIFT_NONNULL _Nonnull
#else
#define _SYSROOT_SWIFT_NONNULL
#endif

#endif
