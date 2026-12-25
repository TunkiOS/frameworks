/* Macros of <dispatch/object.h> that take a dispatch object of several types
   and call the function for the type it has. They are here, after the
   declarations, because the header also declares functions of these names. */
#ifndef _SYSROOT_INLINES_DISPATCH_OBJECT_H_
#define _SYSROOT_INLINES_DISPATCH_OBJECT_H_

#if __has_extension(c_generic_selections)

/* Wait for a block object, group or semaphore, up to a time. */
#define dispatch_wait(object, timeout) \
    _Generic((object), \
        dispatch_block_t: dispatch_block_wait, \
        dispatch_group_t: dispatch_group_wait, \
        dispatch_semaphore_t: dispatch_semaphore_wait)((object), (timeout))

/* Submit a block to a queue once a block object or group is done. */
#define dispatch_notify(object, queue, notification_block) \
    _Generic((object), \
        dispatch_block_t: dispatch_block_notify, \
        dispatch_group_t: dispatch_group_notify)((object), (queue), (notification_block))

/* Cancel a block object or a source, or ask whether it was cancelled. */
#define dispatch_cancel(object) \
    _Generic((object), \
        dispatch_block_t: dispatch_block_cancel, \
        dispatch_source_t: dispatch_source_cancel)((object))
#define dispatch_testcancel(object) \
    _Generic((object), \
        dispatch_block_t: dispatch_block_testcancel, \
        dispatch_source_t: dispatch_source_testcancel)((object))

#endif

#endif
