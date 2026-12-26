/*
 * Queues. A serial one runs one item at a time, in order; a concurrent one
 * starts items in order and lets them overlap. See dispatch_queue_create(3),
 * dispatch_async(3), dispatch_apply(3) and dispatch_after(3).
 */
#ifndef _SYSROOT_DISPATCH_QUEUE_H
#define _SYSROOT_DISPATCH_QUEUE_H

#include <dispatch/object.h>
#include <dispatch/time.h>
#include <stddef.h>
#include <stdint.h>

OS_ASSUME_NONNULL_BEGIN

/* Any queue; the system's global ones; those that run one item at a time;
 * the main thread's; those that overlap. */
_SYSROOT_DISPATCH_TYPE(queue, object, OS_dispatch_object, "DispatchQueue");
_SYSROOT_DISPATCH_QUEUE_TYPE(queue_global, queue, OS_dispatch_queue, "OS_dispatch_queue_global");
_SYSROOT_DISPATCH_QUEUE_TYPE(queue_serial_executor, queue, OS_dispatch_queue, "_DispatchSerialExecutorQueue");
_SYSROOT_DISPATCH_QUEUE_TYPE(queue_serial, queue, OS_dispatch_queue_serial_executor, "DispatchSerialQueue");
_SYSROOT_DISPATCH_QUEUE_TYPE(queue_main, queue_serial, OS_dispatch_queue_serial, "OS_dispatch_queue_main");
_SYSROOT_DISPATCH_QUEUE_TYPE(queue_concurrent, queue, OS_dispatch_queue, "DispatchConcurrentQueue");

/* What a new queue is to be like. */
_SYSROOT_DISPATCH_TYPE(queue_attr, object, OS_dispatch_object, "__OS_dispatch_queue_attr");

/* The queue of the main thread, which dispatch_main() or a run loop
 * serves. */
_SYSROOT_OS_DATA(struct dispatch_queue_s _dispatch_main_q)
_SYSROOT_DISPATCH_HIDDEN("use DispatchQueue.main")
OS_ALWAYS_INLINE OS_CONST OS_NOTHROW static __inline__ dispatch_queue_main_t dispatch_get_main_queue(void) {
    return _SYSROOT_OS_GLOBAL(dispatch_queue_main_t, _dispatch_main_q);
}
OS_EXPORT void dispatch_main(void) OS_NOTHROW OS_NORETURN OS_SWIFT_NAME(dispatchMain());

/* The global queues, which overlap, by quality of service or by one of these
 * older priorities. The flags are for later: 0. */
#define DISPATCH_QUEUE_PRIORITY_HIGH 2
#define DISPATCH_QUEUE_PRIORITY_DEFAULT 0
#define DISPATCH_QUEUE_PRIORITY_LOW (-2)
#define DISPATCH_QUEUE_PRIORITY_BACKGROUND INT16_MIN
OS_EXPORT dispatch_queue_global_t dispatch_get_global_queue(intptr_t identifier, uintptr_t flags)
    OS_NOTHROW OS_CONST OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* What a queue is made from: one of the first four, changed by the
 * functions. */
_SYSROOT_OS_DATA(struct dispatch_queue_attr_s _dispatch_queue_attr_concurrent)
#define DISPATCH_QUEUE_SERIAL NULL
#define DISPATCH_QUEUE_CONCURRENT _SYSROOT_OS_GLOBAL(dispatch_queue_attr_t, _dispatch_queue_attr_concurrent)
#define DISPATCH_QUEUE_SERIAL_INACTIVE dispatch_queue_attr_make_initially_inactive(DISPATCH_QUEUE_SERIAL)
#define DISPATCH_QUEUE_CONCURRENT_INACTIVE dispatch_queue_attr_make_initially_inactive(DISPATCH_QUEUE_CONCURRENT)
OS_EXPORT dispatch_queue_attr_t dispatch_queue_attr_make_initially_inactive(dispatch_queue_attr_t _Nullable attributes)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT dispatch_queue_attr_t dispatch_queue_attr_make_with_qos_class(dispatch_queue_attr_t _Nullable attributes,
                                                                        dispatch_qos_class_t qos_class,
                                                                        int relative_priority)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* An autorelease pool around each item: as the target queue does, always, or
 * never. */
