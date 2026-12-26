/* Bytes that do not change, in one or more pieces of memory. See
 * dispatch_data_create(3). */
#ifndef _SYSROOT_DISPATCH_DATA_H
#define _SYSROOT_DISPATCH_DATA_H

#include <dispatch/queue.h>
#include <stdbool.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_DISPATCH_TYPE(data, object, NSObject, "__DispatchData");

/* No bytes. */
_SYSROOT_OS_DATA(struct dispatch_data_s _dispatch_data_empty)
#define dispatch_data_empty _SYSROOT_OS_GLOBAL(dispatch_data_t, _dispatch_data_empty)

#ifdef __BLOCKS__
/* What frees the memory: by default the bytes are copied, and the others are
 * for memory of malloc(3) and mmap(2). */
_SYSROOT_OS_DATA(const dispatch_block_t _dispatch_data_destructor_free)
_SYSROOT_OS_DATA(const dispatch_block_t _dispatch_data_destructor_munmap)
#define DISPATCH_DATA_DESTRUCTOR_DEFAULT NULL
#define DISPATCH_DATA_DESTRUCTOR_FREE (_dispatch_data_destructor_free)
#define DISPATCH_DATA_DESTRUCTOR_MUNMAP (_dispatch_data_destructor_munmap)

/* Data of a buffer, which the destructor frees on the queue. */
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_data_t
dispatch_data_create(const void *buffer, size_t size, dispatch_queue_t _Nullable queue,
                     dispatch_block_t _Nullable destructor)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_HIDDEN("use DispatchData");

/* Calls a block for each piece, in order, until one says false. */
typedef bool (^dispatch_data_applier_t)(dispatch_data_t region, size_t offset, const void *buffer, size_t size)
    _SYSROOT_DISPATCH_HIDDEN("use a function type");
OS_EXPORT bool dispatch_data_apply(dispatch_data_t data, OS_NOESCAPE dispatch_data_applier_t applier)
    OS_NOTHROW _SYSROOT_DISPATCH_PRIVATE;
#endif

OS_EXPORT size_t dispatch_data_get_size(dispatch_data_t data) OS_NOTHROW OS_PURE OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

/* The same bytes in one piece, and where; two put together; some of them;
 * and the piece that has a position, with where it starts. */
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_data_t
dispatch_data_create_map(dispatch_data_t data, const void *_Nullable *_Nullable buffer, size_t *_Nullable size)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_data_t dispatch_data_create_concat(dispatch_data_t first,
                                                                                dispatch_data_t second)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_data_t dispatch_data_create_subrange(dispatch_data_t data, size_t offset,
                                                                                  size_t length)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT DISPATCH_RETURNS_RETAINED dispatch_data_t dispatch_data_copy_region(dispatch_data_t data, size_t position,
                                                                              size_t *offset)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

OS_ASSUME_NONNULL_END

#endif
