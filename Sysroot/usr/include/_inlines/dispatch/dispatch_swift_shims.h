/* Inline functions of <dispatch/dispatch_swift_shims.h>: queue creation typed
   for the initializers of Swift's serial and concurrent queue classes. */
#ifndef _SYSROOT_INLINES_DISPATCH_DISPATCH_SWIFT_SHIMS_H_
#define _SYSROOT_INLINES_DISPATCH_DISPATCH_SWIFT_SHIMS_H_

#if defined(__swift__)

DISPATCH_ASSUME_NONNULL_BEGIN

/* A new queue with the attributes and target given, as a serial queue. */
DISPATCH_MALLOC DISPATCH_RETURNS_RETAINED DISPATCH_WARN_RESULT DISPATCH_NOTHROW DISPATCH_REFINED_FOR_SWIFT
DISPATCH_SWIFT_NAME(DispatchSerialQueue.init(__label:attr:queue:))
static inline dispatch_queue_serial_t dispatch_serial_queue_create_with_target_4swift(
    const char * _Nullable DISPATCH_UNSAFE_INDEXABLE label, dispatch_queue_attr_t _Nullable attr, dispatch_queue_t _Nullable target)
{
    return (dispatch_queue_serial_t)dispatch_queue_create_with_target(label, attr, target);
}

/* The same as a concurrent queue; the attributes must ask for one. */
DISPATCH_MALLOC DISPATCH_RETURNS_RETAINED DISPATCH_WARN_RESULT DISPATCH_NOTHROW DISPATCH_REFINED_FOR_SWIFT
DISPATCH_SWIFT_NAME(DispatchConcurrentQueue.init(__label:attr:queue:))
static inline dispatch_queue_concurrent_t dispatch_concurrent_queue_create_with_target_4swift(
    const char * _Nullable DISPATCH_UNSAFE_INDEXABLE label, dispatch_queue_attr_t _Nullable attr, dispatch_queue_t _Nullable target)
{
    return (dispatch_queue_concurrent_t)dispatch_queue_create_with_target(label, attr, target);
}

DISPATCH_ASSUME_NONNULL_END

#endif

#endif
