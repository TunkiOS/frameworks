/*
 * A lock of four bytes. A thread that has to wait sleeps in the kernel,
 * which knows the owner and lends it the waiter's priority; only the owner
 * may unlock it, and it is given up in no order. See os_unfair_lock_lock in
 * Apple's documentation.
 */
#ifndef _SYSROOT_OS_LOCK_H
#define _SYSROOT_OS_LOCK_H

#include <os/base.h>
#include <stdbool.h>
#include <stdint.h>

#define OS_LOCK_API_VERSION 20160309
#define OS_UNFAIR_LOCK_AVAILABILITY \
    __API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))

typedef struct os_unfair_lock_s {
    uint32_t _os_unfair_lock_opaque;
} os_unfair_lock, *os_unfair_lock_t;

/* A lock nobody has: all zeros. */
#ifndef __cplusplus
#define OS_UNFAIR_LOCK_INIT ((struct os_unfair_lock_s){ ._os_unfair_lock_opaque = 0 })
#else
#define OS_UNFAIR_LOCK_INIT os_unfair_lock_s()
#endif

/* How to wait: at once in the kernel, or spinning for a while as long as
 * the owner runs. */
typedef enum __attribute__((__flag_enum__, __enum_extensibility__(open), __swift_name__("__os_unfair_lock_flags_t"))) : uint32_t {
    OS_UNFAIR_LOCK_FLAG_NONE = 0,
    OS_UNFAIR_LOCK_FLAG_ADAPTIVE_SPIN = 0x40000
} os_unfair_lock_flags_t;

OS_ASSUME_NONNULL_BEGIN

OS_EXPORT void os_unfair_lock_lock(os_unfair_lock_t lock) OS_NOTHROW;
OS_EXPORT void os_unfair_lock_lock_with_flags(os_unfair_lock_t lock, os_unfair_lock_flags_t flags) OS_NOTHROW;
OS_EXPORT bool os_unfair_lock_trylock(os_unfair_lock_t lock) OS_NOTHROW OS_WARN_RESULT;
OS_EXPORT void os_unfair_lock_unlock(os_unfair_lock_t lock) OS_NOTHROW;

/* End the program unless this thread has the lock, or if it has it. */
OS_EXPORT void os_unfair_lock_assert_owner(const os_unfair_lock *lock) OS_NOTHROW;
OS_EXPORT void os_unfair_lock_assert_not_owner(const os_unfair_lock *lock) OS_NOTHROW;

OS_ASSUME_NONNULL_END

#endif
