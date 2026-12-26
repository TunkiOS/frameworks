/*
 * Activities: the task that work belongs to, wherever it runs. What is
 * logged in an activity can be found by it. See "Collecting Log Messages in
 * Activities" in Apple's documentation.
 */
#ifndef _SYSROOT_OS_ACTIVITY_H
#define _SYSROOT_OS_ACTIVITY_H

#include <os/object.h>
#include <os/trace_base.h>
#include <stdint.h>

#ifdef __BLOCKS__
typedef void (^os_block_t)(void);
#endif
typedef void (*os_function_t)(void *_Nullable context);

OS_ASSUME_NONNULL_BEGIN

#if OS_OBJECT_USE_OBJC
_SYSROOT_OS_PROTOCOL(os_activity);
#else
typedef struct os_activity_s *os_activity_t;
#endif
typedef uint64_t os_activity_id_t;

/* No activity, and the thread's own. */
_SYSROOT_OS_DATA(struct os_activity_s _os_activity_none)
_SYSROOT_OS_DATA(struct os_activity_s _os_activity_current)
#define OS_ACTIVITY_NONE _SYSROOT_OS_GLOBAL(os_activity_t, _os_activity_none)
#define OS_ACTIVITY_CURRENT _SYSROOT_OS_GLOBAL(os_activity_t, _os_activity_current)

/* Whether a new one leaves out its parent, or is made only if the thread
 * is in none. */
typedef enum __attribute__((__flag_enum__, __enum_extensibility__(open))) : uint32_t {
    OS_ACTIVITY_FLAG_DEFAULT = 0,
    OS_ACTIVITY_FLAG_DETACHED = 1,
    OS_ACTIVITY_FLAG_IF_NONE_PRESENT = 2
} os_activity_flag_t;

/* A new activity. The description is a string literal. */
OS_EXPORT OS_OBJECT_RETURNS_RETAINED os_activity_t _os_activity_create(void *image, const char *description,
                                                                       os_activity_t parent, os_activity_flag_t flags)
    OS_NOTHROW;
#define os_activity_create(description, parent, flags) \
    _os_activity_create(&__dso_handle, ("" description), (parent), (flags))

/* Runs a function in an activity. */
OS_EXPORT void os_activity_apply_f(os_activity_t activity, void *context, os_function_t function) OS_NOTHROW;

/* Puts the rest of a scope in an activity. */
typedef struct os_activity_scope_state_s {
    uint64_t opaque[2];
} *os_activity_scope_state_t;
OS_EXPORT void os_activity_scope_enter(os_activity_t activity, os_activity_scope_state_t state) OS_NOTHROW;
OS_EXPORT void os_activity_scope_leave(os_activity_scope_state_t state) OS_NOTHROW;

/* An activity's number, and its parent's. */
OS_EXPORT os_activity_id_t os_activity_get_identifier(os_activity_t activity, os_activity_id_t *_Nullable parent) OS_NOTHROW;

OS_ASSUME_NONNULL_END

/* Runs a block in an activity. */
#ifdef __BLOCKS__
OS_EXPORT void os_activity_apply(os_activity_t _Nonnull activity, os_block_t OS_NOESCAPE block) OS_NOTHROW;
#endif

#endif
