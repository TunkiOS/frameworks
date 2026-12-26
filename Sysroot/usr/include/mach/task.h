/* Tasks: the threads of one, and stopping them all. */
#ifndef _SYSROOT_MACH_TASK_H
#define _SYSROOT_MACH_TASK_H

#include <mach/mach_types.h>

__BEGIN_DECLS

extern kern_return_t task_create(task_t parent, ledger_array_t ledgers, mach_msg_type_number_t ledger_count,
                                 boolean_t inherit_memory, task_t *child);

/* The threads, in memory the caller releases with vm_deallocate(), after
 * the right to each thread. */
extern kern_return_t task_threads(task_inspect_t task, thread_act_array_t *threads, mach_msg_type_number_t *count);

/* Suspensions are counted, as a thread's are. */
extern kern_return_t task_suspend(task_read_t task);
extern kern_return_t task_resume(task_read_t task);

__END_DECLS

#endif
