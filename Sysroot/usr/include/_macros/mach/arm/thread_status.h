/* Function-like macros of <mach/arm/thread_status.h>: checks of a state's
 * flavor, and the public names of the accessors in <mach/arm/_structs.h>. */
#ifndef _SYSROOT_MACROS_MACH_ARM_THREAD_STATUS_H_
#define _SYSROOT_MACROS_MACH_ARM_THREAD_STATUS_H_

/* No flavor is valid beyond the ones declared. */
#define ARM_STATE_FLAVOR_IS_OTHER_VALID(_flavor_) 0

/* Whether a flavor writes the general registers. */
#define FLAVOR_MODIFIES_CORE_CPU_REGISTERS(x) \
    ((x) == ARM_THREAD_STATE || (x) == ARM_THREAD_STATE32 || (x) == ARM_THREAD_STATE64)

/* Whether a number is one of the flavors that every arm processor has. The
 * counters and the matrix extension's states are not among them. */
#define VALID_THREAD_STATE_FLAVOR(x) \
    (((x) >= ARM_THREAD_STATE && (x) <= ARM_EXCEPTION_STATE64) || \
     (x) == ARM_THREAD_STATE32 || (x) == ARM_EXCEPTION_STATE64_V2 || \
     ((x) >= ARM_DEBUG_STATE32 && (x) <= ARM_NEON_STATE64) || \
     (x) == ARM_PAGEIN_STATE || ARM_STATE_FLAVOR_IS_OTHER_VALID(x))

/* Read and set the pointers in an arm_thread_state64_t. */
#define arm_thread_state64_get_pc(ts) \
    __darwin_arm_thread_state64_get_pc(ts)
#define arm_thread_state64_get_pc_fptr(ts) \
    __darwin_arm_thread_state64_get_pc_fptr(ts)
#define arm_thread_state64_set_pc_fptr(ts, fptr) \
    __darwin_arm_thread_state64_set_pc_fptr(ts, fptr)
#define arm_thread_state64_set_pc_presigned_fptr(ts, fptr) \
    __darwin_arm_thread_state64_set_pc_presigned_fptr(ts, fptr)
#define arm_thread_state64_get_lr(ts) \
    __darwin_arm_thread_state64_get_lr(ts)
#define arm_thread_state64_get_lr_fptr(ts) \
    __darwin_arm_thread_state64_get_lr_fptr(ts)
#define arm_thread_state64_set_lr_fptr(ts, fptr) \
    __darwin_arm_thread_state64_set_lr_fptr(ts, fptr)
#define arm_thread_state64_set_lr_presigned_fptr(ts, fptr) \
    __darwin_arm_thread_state64_set_lr_presigned_fptr(ts, fptr)
#define arm_thread_state64_get_sp(ts) \
    __darwin_arm_thread_state64_get_sp(ts)
#define arm_thread_state64_set_sp(ts, ptr) \
    __darwin_arm_thread_state64_set_sp(ts, ptr)
#define arm_thread_state64_get_fp(ts) \
    __darwin_arm_thread_state64_get_fp(ts)
#define arm_thread_state64_set_fp(ts, ptr) \
    __darwin_arm_thread_state64_set_fp(ts, ptr)
#define arm_thread_state64_ptrauth_strip(ts) \
    __darwin_arm_thread_state64_ptrauth_strip(ts)

#endif
