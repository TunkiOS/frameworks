/* Function-like macros of <mach/i386/thread_status.h>: checks of a state's
 * flavor. */
#ifndef _SYSROOT_MACROS_MACH_I386_THREAD_STATUS_H_
#define _SYSROOT_MACROS_MACH_I386_THREAD_STATUS_H_

/* Whether a flavor writes the general registers. */
#define FLAVOR_MODIFIES_CORE_CPU_REGISTERS(x) \
    ((x) == x86_THREAD_STATE || (x) == x86_THREAD_STATE32 || (x) == x86_THREAD_STATE64 || \
     (x) == x86_THREAD_FULL_STATE64)

/* Whether a number is a flavor of thread state: 14 and 15 are not in use. */
#define VALID_THREAD_STATE_FLAVOR(x) \
    (((x) >= x86_THREAD_STATE32 && (x) <= THREAD_STATE_NONE) || \
     ((x) >= x86_AVX_STATE32 && (x) < THREAD_STATE_FLAVORS))

#endif
