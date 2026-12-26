/* Attributes for the rest of <dispatch/dispatch.h>, over <os/base.h>'s, and
 * the type of the functions that dispatch calls. */
#ifndef _SYSROOT_DISPATCH_BASE_H
#define _SYSROOT_DISPATCH_BASE_H

#include <os/object.h>

#define DISPATCH_API_VERSION 20181008

/* A new object, or a copied block, that is the caller's to release. */
#define DISPATCH_RETURNS_RETAINED OS_OBJECT_RETURNS_RETAINED
#define DISPATCH_RETURNS_RETAINED_BLOCK __attribute__((__ns_returns_retained__))

/* How Swift sees a function: _PRIVATE puts two underscores before its name,
 * for the Dispatch overlay to wrap; _HIDDEN leaves it out. */
#define _SYSROOT_DISPATCH_PRIVATE __attribute__((__swift_private__))
#define _SYSROOT_DISPATCH_HIDDEN(instead) OS_SWIFT_UNAVAILABLE(instead)

/* Every function here with a "_f" name takes one of these and the context
 * to call it with, in place of a block. */
typedef void (*dispatch_function_t)(void *_Nullable context)
    _SYSROOT_DISPATCH_HIDDEN("use a function type");

#endif
