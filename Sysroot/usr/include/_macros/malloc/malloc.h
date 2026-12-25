/* Function-like macros of <malloc/malloc.h>: the names of a zone's members,
 * and a Swift name for an enumerator. */
#ifndef _SYSROOT_MACROS_MALLOC_MALLOC_H_
#define _SYSROOT_MACROS_MALLOC_MALLOC_H_

/* A member that points to a function of the zone, to one of its introspection
 * table, or to that table. arm64e signs them (seen in the member types the
 * compiler reports there on macOS 27); elsewhere they are plain pointers. */
#if __has_feature(ptrauth_calls)
#define MALLOC_ZONE_FN_PTR(fn) \
    __ptrauth(0, 0, __builtin_ptrauth_string_discriminator("malloc_zone_fn." #fn)) fn
#define MALLOC_INTROSPECT_FN_PTR(fn) \
    __ptrauth(0, 1, __builtin_ptrauth_string_discriminator("malloc_introspect_fn." #fn)) fn
#define MALLOC_INTROSPECT_TBL_PTR(ptr) \
    __ptrauth(2, 0, __builtin_ptrauth_string_discriminator("malloc_introspect_tbl")) ptr
#else
#define MALLOC_ZONE_FN_PTR(fn) fn
#define MALLOC_INTROSPECT_FN_PTR(fn) fn
#define MALLOC_INTROSPECT_TBL_PTR(ptr) ptr
#endif

#define MALLOC_SWIFT_NAME(x) __attribute__((__swift_name__(#x)))

#endif
