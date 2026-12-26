/*
 * Dispatch's objects, and what can be done to any of them. See
 * dispatch_object(3).
 *
 * In Objective-C a type is NSObject with the protocol of its kind, and in
 * Swift a class. In C++ it points to a structure derived from its parent's,
 * and in C a function that takes any object takes a transparent union.
 */
#ifndef _SYSROOT_DISPATCH_OBJECT_H
#define _SYSROOT_DISPATCH_OBJECT_H

#include <dispatch/base.h>
#include <sys/qos.h>

OS_ASSUME_NONNULL_BEGIN

/*
 * _SYSROOT_DISPATCH_TYPE(name, parent, swift_parent, swift_name) declares
 * dispatch_name_t: a kind of dispatch_parent_t, or for Swift a class derived
 * from swift_parent. _SYSROOT_DISPATCH_QUEUE_TYPE does the same for a kind
 * of queue, which C does not tell from its parent. In Swift a class has the
 * initializers made for it here, and does not inherit any.
 */
#if OS_OBJECT_SWIFT3
#define _SYSROOT_SENDABLE __attribute__((__swift_attr__("@Sendable")))
#define _SYSROOT_DISPATCH_TYPE(name, parent, swift_parent, swift_name) \
    __attribute__((__swift_name__(swift_name), __swift_attr__("@_hasMissingDesignatedInitializers"))) \
    _SYSROOT_SENDABLE \
    _SYSROOT_OS_CLASS(dispatch_##name, swift_parent) \
    typedef OS_dispatch_##name *dispatch_##name##_t
#define _SYSROOT_DISPATCH_QUEUE_TYPE _SYSROOT_DISPATCH_TYPE

__attribute__((__swift_name__("DispatchObject")))
_SYSROOT_OS_CLASS(dispatch_object, OS_object)
typedef OS_dispatch_object *dispatch_object_t;

#elif OS_OBJECT_USE_OBJC
#define _SYSROOT_DISPATCH_TYPE(name, parent, swift_parent, swift_name) \
    @protocol OS_dispatch_##name <OS_dispatch_##parent> \
    @end \
    typedef NSObject<OS_dispatch_##name> *dispatch_##name##_t
#define _SYSROOT_DISPATCH_QUEUE_TYPE _SYSROOT_DISPATCH_TYPE

_SYSROOT_OS_PROTOCOL(dispatch_object);

#elif defined(__cplusplus)
#define _SYSROOT_DISPATCH_TYPE(name, parent, swift_parent, swift_name) \
    typedef struct dispatch_##name##_s : dispatch_##parent##_s { \
    } *dispatch_##name##_t
#define _SYSROOT_DISPATCH_QUEUE_TYPE _SYSROOT_DISPATCH_TYPE

typedef struct dispatch_object_s {
} *dispatch_object_t;

#else
#define _SYSROOT_DISPATCH_TYPE(name, parent, swift_parent, swift_name) \
    typedef struct dispatch_##name##_s *dispatch_##name##_t
#define _SYSROOT_DISPATCH_QUEUE_TYPE(name, parent, swift_parent, swift_name) \
    typedef dispatch_##parent##_t dispatch_##name##_t

typedef union {
    struct dispatch_queue_s *_queue;
    struct dispatch_queue_attr_s *_attributes;
    struct dispatch_group_s *_group;
    struct dispatch_semaphore_s *_semaphore;
    struct dispatch_source_s *_source;
    struct dispatch_data_s *_data;
    struct dispatch_io_s *_io;
} dispatch_object_t __attribute__((__transparent_union__));
#endif

/* The quality of service of work: how much it matters to the user. */
typedef qos_class_t dispatch_qos_class_t _SYSROOT_DISPATCH_HIDDEN("use DispatchQoS.QoSClass");

/* The type of the blocks that dispatch runs. */
#ifdef __BLOCKS__
typedef void (^dispatch_block_t)(void) _SYSROOT_DISPATCH_HIDDEN("use a function type");
#endif

/* Reference counting, which Objective-C's ARC does itself. */
OS_EXPORT void dispatch_retain(dispatch_object_t object) OS_NOTHROW;
OS_EXPORT void dispatch_release(dispatch_object_t object) OS_NOTHROW;
#if OS_OBJECT_USE_OBJC && !__has_feature(objc_arc)
#define dispatch_retain(object) ((void)[(object) retain])
#define dispatch_release(object) [(object) release]
#endif

/* A pointer kept with an object, and a function that gets it when the
 * object goes away. */
OS_EXPORT void *_Nullable dispatch_get_context(dispatch_object_t object) OS_NOTHROW OS_WARN_RESULT;
OS_EXPORT void dispatch_set_context(dispatch_object_t object, void *_Nullable context) OS_NOTHROW;
OS_EXPORT void dispatch_set_finalizer_f(dispatch_object_t object, dispatch_function_t _Nullable finalizer) OS_NOTHROW;

/* Starting an object that was made inactive, and holding one up: each
 * suspension needs its own resumption. */
OS_EXPORT void dispatch_activate(dispatch_object_t object) OS_NOTHROW OS_SWIFT_NAME(DispatchObject.activate(self:));
OS_EXPORT void dispatch_suspend(dispatch_object_t object) OS_NOTHROW OS_SWIFT_NAME(DispatchObject.suspend(self:));
OS_EXPORT void dispatch_resume(dispatch_object_t object) OS_NOTHROW OS_SWIFT_NAME(DispatchObject.resume(self:));

/* The least quality of service of an inactive queue's or source's work. */
OS_EXPORT void dispatch_set_qos_class_floor(dispatch_object_t object, dispatch_qos_class_t qos_class,
                                            int relative_priority) OS_NOTHROW;

OS_ASSUME_NONNULL_END

#endif
