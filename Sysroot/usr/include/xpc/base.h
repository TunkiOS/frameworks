/* What the other headers of <xpc/xpc.h> share: a few attributes, over
 * <os/base.h>'s, and the types of XPC's objects. See xpc(3). */
#ifndef _SYSROOT_XPC_BASE_H
#define _SYSROOT_XPC_BASE_H

#include <dispatch/dispatch.h>
#include <os/object.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/* The names programs give their own functions these attributes by. */
#define XPC_EXPORT OS_EXPORT
#define XPC_INLINE OS_INLINE
#define XPC_WARN_RESULT OS_WARN_RESULT
#define XPC_NOESCAPE OS_NOESCAPE
#define XPC_NORETURN OS_NORETURN
#define XPC_ASSUME_NONNULL_BEGIN OS_ASSUME_NONNULL_BEGIN
#define XPC_ASSUME_NONNULL_END OS_ASSUME_NONNULL_END

/* A new object that is the caller's to release. */
#define XPC_RETURNS_RETAINED OS_OBJECT_RETURNS_RETAINED

/* Something the XPC overlay has a Swift form of, under the same name. */
#define _SYSROOT_XPC_OVERLAID OS_SWIFT_UNAVAILABLE("use the Swift API")

/* The type of a block that XPC calls on a queue, and so on any thread. */
#define _SYSROOT_XPC_CONCURRENT(type) type __attribute__((__swift_attr__("@Sendable")))

/* Before the star of a pointer to where a function puts an object that the
 * caller gets to release. */
#if __has_feature(objc_arc)
#define _SYSROOT_XPC_OWNED __strong
#else
#define _SYSROOT_XPC_OWNED
#endif

OS_ASSUME_NONNULL_BEGIN

/*
 * Every object can be used as an xpc_object_t. In Objective-C, and in Swift,
 * that is any object with the protocol, and the four kinds that have a type
 * here are not told from it. In C they are pointers to structures nobody
 * sees into, and an xpc_object_t takes any of them.
 */
#if OS_OBJECT_USE_OBJC
_SYSROOT_OS_PROTOCOL(xpc_object);
#define _SYSROOT_XPC_KIND(name) typedef xpc_object_t name##_t
#else
typedef void *xpc_object_t;
#define _SYSROOT_XPC_KIND(name) typedef struct _##name##_s *name##_t
#endif

_SYSROOT_XPC_KIND(xpc_connection);
_SYSROOT_XPC_KIND(xpc_endpoint);
_SYSROOT_XPC_KIND(xpc_activity);
_SYSROOT_XPC_KIND(xpc_rich_error);

/*
 * _SYSROOT_XPC_CLASS(name) declares name_t for the newer objects, which are
 * not xpc_object_t's: a class in Swift, a protocol in Objective-C.
 */
#if OS_OBJECT_SWIFT3
#define _SYSROOT_XPC_CLASS(name) \
    __attribute__((__swift_attr__("@Sendable"))) \
    _SYSROOT_OS_CLASS(name, OS_object) \
    typedef OS_##name *name##_t
#else
#define _SYSROOT_XPC_CLASS(name) OS_OBJECT_DECL_CLASS(name)
#endif

/* The kind of an object: the address of a structure of the library's, one
 * for each kind. */
typedef const struct _xpc_type_s *xpc_type_t;
#define _SYSROOT_XPC_TYPE(name) _SYSROOT_OS_DATA(const struct _xpc_type_s _xpc_type_##name)

/* An object that is itself a structure in the library's data. */
#if OS_OBJECT_USE_OBJC
#define _SYSROOT_XPC_CONSTANT(structure) _SYSROOT_OS_GLOBAL(xpc_object_t, structure)
#else
#define _SYSROOT_XPC_CONSTANT(structure) (&(structure))
#endif

/* What gets an object: a message or an error, say. */
#ifdef __BLOCKS__
typedef void (^xpc_handler_t)(xpc_object_t object);
#endif

OS_ASSUME_NONNULL_END

#endif
