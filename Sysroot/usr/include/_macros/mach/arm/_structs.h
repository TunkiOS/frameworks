/* Function-like macros of <mach/arm/_structs.h>: access to the pointers in a
 * 64-bit thread state (an lvalue, not its address). The state declared here
 * holds plain addresses, so nothing is signed or stripped. */
#ifndef _SYSROOT_MACROS_MACH_ARM__STRUCTS_H_
#define _SYSROOT_MACROS_MACH_ARM__STRUCTS_H_

/* The program counter, as an integer and as a function pointer. */
#define __darwin_arm_thread_state64_get_pc(ts) ((ts).__pc)
#define __darwin_arm_thread_state64_get_pc_fptr(ts) ((void *)(__UINTPTR_TYPE__)(ts).__pc)
#define __darwin_arm_thread_state64_set_pc_fptr(ts, fptr) \
    ((ts).__pc = (__UINTPTR_TYPE__)(fptr))
#define __darwin_arm_thread_state64_set_pc_presigned_fptr(ts, presigned_fptr) \
    __darwin_arm_thread_state64_set_pc_fptr(ts, presigned_fptr)

/* The link register, likewise. */
#define __darwin_arm_thread_state64_get_lr(ts) ((ts).__lr)
#define __darwin_arm_thread_state64_get_lr_fptr(ts) ((void *)(__UINTPTR_TYPE__)(ts).__lr)
#define __darwin_arm_thread_state64_set_lr_fptr(ts, fptr) \
    ((ts).__lr = (__UINTPTR_TYPE__)(fptr))
#define __darwin_arm_thread_state64_set_lr_presigned_fptr(ts, presigned_fptr) \
    __darwin_arm_thread_state64_set_lr_fptr(ts, presigned_fptr)

/* The stack and frame pointers: read as integers, set from pointers. */
#define __darwin_arm_thread_state64_get_sp(ts) ((ts).__sp)
#define __darwin_arm_thread_state64_set_sp(ts, ptr) ((ts).__sp = (__UINTPTR_TYPE__)(ptr))
#define __darwin_arm_thread_state64_get_fp(ts) ((ts).__fp)
#define __darwin_arm_thread_state64_set_fp(ts, ptr) ((ts).__fp = (__UINTPTR_TYPE__)(ptr))

/* Remove pointer signatures from the state: there are none. */
#define __darwin_arm_thread_state64_ptrauth_strip(ts) ((void)(ts))

#endif
