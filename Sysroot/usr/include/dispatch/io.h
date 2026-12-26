/* Reading and writing descriptors without waiting. See
 * dispatch_io_create(3) and dispatch_read(3). Handlers get an errno value,
 * or 0. */
#ifndef _SYSROOT_DISPATCH_IO_H
#define _SYSROOT_DISPATCH_IO_H

#include <dispatch/data.h>
#include <dispatch/queue.h>
#include <sys/types.h>

OS_ASSUME_NONNULL_BEGIN

typedef int dispatch_fd_t _SYSROOT_DISPATCH_HIDDEN("use Int32");

/* A channel to a file: one after the other from a position that moves, or
 * at any offset. */
_SYSROOT_DISPATCH_TYPE(io, object, OS_dispatch_object, "DispatchIO");
typedef unsigned long dispatch_io_type_t _SYSROOT_DISPATCH_HIDDEN("use DispatchIO.StreamType");
#define DISPATCH_IO_STREAM 0
#define DISPATCH_IO_RANDOM 1

#ifdef __BLOCKS__

/* One read or write, whose handler gets the data read, or what is left. */
OS_EXPORT void dispatch_read(dispatch_fd_t descriptor, size_t length, dispatch_queue_t queue,
                             void (^handler)(dispatch_data_t data, int error)) OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_write(dispatch_fd_t descriptor, dispatch_data_t data, dispatch_queue_t queue,
                              void (^handler)(dispatch_data_t _Nullable data, int error))
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

/* A new channel, to an open descriptor, to a path, which is opened when it
 * is needed, or to another channel's file. The handler runs when the
 * descriptor is the program's again. */
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_io_t
dispatch_io_create(dispatch_io_type_t type, dispatch_fd_t descriptor, dispatch_queue_t queue,
                   void (^cleanup)(int error))
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchIO.init(__type:fd:queue:handler:));
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_io_t
dispatch_io_create_with_path(dispatch_io_type_t type, const char *path, int flags, mode_t mode, dispatch_queue_t queue,
                             void (^cleanup)(int error))
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchIO.init(__type:path:oflag:mode:queue:handler:));
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_io_t
dispatch_io_create_with_io(dispatch_io_type_t type, dispatch_io_t channel, dispatch_queue_t queue,
                           void (^cleanup)(int error))
    OS_NOTHROW OS_MALLOC OS_WARN_RESULT OS_SWIFT_NAME(DispatchIO.init(__type:io:queue:handler:));

/* Reading and writing at an offset, which a stream does not look at. The
 * handler may run many times, and the last time says it is done. */
typedef void (^dispatch_io_handler_t)(bool done, dispatch_data_t _Nullable data, int error)
    _SYSROOT_DISPATCH_HIDDEN("use a function type");
OS_EXPORT void dispatch_io_read(dispatch_io_t channel, off_t offset, size_t length, dispatch_queue_t queue,
                                dispatch_io_handler_t handler) OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT void dispatch_io_write(dispatch_io_t channel, off_t offset, dispatch_data_t data, dispatch_queue_t queue,
                                 dispatch_io_handler_t handler) OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

/* A block with the file to itself, between the operations before it and
 * after it. */
OS_EXPORT void dispatch_io_barrier(dispatch_io_t channel, dispatch_block_t block)
    OS_NOTHROW OS_SWIFT_NAME(DispatchIO.barrier(self:execute:));

#endif

/* No more operations; with the flag, those under way stop too. */
typedef unsigned long dispatch_io_close_flags_t _SYSROOT_DISPATCH_HIDDEN("use DispatchIO.CloseFlags");
#define DISPATCH_IO_STOP 0x1
OS_EXPORT void dispatch_io_close(dispatch_io_t channel, dispatch_io_close_flags_t flags)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

/* The descriptor, or -1 once the channel is closed. */
OS_EXPORT dispatch_fd_t dispatch_io_get_descriptor(dispatch_io_t channel)
    OS_NOTHROW OS_WARN_RESULT OS_SWIFT_NAME(getter:DispatchIO.fileDescriptor(self:));

/* The most and the least bytes to call a handler with, and how often in
 * nanoseconds to call it with whatever there is; with the flag, though it
 * be less than the least. */
OS_EXPORT void dispatch_io_set_high_water(dispatch_io_t channel, size_t bytes)
    OS_NOTHROW OS_SWIFT_NAME(DispatchIO.setLimit(self:highWater:));
OS_EXPORT void dispatch_io_set_low_water(dispatch_io_t channel, size_t bytes)
    OS_NOTHROW OS_SWIFT_NAME(DispatchIO.setLimit(self:lowWater:));
typedef unsigned long dispatch_io_interval_flags_t _SYSROOT_DISPATCH_HIDDEN("use DispatchIO.IntervalFlags");
#define DISPATCH_IO_STRICT_INTERVAL 0x1
OS_EXPORT void dispatch_io_set_interval(dispatch_io_t channel, uint64_t interval, dispatch_io_interval_flags_t flags)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;

OS_ASSUME_NONNULL_END

#endif
