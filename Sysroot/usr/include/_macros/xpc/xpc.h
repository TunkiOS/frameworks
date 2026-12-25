/* Function-like macros of <xpc/xpc.h>: declarations of XPC types and access
   to the library's constant objects. */
#ifndef _SYSROOT_MACROS_XPC_XPC_H_
#define _SYSROOT_MACROS_XPC_XPC_H_

/* The variable whose address identifies a type of XPC object. */
#define XPC_TYPE(type) const struct _xpc_type_s type

/* A more specific XPC object type. Objective-C treats every one of them as
   an xpc_object_t. */
#if defined(__OBJC__)
#define XPC_DECL(name) typedef xpc_object_t name ## _t
#else
#define XPC_DECL(name) typedef struct _ ## name ## _s *name ## _t
#endif

/* A constant object of the library, as an xpc_object_t. */
#define XPC_GLOBAL_OBJECT(object) OS_OBJECT_GLOBAL_OBJECT(xpc_object_t, object)

#endif
