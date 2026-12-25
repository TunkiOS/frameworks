/* Function-like macros of <dispatch/base.h>: attributes, compiler hints and
   enumerations for libdispatch's declarations. */
#ifndef _SYSROOT_MACROS_DISPATCH_BASE_H_
#define _SYSROOT_MACROS_DISPATCH_BASE_H_

/* Not for use, with an explanation; the two platform forms are for systems
   this sysroot is not for, and so say nothing here. */
#define DISPATCH_UNAVAILABLE_MSG(msg) __attribute__((__unavailable__(msg)))
#define DISPATCH_LINUX_UNAVAILABLE()
#define DISPATCH_FREEBSD_UNAVAILABLE()

/* Bind a declaration to the second version of the function's symbol. */
#define DISPATCH_ALIAS_V2(sym) __asm__("_" #sym "$V2")

/* Tell the optimizer the likely value of x; keep it from moving memory
   accesses across this point; let it take expr as true. */
#define DISPATCH_EXPECT(x, v) __builtin_expect((x), (v))
#define dispatch_compiler_barrier() __asm__ __volatile__("" : : : "memory")
#define DISPATCH_COMPILER_CAN_ASSUME(expr) __builtin_assume(expr)

/* The pointer is to X elements, or to X bytes. */
#define DISPATCH_COUNTED_BY(X) __counted_by(X)
#define DISPATCH_SIZED_BY(X) __sized_by(X)

/* Declare name_t, an enumeration stored in the given integer type; the
   enumerators are the remaining arguments. OPTIONS is for sets of flags. */
#define DISPATCH_ENUM(name, type, ...) \
    typedef enum __DISPATCH_ENUM_ATTR : type { __VA_ARGS__ } name##_t
#define DISPATCH_OPTIONS(name, type, ...) \
    typedef enum __DISPATCH_OPTIONS_ATTR __DISPATCH_ENUM_ATTR : type { __VA_ARGS__ } name##_t

/* Availability of one enumerator, as API_AVAILABLE and API_DEPRECATED state
   it for a declaration. */
#define DISPATCH_ENUM_API_AVAILABLE(...) API_AVAILABLE(__VA_ARGS__)
#define DISPATCH_ENUM_API_DEPRECATED(...) API_DEPRECATED(__VA_ARGS__)
#define DISPATCH_ENUM_API_DEPRECATED_WITH_REPLACEMENT(...) API_DEPRECATED_WITH_REPLACEMENT(__VA_ARGS__)

/* Hidden from Swift, with an explanation. The second form is for what the
   Swift overlay replaces, and is only there when Swift reads the header. */
#define DISPATCH_SWIFT_UNAVAILABLE(_msg) __attribute__((__availability__(swift, unavailable, message=_msg)))
#if defined(__swift__)
#define DISPATCH_SWIFT3_UNAVAILABLE(_msg) DISPATCH_SWIFT_UNAVAILABLE(_msg)
#else
#define DISPATCH_SWIFT3_UNAVAILABLE(_msg)
#endif

/* The name the declaration has in Swift, written without quotes. */
#define DISPATCH_SWIFT_NAME(_name) __attribute__((__swift_name__(#_name)))

#endif
