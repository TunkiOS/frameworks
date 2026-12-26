/* Blocks as items of work, which can be waited for, followed and cancelled,
 * and have a quality of service. See "Dispatch Block" in Apple's
 * documentation. */
#ifndef _SYSROOT_DISPATCH_BLOCK_H
#define _SYSROOT_DISPATCH_BLOCK_H

#include <dispatch/queue.h>

#ifdef __BLOCKS__

OS_ASSUME_NONNULL_BEGIN

/* A barrier; apart from the work that makes it; with the current thread's
 * context; without a quality of service; or with the queue's or with its own
 * where the two differ. */
typedef enum __attribute__((__flag_enum__, __enum_extensibility__(open), __swift_name__("__dispatch_block_flags_t"))) : unsigned long {
    DISPATCH_BLOCK_BARRIER = 0x01,
    DISPATCH_BLOCK_DETACHED = 0x02,
    DISPATCH_BLOCK_ASSIGN_CURRENT = 0x04,
    DISPATCH_BLOCK_NO_QOS_CLASS = 0x08,
    DISPATCH_BLOCK_INHERIT_QOS_CLASS = 0x10,
    DISPATCH_BLOCK_ENFORCE_QOS_CLASS = 0x20
} dispatch_block_flags_t;

/* An item made of a block, on the heap; and a block run as one at once. */
OS_EXPORT DISPATCH_RETURNS_RETAINED_BLOCK dispatch_block_t
dispatch_block_create(dispatch_block_flags_t flags, dispatch_block_t block) OS_NOTHROW OS_WARN_RESULT;
OS_EXPORT DISPATCH_RETURNS_RETAINED_BLOCK dispatch_block_t
dispatch_block_create_with_qos_class(dispatch_block_flags_t flags, dispatch_qos_class_t qos_class,
                                     int relative_priority, dispatch_block_t block) OS_NOTHROW OS_WARN_RESULT;
OS_EXPORT void dispatch_block_perform(dispatch_block_flags_t flags, OS_NOESCAPE dispatch_block_t block) OS_NOTHROW;

/* Waiting for an item, 0 if it was done in time; running another after it;
 * and cancelling it, which only stops one that has not started. */
OS_EXPORT intptr_t dispatch_block_wait(dispatch_block_t block, dispatch_time_t timeout) OS_NOTHROW;
OS_EXPORT void dispatch_block_notify(dispatch_block_t block, dispatch_queue_t queue, dispatch_block_t notification)
    OS_NOTHROW;
OS_EXPORT void dispatch_block_cancel(dispatch_block_t block) OS_NOTHROW;
OS_EXPORT intptr_t dispatch_block_testcancel(dispatch_block_t block) OS_NOTHROW OS_PURE OS_WARN_RESULT;

OS_ASSUME_NONNULL_END

#endif

#endif
