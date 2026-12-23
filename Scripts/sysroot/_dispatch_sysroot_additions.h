/*
 * What the sysroot adds to its dispatch headers for Swift: the typed queue
 * initializers the Dispatch overlay builds on, which the macOS SDK declares
 * and these headers lack. Darwin-sysroot.sh installs it beside them.
 */
#ifndef __DISPATCH_SYSROOT_ADDITIONS_H__
#define __DISPATCH_SYSROOT_ADDITIONS_H__

#include <dispatch/dispatch.h>

#if defined(__swift__)

DISPATCH_ASSUME_NONNULL_BEGIN
__BEGIN_DECLS

/* A new serial queue, typed as one. */
DISPATCH_INLINE DISPATCH_ALWAYS_INLINE DISPATCH_RETURNS_RETAINED
DISPATCH_WARN_RESULT DISPATCH_NOTHROW DISPATCH_REFINED_FOR_SWIFT
DISPATCH_SWIFT_NAME(DispatchSerialQueue.init(__label:attr:queue:))
dispatch_queue_serial_t
dispatch_sysroot_serial_queue_make(const char *_Nullable label,
		dispatch_queue_attr_t _Nullable attr,
		dispatch_queue_t _Nullable target)
{
	dispatch_queue_t queue = dispatch_queue_create_with_target(label, attr, target);
	return (dispatch_queue_serial_t)queue;
}

/* A new concurrent queue, typed as one. */
DISPATCH_INLINE DISPATCH_ALWAYS_INLINE DISPATCH_RETURNS_RETAINED
DISPATCH_WARN_RESULT DISPATCH_NOTHROW DISPATCH_REFINED_FOR_SWIFT
DISPATCH_SWIFT_NAME(DispatchConcurrentQueue.init(__label:attr:queue:))
dispatch_queue_concurrent_t
dispatch_sysroot_concurrent_queue_make(const char *_Nullable label,
		dispatch_queue_attr_t _Nullable attr,
		dispatch_queue_t _Nullable target)
{
	dispatch_queue_t queue = dispatch_queue_create_with_target(label, attr, target);
	return (dispatch_queue_concurrent_t)queue;
}

__END_DECLS
DISPATCH_ASSUME_NONNULL_END

#endif /* __swift__ */

#endif /* __DISPATCH_SYSROOT_ADDITIONS_H__ */
