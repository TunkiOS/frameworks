/* Workloops: serial queues that run their items by priority, not in order.
 * See dispatch_workloop_t in Apple's documentation. */
#ifndef _SYSROOT_DISPATCH_WORKLOOP_H
#define _SYSROOT_DISPATCH_WORKLOOP_H

#include <dispatch/queue.h>
#include <os/workgroup.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_DISPATCH_QUEUE_TYPE(workloop, queue, OS_dispatch_queue_serial_executor, "DispatchWorkloop");

/* A new one; the second can still be changed, until dispatch_activate(). */
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_workloop_t dispatch_workloop_create(const char *_Nullable label)
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchWorkloop.init(__label:));
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_workloop_t dispatch_workloop_create_inactive(const char *_Nullable label)
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* What to do around each item, and the workgroup its thread joins. */
OS_EXPORT void dispatch_workloop_set_autorelease_frequency(dispatch_workloop_t workloop,
                                                           dispatch_autorelease_frequency_t frequency)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_workloop_set_os_workgroup(dispatch_workloop_t workloop, os_workgroup_t workgroup)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

OS_ASSUME_NONNULL_END

#endif
