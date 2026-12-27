/* The ports every program has: its task's, its threads' and the host's. */
#ifndef _SYSROOT_MACH_MACH_INIT_H
#define _SYSROOT_MACH_MACH_INIT_H

#include <mach/mach_types.h>
#include <mach/vm_page_size.h>

__BEGIN_DECLS

/* This task, for the program's whole life. It need not be released. */
extern mach_port_t mach_task_self_ __attribute__((__swift_attr__("nonisolated(unsafe)")));
#define mach_task_self() mach_task_self_

/* Each call of these gives a reference to the caller, who releases it with
 * mach_port_deallocate(). */
extern mach_port_t mach_thread_self(void);
extern mach_port_t mach_host_self(void);

__END_DECLS

#endif
