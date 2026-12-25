/* Function-like macro of <malloc/_malloc_type.h>. */
#ifndef _SYSROOT_MACROS_MALLOC__MALLOC_TYPE_H_
#define _SYSROOT_MACROS_MALLOC__MALLOC_TYPE_H_

/* Let the compiler turn a call of an allocator into one of override, which
 * also takes a number for the type allocated; it learns the type from
 * parameter type_param_pos, the size. Only under -ftyped-memory-operations,
 * and where the system has the typed functions (macOS 14). */
#if __has_feature(typed_memory_operations) && __has_attribute(typed_memory_operation) \
    && defined(__ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__) \
    && __ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__ >= 140000
#define _MALLOC_TYPED(override, type_param_pos) \
    __attribute__((__typed_memory_operation__(override, type_param_pos)))
#else
#define _MALLOC_TYPED(override, type_param_pos)
#endif

#endif
