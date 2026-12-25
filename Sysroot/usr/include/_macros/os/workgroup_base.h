/* Function-like macros of <os/workgroup_base.h>: the declarations of
   workgroup object types. */
#ifndef _SYSROOT_MACROS_OS_WORKGROUP_BASE_H_
#define _SYSROOT_MACROS_OS_WORKGROUP_BASE_H_

/* Deprecation of a workgroup enumerator, with arguments as
   API_DEPRECATED_WITH_REPLACEMENT takes them. */
#define OS_WORKGROUP_ENUM_API_DEPRECATED_WITH_REPLACEMENT(...) \
    API_DEPRECATED_WITH_REPLACEMENT(__VA_ARGS__)

#if !defined(__OBJC__)

/* In C a workgroup is an opaque structure, and a more specific kind of
   workgroup is the same type as the kind it extends. */
#define OS_WORKGROUP_DECL(name, swift_name) \
    typedef struct name ## _s *name ## _t OS_SWIFT_NAME(swift_name)
#define OS_WORKGROUP_SUBCLASS_DECL_PROTO(name, swift_name, ...)
#define OS_WORKGROUP_SUBCLASS_DECL(name, super, swift_name, ...) \
    typedef super ## _t name ## _t OS_SWIFT_NAME(swift_name)

#else

/* In Objective-C a workgroup is an object of class OS_NAME. A more specific
   kind has a protocol of its name, the name in Swift given with it, and a
   class that adopts it; it is an object of the class it extends that has the
   protocol. */
#define OS_WORKGROUP_DECL(name, swift_name) \
    OS_EXPORT OS_SWIFT_NAME(swift_name) \
    OS_OBJECT_DECL_BASE(name, OS_OBJECT_CLASS(object)) \
    typedef OS_OBJECT_CLASS(name) *name ## _t OS_OBJC_INDEPENDENT_CLASS
#define OS_WORKGROUP_SUBCLASS_DECL_PROTO(name, swift_name, ...) \
    OS_SWIFT_NAME(swift_name) OS_OBJECT_DECL_PROTOCOL(name, __VA_ARGS__)
#define OS_WORKGROUP_SUBCLASS_DECL(name, super, swift_name, ...) \
    OS_EXPORT OS_SWIFT_NAME(swift_name) \
    OS_OBJECT_DECL_BASE(name, OS_OBJECT_CLASS(super) <OS_OBJECT_CLASS(name)>) \
    typedef OS_OBJECT_CLASS(super)<OS_OBJECT_CLASS(name)> *name ## _t OS_OBJC_INDEPENDENT_CLASS

#endif

#endif
