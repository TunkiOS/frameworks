/*
 * Activities: work the system starts at a good time, when the machine is
 * idle or on power, say. See xpc_activity_register(3). The criteria are a
 * dictionary with the keys below.
 */
#ifndef _SYSROOT_XPC_ACTIVITY_H
#define _SYSROOT_XPC_ACTIVITY_H

#include <xpc/base.h>

OS_ASSUME_NONNULL_BEGIN

_SYSROOT_XPC_TYPE(activity)
#define XPC_TYPE_ACTIVITY (&_xpc_type_activity)

/* When: the seconds between two times, whether there is more than one, the
 * seconds before the first, and how many more the system may take. */
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_INTERVAL)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_REPEATING)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_DELAY)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_GRACE_PERIOD)

/* Lengths of time in seconds. */
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_1_MIN)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_5_MIN)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_15_MIN)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_30_MIN)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_1_HOUR)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_4_HOURS)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_8_HOURS)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_1_DAY)
_SYSROOT_OS_DATA(const int64_t XPC_ACTIVITY_INTERVAL_7_DAYS)

/* How much it matters, and its two values: work nobody waits for, and work
 * somebody asked for. */
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_PRIORITY)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_PRIORITY_MAINTENANCE)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_PRIORITY_UTILITY)

/* Booleans: whether it may run on the battery, needs the screen to be off,
 * and keeps the machine awake. The last two are of no effect any more. */
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_ALLOW_BATTERY)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_REQUIRE_SCREEN_SLEEP)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_PREVENT_DEVICE_SLEEP)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_REQUIRE_BATTERY_LEVEL)
_SYSROOT_OS_DATA(const char *const XPC_ACTIVITY_REQUIRE_HDD_SPINNING)

/* Where an activity is: just registered, or found again by a job that
 * launchd started; waiting; running; put off by itself; still running after
 * its handler returned; and done. The process sets the last three. */
enum {
    XPC_ACTIVITY_STATE_CHECK_IN = 0,
    XPC_ACTIVITY_STATE_WAIT = 1,
    XPC_ACTIVITY_STATE_RUN = 2,
    XPC_ACTIVITY_STATE_DEFER = 3,
    XPC_ACTIVITY_STATE_CONTINUE = 4,
    XPC_ACTIVITY_STATE_DONE = 5
};
typedef long xpc_activity_state_t;
OS_EXPORT xpc_activity_state_t xpc_activity_get_state(xpc_activity_t activity) OS_WARN_RESULT;
OS_EXPORT bool xpc_activity_set_state(xpc_activity_t activity, xpc_activity_state_t state) OS_WARN_RESULT;

/* Registers one by a name that is unique in the program, with its criteria,
 * or with XPC_ACTIVITY_CHECK_IN for those it has already; and forgets it. */
_SYSROOT_OS_DATA(const xpc_object_t XPC_ACTIVITY_CHECK_IN)
#ifdef __BLOCKS__
typedef void (^xpc_activity_handler_t)(xpc_activity_t activity);
OS_EXPORT void xpc_activity_register(const char *identifier, xpc_object_t criteria, xpc_activity_handler_t handler);
#endif
OS_EXPORT void xpc_activity_unregister(const char *identifier);

/* Its criteria, and whether the conditions no longer hold, so that it had
 * better stop and defer the rest. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t _Nullable xpc_activity_copy_criteria(xpc_activity_t activity)
    OS_WARN_RESULT;
OS_EXPORT void xpc_activity_set_criteria(xpc_activity_t activity, xpc_object_t criteria);
OS_EXPORT bool xpc_activity_should_defer(xpc_activity_t activity) OS_WARN_RESULT;

OS_ASSUME_NONNULL_END

#endif
