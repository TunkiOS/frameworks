/*
 * Sources: events of the system, such as a timer or a readable descriptor,
 * that run a handler on a queue. See dispatch_source_create(3). A new source
 * waits for dispatch_activate(). Events that come before the handler has run
 * are put together into one.
 */
#ifndef _SYSROOT_DISPATCH_SOURCE_H
#define _SYSROOT_DISPATCH_SOURCE_H

#include <dispatch/queue.h>
#include <mach/message.h>
#include <mach/port.h>
#include <sys/signal.h>

OS_ASSUME_NONNULL_BEGIN

/* A source; and for Swift, a protocol for each type of source over one for
 * them all, which the Dispatch overlay extends. */
#if OS_OBJECT_SWIFT3
#define _SYSROOT_SOURCE_PROTOCOL(name, swift_name) \
    __attribute__((__swift_name__(swift_name))) _SYSROOT_SENDABLE \
    @protocol OS_dispatch_source_##name <OS_dispatch_source> \
    @end

__attribute__((__swift_name__("DispatchSourceProtocol"))) _SYSROOT_SENDABLE
@protocol OS_dispatch_source <NSObject>
@end
_SYSROOT_SOURCE_PROTOCOL(data_add, "DispatchSourceUserDataAdd")
_SYSROOT_SOURCE_PROTOCOL(data_or, "DispatchSourceUserDataOr")
_SYSROOT_SOURCE_PROTOCOL(data_replace, "DispatchSourceUserDataReplace")
_SYSROOT_SOURCE_PROTOCOL(mach_send, "DispatchSourceMachSend")
_SYSROOT_SOURCE_PROTOCOL(mach_recv, "DispatchSourceMachReceive")
_SYSROOT_SOURCE_PROTOCOL(memorypressure, "DispatchSourceMemoryPressure")
_SYSROOT_SOURCE_PROTOCOL(proc, "DispatchSourceProcess")
_SYSROOT_SOURCE_PROTOCOL(read, "DispatchSourceRead")
_SYSROOT_SOURCE_PROTOCOL(signal, "DispatchSourceSignal")
_SYSROOT_SOURCE_PROTOCOL(timer, "DispatchSourceTimer")
_SYSROOT_SOURCE_PROTOCOL(vnode, "DispatchSourceFileSystemObject")
_SYSROOT_SOURCE_PROTOCOL(write, "DispatchSourceWrite")
_SYSROOT_DISPATCH_TYPE(source, object, OS_dispatch_object, "DispatchSource");
/* The class does not say which type a source is of. */
@interface OS_dispatch_source () <
    OS_dispatch_source, OS_dispatch_source_data_add, OS_dispatch_source_data_or, OS_dispatch_source_data_replace,
    OS_dispatch_source_mach_send, OS_dispatch_source_mach_recv, OS_dispatch_source_memorypressure,
    OS_dispatch_source_proc, OS_dispatch_source_read, OS_dispatch_source_signal, OS_dispatch_source_timer,
    OS_dispatch_source_vnode, OS_dispatch_source_write>
@end
#else
_SYSROOT_DISPATCH_TYPE(source, object, OS_dispatch_object, "DispatchSource");
#endif

/* The types of source. */
typedef const struct dispatch_source_type_s *dispatch_source_type_t __attribute__((__swift_name__("__dispatch_source_type_t")));
#ifdef __swift__
/* Swift sees these as variables on macOS. */
#define _SYSROOT_SOURCE_TYPE(name) _SYSROOT_OS_DATA(struct dispatch_source_type_s _dispatch_source_type_##name)
#else
#define _SYSROOT_SOURCE_TYPE(name) _SYSROOT_OS_DATA(const struct dispatch_source_type_s _dispatch_source_type_##name)
#endif

/* Numbers that dispatch_source_merge_data() gives, put together by adding,
 * by or, or by keeping the last. */
_SYSROOT_SOURCE_TYPE(data_add)
_SYSROOT_SOURCE_TYPE(data_or)
_SYSROOT_SOURCE_TYPE(data_replace)
#define DISPATCH_SOURCE_TYPE_DATA_ADD (&_dispatch_source_type_data_add)
#define DISPATCH_SOURCE_TYPE_DATA_OR (&_dispatch_source_type_data_or)
#define DISPATCH_SOURCE_TYPE_DATA_REPLACE (&_dispatch_source_type_data_replace)

/* A Mach port: a send right that dies, or a message to receive. */
_SYSROOT_SOURCE_TYPE(mach_send)
_SYSROOT_SOURCE_TYPE(mach_recv)
#define DISPATCH_SOURCE_TYPE_MACH_SEND (&_dispatch_source_type_mach_send)
#define DISPATCH_SOURCE_TYPE_MACH_RECV (&_dispatch_source_type_mach_recv)
#define DISPATCH_MACH_SEND_DEAD 0x1

