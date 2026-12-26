/* Counting semaphores. See dispatch_semaphore_create(3). */
#ifndef _SYSROOT_DISPATCH_SEMAPHORE_H
#define _SYSROOT_DISPATCH_SEMAPHORE_H

#include <dispatch/object.h>
#include <dispatch/time.h>
#include <stdint.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_DISPATCH_TYPE(semaphore, object, OS_dispatch_object, "DispatchSemaphore");

OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_semaphore_t dispatch_semaphore_create(intptr_t value)
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchSemaphore.init(value:));

/* Takes one, waiting until there is one: 0 if it came in time. */
OS_EXPORT intptr_t dispatch_semaphore_wait(dispatch_semaphore_t semaphore, dispatch_time_t timeout)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

/* Gives one: not 0 if that wakes a thread. */
OS_EXPORT intptr_t dispatch_semaphore_signal(dispatch_semaphore_t semaphore) OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

OS_ASSUME_NONNULL_END

#endif
