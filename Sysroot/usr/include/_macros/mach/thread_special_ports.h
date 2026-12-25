/* Function-like macros of <mach/thread_special_ports.h>. */
#ifndef _SYSROOT_MACROS_MACH_THREAD_SPECIAL_PORTS_H_
#define _SYSROOT_MACROS_MACH_THREAD_SPECIAL_PORTS_H_

/* Read or replace a thread's kernel port. */
#define thread_get_kernel_port(thread, port) \
    thread_get_special_port((thread), THREAD_KERNEL_PORT, (port))
#define thread_set_kernel_port(thread, port) \
    thread_set_special_port((thread), THREAD_KERNEL_PORT, (port))

#endif