typedef enum __attribute__((__enum_extensibility__(open), __swift_name__("__dispatch_autorelease_frequency_t"))) : unsigned long {
    DISPATCH_AUTORELEASE_FREQUENCY_INHERIT = 0,
    DISPATCH_AUTORELEASE_FREQUENCY_WORK_ITEM = 1,
    DISPATCH_AUTORELEASE_FREQUENCY_NEVER = 2
} dispatch_autorelease_frequency_t;
OS_EXPORT dispatch_queue_attr_t dispatch_queue_attr_make_with_autorelease_frequency(
    dispatch_queue_attr_t _Nullable attributes, dispatch_autorelease_frequency_t frequency)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
#define DISPATCH_QUEUE_SERIAL_WITH_AUTORELEASE_POOL \
    dispatch_queue_attr_make_with_autorelease_frequency(DISPATCH_QUEUE_SERIAL, DISPATCH_AUTORELEASE_FREQUENCY_WORK_ITEM)
#define DISPATCH_QUEUE_CONCURRENT_WITH_AUTORELEASE_POOL \
    dispatch_queue_attr_make_with_autorelease_frequency(DISPATCH_QUEUE_CONCURRENT, \
                                                        DISPATCH_AUTORELEASE_FREQUENCY_WORK_ITEM)

