/* Endpoints: a listener's address as an object, which a message can take to
 * another process. See xpc_endpoint_create(3). */
#ifndef _SYSROOT_XPC_ENDPOINT_H
#define _SYSROOT_XPC_ENDPOINT_H

#include <xpc/base.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_XPC_TYPE(endpoint)
#define XPC_TYPE_ENDPOINT (&_xpc_type_endpoint)

/* The endpoint of a connection that listens. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_endpoint_t xpc_endpoint_create(xpc_connection_t listener) OS_WARN_RESULT;

OS_ASSUME_NONNULL_END

#endif
