/* Function-like macros of <dispatch/object.h>: how each dispatch object type
   and each kind of source is declared in C, C++, Objective-C and Swift. */
#ifndef _SYSROOT_MACROS_DISPATCH_OBJECT_H_
#define _SYSROOT_MACROS_DISPATCH_OBJECT_H_

/* DISPATCH_DECL(name) declares name_t, a kind of dispatch object, and
   DISPATCH_DECL_SUBCLASS(name, base) one that can be used as base_t. The
   _SWIFT forms add the name Swift code has for the type.
   DISPATCH_GLOBAL_OBJECT gives a constant the library exports as an object
   of a dispatch type. */

#if defined(__OBJC__) && defined(__swift__)

/* Swift imports the types as classes, which any thread may use. */
#define DISPATCH_DECL(name) DISPATCH_DECL_SUBCLASS(name, dispatch_object)
#define DISPATCH_DECL_SUBCLASS(name, base) OS_OBJECT_DECL_SENDABLE_SUBCLASS_SWIFT(name, base)
#define DISPATCH_DECL_SWIFT(name, swift_name) DISPATCH_DECL_SUBCLASS_SWIFT(name, dispatch_object, swift_name)
#define DISPATCH_DECL_SUBCLASS_SWIFT(name, base, swift_name) \
    DISPATCH_SWIFT_NAME(swift_name) DISPATCH_DECL_SUBCLASS(name, base)

#elif defined(__OBJC__)

/* Objects known by their protocols; see <os/object.h>. */
#define DISPATCH_DECL(name) DISPATCH_DECL_SUBCLASS(name, dispatch_object)
#define DISPATCH_DECL_SUBCLASS(name, base) OS_OBJECT_DECL_SUBCLASS(name, base)
#define DISPATCH_DECL_SWIFT(name, swift_name) DISPATCH_DECL(name)
#define DISPATCH_DECL_SUBCLASS_SWIFT(name, base, swift_name) DISPATCH_DECL_SUBCLASS(name, base)

#else

/* Pointers to structures, which are only names: programs hold pointers the
   library gave them. */
#if defined(__cplusplus)
/* C++ converts a pointer to a derived structure to one to its base, so the
   structures derive from each other as the types do. */
#define DISPATCH_DECL(name) DISPATCH_DECL_SUBCLASS(name, dispatch_object)
#define DISPATCH_DECL_SUBCLASS(name, base) typedef struct name##_s : public base##_s {} *name##_t
#else
/* C has no such conversion, so a type is its base under another name. */
#define DISPATCH_DECL(name) typedef struct name##_s *name##_t
#define DISPATCH_DECL_SUBCLASS(name, base) typedef base##_t name##_t
#endif
#define DISPATCH_DECL_SWIFT(name, swift_name) DISPATCH_DECL(name)
#define DISPATCH_DECL_SUBCLASS_SWIFT(name, base, swift_name) DISPATCH_DECL_SUBCLASS(name, base)

#endif

/* Automatic reference counting asks for a bridging cast, which here retains
   nothing: the constants live as long as the program. */
#if __has_feature(objc_arc)
#define DISPATCH_GLOBAL_OBJECT(type, object) ((__bridge type)&(object))
#else
#define DISPATCH_GLOBAL_OBJECT(type, object) ((type)&(object))
#endif

/* A type whose objects come from functions, not from its own initializer. */
#if defined(__OBJC__) && defined(__swift__)
#define DISPATCH_DECL_FACTORY_CLASS_SWIFT(name, swift_name) \
    OS_OBJECT_SWIFT_HAS_MISSING_DESIGNATED_INIT DISPATCH_DECL_SWIFT(name, swift_name)
#else
#define DISPATCH_DECL_FACTORY_CLASS_SWIFT(name, swift_name) DISPATCH_DECL_SWIFT(name, swift_name)
#endif

/* A queue that runs one job at a time. Swift has a class for those, which
   its concurrency can use as executors; elsewhere it is a queue. */
#if defined(__swift__)
#define DISPATCH_DECL_SERIAL_EXECUTOR_SWIFT(name, swift_name) \
    DISPATCH_DECL_SUBCLASS_SWIFT(name, dispatch_queue_serial_executor, swift_name)
#else
#define DISPATCH_DECL_SERIAL_EXECUTOR_SWIFT(name, swift_name) \
    DISPATCH_DECL_SUBCLASS_SWIFT(name, dispatch_queue, swift_name)
#endif

/* Data objects. */
#if defined(__OBJC__) && defined(__swift__)
/* A class of its own, outside the tree of dispatch objects. */
#define DISPATCH_DATA_DECL(name) OS_OBJECT_DECL_SENDABLE_SWIFT(name)
#define DISPATCH_DATA_DECL_SWIFT(name, swift_name) DISPATCH_SWIFT_NAME(swift_name) DISPATCH_DATA_DECL(name)
#else
#define DISPATCH_DATA_DECL(name) DISPATCH_DECL(name)
#define DISPATCH_DATA_DECL_SWIFT(name, swift_name) DISPATCH_DECL_SWIFT(name, swift_name)
#endif

/* Source objects, and the exported constant for one kind of source. For
   Swift there is also a protocol with what all sources share, and one more
   for each kind, which the sources of that kind are seen as. The class of
   sources adopts them all, each in an extension, so Swift converts a source
   to any of them. What is written before a kind's declaration, such as its
   availability, belongs to the constant, which therefore comes first. */
#if defined(__OBJC__) && defined(__swift__)
#define DISPATCH_SOURCE_DECL(name) \
    DISPATCH_DECL(name); \
    OS_OBJECT_DECL_PROTOCOL(name, <NSObject>) \
    OS_OBJECT_CLASS_IMPLEMENTS_PROTOCOL(name, name)
#define DISPATCH_SOURCE_DECL_SWIFT(name, swift_name, protocol_name) \
    DISPATCH_SWIFT_NAME(protocol_name) OS_OBJECT_DECL_PROTOCOL(name, <NSObject>) \
    DISPATCH_DECL_SWIFT(name, swift_name); \
    OS_OBJECT_CLASS_IMPLEMENTS_PROTOCOL(name, name)
#define __sysroot_dispatch_source_kind(name, attributes) \
    DISPATCH_EXPORT struct dispatch_source_type_s _dispatch_source_type_##name; \
    attributes OS_OBJECT_SWIFT_SENDABLE \
    OS_OBJECT_DECL_PROTOCOL(dispatch_source_##name, <OS_OBJECT_CLASS(dispatch_source)>) \
    OS_OBJECT_CLASS_IMPLEMENTS_PROTOCOL(dispatch_source, dispatch_source_##name)
#define DISPATCH_SOURCE_TYPE_DECL(name) __sysroot_dispatch_source_kind(name, )
#define DISPATCH_SOURCE_TYPE_DECL_SWIFT(name, swift_name) \
    __sysroot_dispatch_source_kind(name, DISPATCH_SWIFT_NAME(swift_name))
#else
#define DISPATCH_SOURCE_DECL(name) DISPATCH_DECL(name)
#define DISPATCH_SOURCE_DECL_SWIFT(name, swift_name, protocol_name) DISPATCH_DECL_SWIFT(name, swift_name)
#define DISPATCH_SOURCE_TYPE_DECL(name) \
    DISPATCH_EXPORT const struct dispatch_source_type_s _dispatch_source_type_##name
#define DISPATCH_SOURCE_TYPE_DECL_SWIFT(name, swift_name) DISPATCH_SOURCE_TYPE_DECL(name)
#endif

#endif
