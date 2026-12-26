/* Moments to wait until, on the machine's clock or the calendar's. See
 * dispatch_time(3). */
#ifndef _SYSROOT_DISPATCH_TIME_H
#define _SYSROOT_DISPATCH_TIME_H

#include <_darwin/timespec.h>
#include <dispatch/base.h>
#include <stdint.h>

/* A count whose meaning is the library's own. */
typedef uint64_t dispatch_time_t;
#define DISPATCH_TIME_NOW 0ull
#define DISPATCH_TIME_FOREVER (~0ull)
enum {
    DISPATCH_WALLTIME_NOW OS_SWIFT_UNAVAILABLE("use DispatchWallTime.now()") = ~1ull
};

/* Nanoseconds in longer units, and in seconds the shorter ones. */
#define NSEC_PER_USEC 1000ull
#define NSEC_PER_MSEC 1000000ull
#define NSEC_PER_SEC 1000000000ull
#define USEC_PER_SEC 1000000ull

/* The moment "delta" nanoseconds after another. The second starts from a
 * time of the calendar, or from now if there is none. */
OS_EXPORT dispatch_time_t dispatch_time(dispatch_time_t when, int64_t delta)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;
OS_EXPORT dispatch_time_t dispatch_walltime(const struct timespec *_Nullable when, int64_t delta)
    OS_NOTHROW OS_WARN_RESULT _SYSROOT_DISPATCH_PRIVATE;

#endif
