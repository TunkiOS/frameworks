/* Function-like macros of <mach/mach_init.h>. */
#ifndef _SYSROOT_MACROS_MACH_MACH_INIT_H_
#define _SYSROOT_MACROS_MACH_MACH_INIT_H_

/* The calling task's own port, which the C library keeps in a variable. */
#define mach_task_self() mach_task_self_
#define current_task() mach_task_self()

#endif
