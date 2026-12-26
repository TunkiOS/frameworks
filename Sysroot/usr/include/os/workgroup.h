/*
 * Workgroups: threads that work together towards a deadline, which the
 * scheduler then treats as one, such as those that make a buffer of audio.
 * See "Workgroups" in Apple's documentation. Functions that return an int
 * give 0 or an errno value; times are mach_absolute_time()'s.
 */
#ifndef _SYSROOT_OS_WORKGROUP_H
#define _SYSROOT_OS_WORKGROUP_H

#include <mach/port.h>
#include <os/object.h>
#include <stdbool.h>
#include <stdint.h>

OS_ASSUME_NONNULL_BEGIN

/*
 * The object, and two kinds of it: one for work that repeats, and one for
 * work in parallel. In Objective-C all are classes, and a kind's type is a
 * workgroup that has the kind's protocol. Swift has its own names for the
 * functions, or methods in the os overlay.
 */
#if OS_OBJECT_USE_OBJC
#define OS_WORKGROUP_RETURNS_RETAINED OS_OBJECT_RETURNS_RETAINED
#define _SYSROOT_WORKGROUP_KIND(name, swift_class, swift_protocol) \
    __attribute__((__swift_name__(swift_protocol))) \
    @protocol OS_##name \
    @end \
    __attribute__((__swift_name__(swift_class))) \
    _SYSROOT_OS_CLASS(name, OS_os_workgroup <OS_##name>) \
    typedef OS_os_workgroup<OS_##name> *name##_t

__attribute__((__swift_name__("WorkGroup")))
_SYSROOT_OS_CLASS(os_workgroup, OS_object)
typedef OS_os_workgroup *os_workgroup_t;
_SYSROOT_WORKGROUP_KIND(os_workgroup_interval, "WorkGroupInterval", "Repeatable");
_SYSROOT_WORKGROUP_KIND(os_workgroup_parallel, "WorkGroupParallel", "Parallelizable");
#else
#define OS_WORKGROUP_RETURNS_RETAINED
OS_OBJECT_DECL_CLASS(os_workgroup);
typedef os_workgroup_t os_workgroup_interval_t;
typedef os_workgroup_t os_workgroup_parallel_t;
#endif

#define _SYSROOT_WORKGROUP_PRIVATE __attribute__((__swift_private__))

/* What a new workgroup is to be like: a signature that says it was set up,
 * and room. */
typedef struct os_workgroup_attr_opaque_s {
    uint32_t sig;
    char opaque[60];
} os_workgroup_attr_s, *os_workgroup_attr_t;
#define OS_WORKGROUP_ATTR_INITIALIZER_DEFAULT {.sig = 0x2fa863b4}

/* What a thread got when it joined, to leave with; and the data of one
 * interval, all optional. The library fills both in. */
typedef struct os_workgroup_join_token_opaque_s {
    uint32_t sig;
    char opaque[36];
} os_workgroup_join_token_s __attribute__((__swift_name__("__os_workgroup_join_token_s"))),
    *os_workgroup_join_token_t __attribute__((__swift_name__("__os_workgroup_join_token_t")));
typedef struct os_workgroup_interval_data_opaque_s {
    uint32_t sig;
    char opaque[56];
} os_workgroup_interval_data_s, *os_workgroup_interval_data_t;
#define OS_WORKGROUP_INTERVAL_DATA_INITIALIZER {.sig = 0x52a74c4d}

/* Options that nothing defines yet. */
typedef struct os_workgroup_max_parallel_threads_attr_s os_workgroup_mpt_attr_s, *os_workgroup_mpt_attr_t;

/* A workgroup of a port from another process, of another workgroup, and for
 * parallel work; and the port to send. */
OS_EXPORT OS_WORKGROUP_RETURNS_RETAINED os_workgroup_t _Nullable
os_workgroup_create_with_port(const char *_Nullable name, mach_port_t port)
    OS_SWIFT_NAME(WorkGroup.init(__name:port:));
OS_EXPORT OS_WORKGROUP_RETURNS_RETAINED os_workgroup_t _Nullable
os_workgroup_create_with_workgroup(const char *_Nullable name, os_workgroup_t workgroup) _SYSROOT_WORKGROUP_PRIVATE;
OS_EXPORT OS_WORKGROUP_RETURNS_RETAINED os_workgroup_parallel_t _Nullable
os_workgroup_parallel_create(const char *_Nullable name, os_workgroup_attr_t _Nullable attributes)
    OS_SWIFT_NAME(WorkGroupParallel.init(__name:attr:));
OS_EXPORT int os_workgroup_copy_port(os_workgroup_t workgroup, mach_port_t *port) _SYSROOT_WORKGROUP_PRIVATE;

/* Putting the calling thread in, and taking it out. */
OS_EXPORT int os_workgroup_join(os_workgroup_t workgroup, os_workgroup_join_token_t token)
    OS_WARN_RESULT _SYSROOT_WORKGROUP_PRIVATE;
OS_EXPORT void os_workgroup_leave(os_workgroup_t workgroup, os_workgroup_join_token_t token) _SYSROOT_WORKGROUP_PRIVATE;

/* A mark for its threads to see that the work is off. */
OS_EXPORT void os_workgroup_cancel(os_workgroup_t workgroup) _SYSROOT_WORKGROUP_PRIVATE;
OS_EXPORT bool os_workgroup_testcancel(os_workgroup_t workgroup) _SYSROOT_WORKGROUP_PRIVATE;

/* How many threads are of use at most. */
OS_EXPORT int os_workgroup_max_parallel_threads(os_workgroup_t workgroup, os_workgroup_mpt_attr_t _Nullable attributes)
    _SYSROOT_WORKGROUP_PRIVATE;

/* Memory its threads share, each with an index below max_workers. */
typedef uint32_t os_workgroup_index;
typedef void (*os_workgroup_working_arena_destructor_t)(void *_Nullable arena);
OS_EXPORT int os_workgroup_set_working_arena(os_workgroup_t workgroup, void *_Nullable arena, uint32_t max_workers,
                                             os_workgroup_working_arena_destructor_t destructor)
    _SYSROOT_WORKGROUP_PRIVATE;
OS_EXPORT void *_Nullable os_workgroup_get_working_arena(os_workgroup_t workgroup, os_workgroup_index *_Nullable index)
    _SYSROOT_WORKGROUP_PRIVATE;

/* The clock a repeating workgroup's times are of: mach_absolute_time()'s. */
typedef enum : uint32_t {
    OS_CLOCK_MACH_ABSOLUTE_TIME = 32,
} os_clockid_t;

/* One round of work that repeats, by a thread that joined. */
OS_EXPORT int os_workgroup_interval_start(os_workgroup_interval_t workgroup, uint64_t start, uint64_t deadline,
                                          os_workgroup_interval_data_t _Nullable data) _SYSROOT_WORKGROUP_PRIVATE;
OS_EXPORT int os_workgroup_interval_update(os_workgroup_interval_t workgroup, uint64_t deadline,
                                           os_workgroup_interval_data_t _Nullable data) _SYSROOT_WORKGROUP_PRIVATE;
OS_EXPORT int os_workgroup_interval_finish(os_workgroup_interval_t workgroup,
                                           os_workgroup_interval_data_t _Nullable data) _SYSROOT_WORKGROUP_PRIVATE;

OS_ASSUME_NONNULL_END

#endif
