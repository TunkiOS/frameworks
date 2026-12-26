/* Groups: a count of work, to wait until it is none. See
 * dispatch_group_create(3). */
#ifndef _SYSROOT_DISPATCH_GROUP_H
#define _SYSROOT_DISPATCH_GROUP_H

#include <dispatch/queue.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_DISPATCH_TYPE(group, object, OS_dispatch_object, "DispatchGroup");

OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_group_t dispatch_group_create(void)
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchGroup.init());

/* Counting by hand. */
OS_EXPORT void dispatch_group_enter(dispatch_group_t group) OS_NOTHROW OS_SWIFT_NAME(DispatchGroup.enter(self:));
OS_EXPORT void dispatch_group_leave(dispatch_group_t group) OS_NOTHROW OS_SWIFT_NAME(DispatchGroup.leave(self:));

/* 0 if the count was none in time. */
OS_EXPORT intptr_t dispatch_group_wait(dispatch_group_t group, dispatch_time_t timeout)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

/* Work that counts while it waits and runs, and work for when the count is
 * none. */
OS_EXPORT void dispatch_group_async_f(dispatch_group_t group, dispatch_queue_t queue, void *_Nullable context,
                                      dispatch_function_t work) OS_NOTHROW;
OS_EXPORT void dispatch_group_notify_f(dispatch_group_t group, dispatch_queue_t queue, void *_Nullable context,
                                       dispatch_function_t work) OS_NOTHROW;
#ifdef __BLOCKS__
OS_EXPORT void dispatch_group_async(dispatch_group_t group, dispatch_queue_t queue, dispatch_block_t block)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_group_notify(dispatch_group_t group, dispatch_queue_t queue, dispatch_block_t block)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
#endif

OS_ASSUME_NONNULL_END

#endif
