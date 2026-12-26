/* Stopping a thread, and reading what it was doing. */
#ifndef _SYSROOT_MACH_THREAD_ACT_H
#define _SYSROOT_MACH_THREAD_ACT_H

#include <mach/mach_types.h>
#include <mach/thread_info.h>
#include <mach/thread_status.h>

__BEGIN_DECLS

/* Suspensions are counted: the thread runs when each has been undone. */
extern kern_return_t thread_suspend(thread_read_t thread);
extern kern_return_t thread_resume(thread_read_t thread);

/* `count` is the size of the result in words, on the way in and out. */
extern kern_return_t thread_info(thread_inspect_t thread, thread_flavor_t flavor, thread_info_t info,
                                 mach_msg_type_number_t *count);
extern kern_return_t thread_get_state(thread_read_t thread, thread_state_flavor_t flavor, thread_state_t state,
                                      mach_msg_type_number_t *count);

__END_DECLS

#endif
