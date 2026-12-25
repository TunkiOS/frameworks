/* Function-like macros of <os/base.h>: attribute shorthands that take
   arguments, token helpers, typed enumerations and optimizer hints. */
#ifndef _SYSROOT_MACROS_OS_BASE_H_
#define _SYSROOT_MACROS_OS_BASE_H_

/* Alignment in bytes, for a type or an object. */
#define OS_ALIGNED(n) __attribute__((__aligned__(n)))

/* printf-style checking: positions of the format and of its first argument. */
#define OS_FORMAT_PRINTF(x, y) __attribute__((__format__(__printf__, x, y)))

/* The value of x, which is most often v. */
#define OS_EXPECT(x, v) __builtin_expect((x), (v))

/* The optimizer may take expr to be true. It is not evaluated. */
#define OS_COMPILER_CAN_ASSUME(expr) __builtin_assume(expr)

/* Hide a declaration from Swift, or from Swift's async contexts, with the
   reason; or give it another name there. */
#define OS_SWIFT_UNAVAILABLE(_msg) \
    __attribute__((__availability__(swift, unavailable, message = _msg)))
#define OS_SWIFT_UNAVAILABLE_FROM_ASYNC(msg) \
    __attribute__((__swift_attr__("@_unavailableFromAsync(message: \"" msg "\")")))
#define OS_SWIFT_NAME(_name) __attribute__((__swift_name__(#_name)))

/* A string literal of the argument, as spelled or after macro expansion. */
#define __OS_STRINGIFY(s) #s
#define OS_STRINGIFY(s) __OS_STRINGIFY(s)

/* One token made of two, as spelled or after macro expansion. */
#define __OS_CONCAT(x, y) x ## y
#define OS_CONCAT(x, y) __OS_CONCAT(x, y)

/* Enumerations with a fixed underlying type, named _name with _t added. The
   enumerators follow the type. Plain ones may gain values later, closed ones
   may not, and options are sets of bits. */
#define __sysroot_os_enum(_marks, _name, _type, ...) \
    typedef enum _marks : _type { __VA_ARGS__ } _name ## _t
/* An OS_ENUM says nothing about cases to come, so Swift sees a structure
   with a raw value (OSLogType) and not an enumeration. */
#define OS_ENUM(_name, _type, ...) \
    __sysroot_os_enum(, _name, _type, __VA_ARGS__)
#define OS_CLOSED_ENUM(_name, _type, ...) \
    __sysroot_os_enum(__OS_ENUM_ATTR_CLOSED, _name, _type, __VA_ARGS__)
#define OS_OPTIONS(_name, _type, ...) \
    __sysroot_os_enum(__OS_ENUM_ATTR __OS_OPTIONS_ATTR, _name, _type, __VA_ARGS__)
#define OS_CLOSED_OPTIONS(_name, _type, ...) \
    __sysroot_os_enum(__OS_ENUM_ATTR_CLOSED __OS_OPTIONS_ATTR, _name, _type, __VA_ARGS__)

/* The optimizer may not carry memory contents across this point. */
#define os_compiler_barrier() __asm__ __volatile__("" : : : "memory")

/* Placed after a call at the end of a function, keeps that call from
   becoming a jump: something is left to do once it returns. */
#define os_prevent_tail_call_optimization() __asm__ __volatile__("")

/* Nonzero if the compiler can work out expr while it compiles. */
#define os_is_compile_time_constant(expr) __builtin_constant_p(expr)

/* Pointer bounds: N elements, or N bytes. They have an effect only under
   clang's -fbounds-safety (<ptrcheck.h>). */
#define OS_COUNTED_BY(N) __counted_by(N)
#define OS_SIZED_BY(N) __sized_by(N)

#endif
