/* Function-like macro of <mach/policy.h>. */
#ifndef _SYSROOT_MACROS_MACH_POLICY_H_
#define _SYSROOT_MACROS_MACH_POLICY_H_

/* Whether a value is none of the scheduling policies. */
#define invalid_policy(policy) \
    ((policy) != POLICY_TIMESHARE && (policy) != POLICY_RR && (policy) != POLICY_FIFO)

#endif