/* The system's memory running low, or not any more. */
_SYSROOT_SOURCE_TYPE(memorypressure)
#define DISPATCH_SOURCE_TYPE_MEMORYPRESSURE (&_dispatch_source_type_memorypressure)
#define DISPATCH_MEMORYPRESSURE_NORMAL 0x01
#define DISPATCH_MEMORYPRESSURE_WARN 0x02
#define DISPATCH_MEMORYPRESSURE_CRITICAL 0x04

/* A process, by its ID. */
_SYSROOT_SOURCE_TYPE(proc)
#define DISPATCH_SOURCE_TYPE_PROC (&_dispatch_source_type_proc)
#define DISPATCH_PROC_EXIT 0x80000000
#define DISPATCH_PROC_FORK 0x40000000
#define DISPATCH_PROC_EXEC 0x20000000
#define DISPATCH_PROC_SIGNAL 0x08000000

/* A descriptor to read from or write to; the data is a count of bytes. */
_SYSROOT_SOURCE_TYPE(read)
_SYSROOT_SOURCE_TYPE(write)
#define DISPATCH_SOURCE_TYPE_READ (&_dispatch_source_type_read)
#define DISPATCH_SOURCE_TYPE_WRITE (&_dispatch_source_type_write)

/* A signal, besides what the program does with it. */
_SYSROOT_SOURCE_TYPE(signal)
#define DISPATCH_SOURCE_TYPE_SIGNAL (&_dispatch_source_type_signal)

/* A timer; the data is how many times it fired. A strict one is not moved
 * to save power. */
_SYSROOT_SOURCE_TYPE(timer)
#define DISPATCH_SOURCE_TYPE_TIMER (&_dispatch_source_type_timer)
#define DISPATCH_TIMER_STRICT 0x1

/* A file that is open, and what happens to it. */
_SYSROOT_SOURCE_TYPE(vnode)
#define DISPATCH_SOURCE_TYPE_VNODE (&_dispatch_source_type_vnode)
#define DISPATCH_VNODE_DELETE 0x1
#define DISPATCH_VNODE_WRITE 0x2
#define DISPATCH_VNODE_EXTEND 0x4
#define DISPATCH_VNODE_ATTRIB 0x8
#define DISPATCH_VNODE_LINK 0x10
#define DISPATCH_VNODE_RENAME 0x20
#define DISPATCH_VNODE_REVOKE 0x40
#define DISPATCH_VNODE_FUNLOCK 0x100

/* A new source: of a type, for a handle such as a descriptor, and for the
 * events in the mask. */
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_source_t
dispatch_source_create(dispatch_source_type_t type, uintptr_t handle, uintptr_t mask, dispatch_queue_t _Nullable queue)
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* What runs for an event, after the source is cancelled, and once it
 * watches. */
OS_EXPORT void dispatch_source_set_event_handler_f(dispatch_source_t source, dispatch_function_t _Nullable handler)
    OS_NOTHROW;
OS_EXPORT void dispatch_source_set_cancel_handler_f(dispatch_source_t source, dispatch_function_t _Nullable handler)
    OS_NOTHROW;
OS_EXPORT void dispatch_source_set_registration_handler_f(dispatch_source_t source,
                                                          dispatch_function_t _Nullable handler) OS_NOTHROW;
#ifdef __BLOCKS__
OS_EXPORT void dispatch_source_set_event_handler(dispatch_source_t source, dispatch_block_t _Nullable handler)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_source_set_cancel_handler(dispatch_source_t source, dispatch_block_t _Nullable handler)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_source_set_registration_handler(dispatch_source_t source, dispatch_block_t _Nullable handler)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
#endif

/* No more events. */
OS_EXPORT void dispatch_source_cancel(dispatch_source_t source) OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT intptr_t dispatch_source_testcancel(dispatch_source_t source)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* What it was made with, and, in a handler, the events or their count. */
OS_EXPORT uintptr_t dispatch_source_get_handle(dispatch_source_t source)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT uintptr_t dispatch_source_get_mask(dispatch_source_t source)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT uintptr_t dispatch_source_get_data(dispatch_source_t source)
    OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* An event of a source for the program's own numbers. */
OS_EXPORT void dispatch_source_merge_data(dispatch_source_t source, uintptr_t value)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

/* When a timer fires, how often after that, and how late it may, both in
 * nanoseconds. */
OS_EXPORT void dispatch_source_set_timer(dispatch_source_t source, dispatch_time_t start, uint64_t interval,
                                         uint64_t leeway) OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

OS_ASSUME_NONNULL_END

#endif
