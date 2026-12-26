/* Errors of sessions and listeners. */
#ifndef _SYSROOT_XPC_RICH_ERROR_H
#define _SYSROOT_XPC_RICH_ERROR_H

#include <xpc/base.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_XPC_TYPE(rich_error)
#define XPC_TYPE_RICH_ERROR (&_xpc_type_rich_error)

/* A text to print, which free(3) takes; and whether the same operation may
 * succeed another time. */
OS_EXPORT char *_Nullable xpc_rich_error_copy_description(xpc_rich_error_t error) OS_WARN_RESULT;
OS_EXPORT bool xpc_rich_error_can_retry(xpc_rich_error_t error) OS_WARN_RESULT;

OS_ASSUME_NONNULL_END

#endif
