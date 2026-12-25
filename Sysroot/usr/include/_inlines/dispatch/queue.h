/* Inline functions of <dispatch/queue.h>: the main queue. */
#ifndef _SYSROOT_INLINES_DISPATCH_QUEUE_H_
#define _SYSROOT_INLINES_DISPATCH_QUEUE_H_

DISPATCH_ASSUME_NONNULL_BEGIN

/* The queue the main thread runs, a structure the library exports. */
DISPATCH_INLINE DISPATCH_ALWAYS_INLINE DISPATCH_CONST DISPATCH_NOTHROW DISPATCH_SWIFT_UNAVAILABLE("")
dispatch_queue_main_t dispatch_get_main_queue(void)
{
    return DISPATCH_GLOBAL_OBJECT(dispatch_queue_main_t, _dispatch_main_q);
}

DISPATCH_ASSUME_NONNULL_END

#endif
