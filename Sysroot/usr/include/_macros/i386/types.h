/* Function-like macro of <i386/types.h>. */
#ifndef _SYSROOT_MACROS_I386_TYPES_H_
#define _SYSROOT_MACROS_I386_TYPES_H_

/* A pointer as a user-space address, an integer. */
#define CAST_USER_ADDR_T(a_ptr) ((user_addr_t)((__UINTPTR_TYPE__)(a_ptr)))

#endif
