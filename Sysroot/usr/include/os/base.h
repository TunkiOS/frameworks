/* Attributes that the headers under os/ and dispatch/ put on what they
 * declare. Each is an attribute of clang's; see "Attributes in Clang". */
#ifndef _SYSROOT_OS_BASE_H
#define _SYSROOT_OS_BASE_H

#include <os/availability.h>
#include <sys/cdefs.h>

/* Linkage. */
#ifdef __cplusplus
#define _SYSROOT_EXTERN extern "C"
#else
#define _SYSROOT_EXTERN extern
#endif
#define OS_EXPORT _SYSROOT_EXTERN __attribute__((__visibility__("default")))
#define OS_INLINE static __inline__

/* Functions. */
#define OS_ALWAYS_INLINE __attribute__((__always_inline__))
#define OS_NOINLINE __attribute__((__noinline__))
#define OS_NORETURN __attribute__((__noreturn__))
#define OS_NOTHROW __attribute__((__nothrow__))
#define OS_CONST __attribute__((__const__))
#define OS_PURE __attribute__((__pure__))
#define OS_MALLOC __attribute__((__malloc__))
#define OS_WARN_RESULT __attribute__((__warn_unused_result__))
#define OS_OVERLOADABLE __attribute__((__overloadable__))
#define OS_FORMAT_PRINTF(format, first) __attribute__((__format__(__printf__, format, first)))

/* Pointers. */
#define OS_NONNULL1 __attribute__((__nonnull__(1)))
#define OS_NONNULL2 __attribute__((__nonnull__(2)))
#define OS_NONNULL3 __attribute__((__nonnull__(3)))
#define OS_NONNULL_ALL __attribute__((__nonnull__))
#define OS_ASSUME_NONNULL_BEGIN _Pragma("clang assume_nonnull begin")
#define OS_ASSUME_NONNULL_END _Pragma("clang assume_nonnull end")

/* Blocks that are called before the function returns, and variables. */
#define OS_NOESCAPE __attribute__((__noescape__))
#define OS_UNUSED __attribute__((__unused__))

/* Names in Swift. */
#define OS_SWIFT_NAME(name) __attribute__((__swift_name__(#name)))
#define OS_SWIFT_UNAVAILABLE(why) __attribute__((__availability__(swift, unavailable, message = why)))

#endif
