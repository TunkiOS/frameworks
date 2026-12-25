/* Function-like macros of <os/object.h>: the declarations that make an os
   object type. In C, NAME_t points to an incomplete structure NAME_s. In
   Objective-C it is an object of protocol OS_NAME. For Swift it is an object
   of class OS_NAME, since Swift imports a class as a class. */
#ifndef _SYSROOT_MACROS_OS_OBJECT_H_
#define _SYSROOT_MACROS_OS_OBJECT_H_

#if !defined(__OBJC__)

/* There are no protocols to declare in C, whatever the parents are. */
#define OS_OBJECT_DECL_PROTOCOL(name, ...)

/* An opaque type. */
#define OS_OBJECT_DECL_CLASS(name) typedef struct name ## _s *name ## _t
#define OS_OBJECT_DECL_SENDABLE_CLASS(name) OS_OBJECT_DECL_CLASS(name)

/* The variable object, as a value of the object type. */
#define OS_OBJECT_GLOBAL_OBJECT(type, object) ((type)&(object))

#else

/* The Objective-C name behind an os object type's name. */
#define OS_OBJECT_CLASS(name) OS_ ## name

/* Protocol OS_NAME; the variadic part is the list of what it inherits. */
#define OS_OBJECT_DECL_PROTOCOL(name, ...) \
    @protocol OS_OBJECT_CLASS(name) __VA_ARGS__ \
    @end

/* Class OS_NAME with the superclass (and protocols) given. Its objects come
   from the library's own functions, so Swift does not see init. */
#define OS_OBJECT_DECL_BASE(name, ...) \
    @interface OS_OBJECT_CLASS(name) : __VA_ARGS__ \
    - (instancetype)init OS_SWIFT_UNAVAILABLE(""); \
    @end

/* An object type known by its protocol: a root one, or one that can stand
   in for its super type. No declaration here passes OS_OBJECT_DECL more than
   a name; what else it is given is not used. */
#define __sysroot_os_object_decl(name, parent) \
    OS_OBJECT_DECL_PROTOCOL(name, <parent>) \
    typedef NSObject<OS_OBJECT_CLASS(name)> *name ## _t OS_OBJC_INDEPENDENT_CLASS
#define OS_OBJECT_DECL(name, ...) __sysroot_os_object_decl(name, NSObject)
#define OS_OBJECT_DECL_SUBCLASS(name, super) \
    __sysroot_os_object_decl(name, OS_OBJECT_CLASS(super))

#if defined(__swift__)

/* Let the class of an object type adopt the protocol of another one, or the
   one of its own name. */
#define OS_OBJECT_CLASS_IMPLEMENTS_PROTOCOL(name, proto) \
    @interface OS_OBJECT_CLASS(name) () <OS_OBJECT_CLASS(proto)> \
    @end

/* An object type known by its class. Attributes written before one of these
   belong to the class. The plain and the sendable forms with no superclass
   named extend NSObject itself; sendable objects may cross concurrency
   domains. */
#define __sysroot_os_object_class(name, ...) \
    OS_OBJECT_DECL_BASE(name, __VA_ARGS__) \
    typedef OS_OBJECT_CLASS(name) *name ## _t OS_OBJC_INDEPENDENT_CLASS
#define OS_OBJECT_DECL_SWIFT(name) \
    OS_EXPORT OS_OBJECT_OBJC_RUNTIME_VISIBLE \
    __sysroot_os_object_class(name, NSObject)
#define OS_OBJECT_DECL_SENDABLE_SWIFT(name) \
    OS_OBJECT_SWIFT_SENDABLE OS_OBJECT_DECL_SWIFT(name)
#define OS_OBJECT_DECL_SUBCLASS_SWIFT(name, super) \
    OS_EXPORT OS_OBJECT_OBJC_RUNTIME_VISIBLE \
    __sysroot_os_object_class(name, OS_OBJECT_CLASS(super))
#define OS_OBJECT_DECL_SENDABLE_SUBCLASS_SWIFT(name, super) \
    OS_OBJECT_SWIFT_SENDABLE OS_OBJECT_DECL_SUBCLASS_SWIFT(name, super)

/* An object type of the os library's own class tree. */
#define OS_OBJECT_DECL_CLASS(name) OS_OBJECT_DECL_SUBCLASS_SWIFT(name, object)
#define OS_OBJECT_DECL_SENDABLE_CLASS(name) \
    OS_OBJECT_DECL_SENDABLE_SUBCLASS_SWIFT(name, object)

#else

/* An object type that has no class here has none to adopt a protocol. */
#define OS_OBJECT_CLASS_IMPLEMENTS_PROTOCOL(name, proto)

#define OS_OBJECT_DECL_CLASS(name) OS_OBJECT_DECL(name)
#define OS_OBJECT_DECL_SENDABLE_CLASS(name) OS_OBJECT_DECL(name)

#endif

/* The variable object, as a value of the object type. Automatic reference
   counting has to be told that the reference is not its to count. */
#if __has_feature(objc_arc)
#define OS_OBJECT_GLOBAL_OBJECT(type, object) ((__bridge type)&(object))
#else
#define OS_OBJECT_GLOBAL_OBJECT(type, object) ((type)&(object))
#endif

#endif

#endif