/* A new queue, whose items run on its target. */
#define DISPATCH_TARGET_QUEUE_DEFAULT NULL
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_queue_t
dispatch_queue_create(const char *_Nullable label, dispatch_queue_attr_t _Nullable attributes)
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchQueue.init(__label:attr:));
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_queue_t
dispatch_queue_create_with_target(const char *_Nullable label, dispatch_queue_attr_t _Nullable attributes,
                                  dispatch_queue_t _Nullable target) __asm__("_dispatch_queue_create_with_target$V2")
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchQueue.init(__label:attr:queue:));
#if OS_OBJECT_SWIFT3
/* Swift's initializers of the two kinds: the attributes say which it is. */
#define _SYSROOT_DISPATCH_KIND_INIT(kind, swift_class) \
    OS_INLINE DISPATCH_RETURNS_RETAINED OS_NOTHROW dispatch_queue_##kind##_t _sysroot_dispatch_##kind##_queue_create( \
        const char *_Nullable label, dispatch_queue_attr_t _Nullable attributes, dispatch_queue_t _Nullable target) \
        __attribute__((__swift_name__(swift_class ".init(__label:attr:queue:)"))) { \
        return (dispatch_queue_##kind##_t)dispatch_queue_create_with_target(label, attributes, target); \
    }
_SYSROOT_DISPATCH_KIND_INIT(serial, "DispatchSerialQueue")
_SYSROOT_DISPATCH_KIND_INIT(concurrent, "DispatchConcurrentQueue")
#endif
OS_EXPORT void dispatch_set_target_queue(dispatch_object_t object, dispatch_queue_t _Nullable queue)
    OS_NOTHROW OS_SWIFT_NAME(DispatchObject.setTarget(self:queue:));

/* A queue's label, the current one's for DISPATCH_CURRENT_QUEUE_LABEL, and
 * its quality of service. */
#define DISPATCH_CURRENT_QUEUE_LABEL NULL
OS_EXPORT const char *dispatch_queue_get_label(dispatch_queue_t _Nullable queue)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT dispatch_qos_class_t dispatch_queue_get_qos_class(dispatch_queue_t queue, int *_Nullable relative_priority)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* Values kept with a queue under a key, which is an address. The third finds
 * the one of the current queue or of a target of its. */
OS_EXPORT void dispatch_queue_set_specific(dispatch_queue_t queue, const void *key, void *_Nullable value,
                                           dispatch_function_t _Nullable destructor)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void *_Nullable dispatch_queue_get_specific(dispatch_queue_t queue, const void *key)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void *_Nullable dispatch_get_specific(const void *key)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/*
 * Running something on a queue: later; now, waiting for it; and now, but
 * where the queue's items would run. A barrier runs alone on a concurrent
 * queue the program made: after what came before, and before what comes
 * after.
 */
OS_EXPORT void dispatch_async_f(dispatch_queue_t queue, void *_Nullable context, dispatch_function_t work) OS_NOTHROW;
OS_EXPORT void dispatch_sync_f(dispatch_queue_t queue, void *_Nullable context, dispatch_function_t work) OS_NOTHROW;
OS_EXPORT void dispatch_async_and_wait_f(dispatch_queue_t queue, void *_Nullable context, dispatch_function_t work)
    OS_NOTHROW;
OS_EXPORT void dispatch_barrier_async_f(dispatch_queue_t queue, void *_Nullable context, dispatch_function_t work)
    OS_NOTHROW;
OS_EXPORT void dispatch_barrier_sync_f(dispatch_queue_t queue, void *_Nullable context, dispatch_function_t work)
    OS_NOTHROW;
OS_EXPORT void dispatch_after_f(dispatch_time_t when, dispatch_queue_t queue, void *_Nullable context,
                                dispatch_function_t work) OS_NOTHROW;
#ifdef __BLOCKS__
OS_EXPORT void dispatch_async(dispatch_queue_t queue, dispatch_block_t block) OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_sync(dispatch_queue_t queue, OS_NOESCAPE dispatch_block_t block)
    OS_NOTHROW OS_SWIFT_NAME(DispatchQueue.sync(self:execute:));
OS_EXPORT void dispatch_async_and_wait(dispatch_queue_t queue, OS_NOESCAPE dispatch_block_t block)
    OS_NOTHROW OS_SWIFT_NAME(DispatchQueue.asyncAndWait(self:execute:));
OS_EXPORT void dispatch_barrier_async(dispatch_queue_t queue, dispatch_block_t block)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_barrier_sync(dispatch_queue_t queue, OS_NOESCAPE dispatch_block_t block)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_barrier_async_and_wait(dispatch_queue_t queue, OS_NOESCAPE dispatch_block_t block)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_after(dispatch_time_t when, dispatch_queue_t queue, dispatch_block_t block)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
#endif

/* Running something for each number below a count, waiting for all: in
 * parallel on a concurrent queue, or on one the library picks. */
#define DISPATCH_APPLY_AUTO _SYSROOT_DISPATCH_NO_QUEUE
#if OS_OBJECT_USE_OBJC
#define _SYSROOT_DISPATCH_NO_QUEUE ((dispatch_queue_t _Nonnull)nil)
#else
#define _SYSROOT_DISPATCH_NO_QUEUE ((dispatch_queue_t)NULL)
#endif
OS_EXPORT void dispatch_apply_f(size_t count, dispatch_queue_t _Nullable queue, void *_Nullable context,
                                void (*work)(void *_Nullable context, size_t index)) OS_NOTHROW;
#ifdef __BLOCKS__
OS_EXPORT void dispatch_apply(size_t count, dispatch_queue_t _Nullable queue, OS_NOESCAPE void (^block)(size_t index))
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
#endif

/* End the program unless it is on the queue, in a barrier on it, or, for the
 * last, if it is on it. */
OS_EXPORT void dispatch_assert_queue(dispatch_queue_t queue)
    __asm__("_dispatch_assert_queue$V2") _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_assert_queue_barrier(dispatch_queue_t queue) _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_assert_queue_not(dispatch_queue_t queue)
    __asm__("_dispatch_assert_queue_not$V2") _SYSROOT_DISPATCH_PRIVATE;

OS_ASSUME_NONNULL_END

#endif
