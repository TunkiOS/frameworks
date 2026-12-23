/*
 * What the sysroot adds to an <os/lock.h> that predates the unfair lock's
 * options: their type, which the os overlay's OSAllocatedUnfairLockFlags
 * converts to, with the names, type and values of the macOS SDK's
 * declaration. Swift sees it, as against that SDK, as the option set
 * __os_unfair_lock_flags_t. Scripts/darwin-sysroot.sh includes it from the
 * os.lock module's header only when <os/lock.h> lacks the type.
 */
#ifndef _OS_LOCK_SYSROOT_ADDITIONS_H
#define _OS_LOCK_SYSROOT_ADDITIONS_H

#include <stdint.h>

/* Options for taking an unfair lock. */
typedef enum __attribute__((flag_enum, enum_extensibility(open))) : uint32_t {
    /* No options. Swift uses OSAllocatedUnfairLockFlags instead. */
    OS_UNFAIR_LOCK_FLAG_NONE __attribute__((availability(swift, unavailable))) = 0x00000000,
    /* Spin while the owner runs, rather than block at once. */
    OS_UNFAIR_LOCK_FLAG_ADAPTIVE_SPIN __attribute__((availability(swift, unavailable))) = 0x00040000,
} os_unfair_lock_flags_t __attribute__((swift_private));

#endif
