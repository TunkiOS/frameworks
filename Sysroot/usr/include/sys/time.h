/* The time of day, interval timers and the times of files. POSIX
 * <sys/time.h>; see gettimeofday(2), getitimer(2) and utimes(2). */
#ifndef _SYSROOT_SYS_TIME_H
#define _SYSROOT_SYS_TIME_H

#include <_darwin/fdset.h>
#include <_darwin/timespec.h>
#include <_darwin/timeval.h>
#include <sys/select.h>
#include <time.h>

struct itimerval {
    struct timeval it_interval;
    struct timeval it_value;
};

/* gettimeofday(2) still takes one; a program should pass a null pointer. */
struct timezone {
    int tz_minuteswest;
    int tz_dsttime;
};

/* The timers of getitimer(2), by the time each one counts. */
#define ITIMER_REAL 0
#define ITIMER_VIRTUAL 1
#define ITIMER_PROF 2

/* Between struct timeval and struct timespec. */
#define TIMEVAL_TO_TIMESPEC(from, to) \
    do { \
        (to)->tv_sec = (from)->tv_sec; \
        (to)->tv_nsec = 1000 * (from)->tv_usec; \
    } while (0)
#define TIMESPEC_TO_TIMEVAL(to, from) \
    do { \
        (to)->tv_sec = (from)->tv_sec; \
        (to)->tv_usec = (__darwin_suseconds_t)((from)->tv_nsec / 1000); \
    } while (0)

/* Arithmetic on struct timeval, as timeradd(3) describes. The operands are
 * normalized: tv_usec is from 0 to 999999. */
#define timerclear(time) ((void)((time)->tv_sec = 0, (time)->tv_usec = 0))
#define timerisset(time) ((time)->tv_sec != 0 || (time)->tv_usec != 0)
#define timercmp(left, right, compare) \
    ((left)->tv_sec != (right)->tv_sec ? (left)->tv_sec compare (right)->tv_sec \
                                       : (left)->tv_usec compare (right)->tv_usec)
#define timeradd(left, right, sum) \
    do { \
        __darwin_suseconds_t _sysroot_usec = (left)->tv_usec + (right)->tv_usec; \
        (sum)->tv_sec = (left)->tv_sec + (right)->tv_sec + _sysroot_usec / 1000000; \
        (sum)->tv_usec = _sysroot_usec % 1000000; \
    } while (0)
#define timersub(left, right, difference) \
    do { \
        __darwin_suseconds_t _sysroot_usec = (left)->tv_usec - (right)->tv_usec; \
        (difference)->tv_sec = (left)->tv_sec - (right)->tv_sec - (_sysroot_usec < 0); \
        (difference)->tv_usec = _sysroot_usec < 0 ? _sysroot_usec + 1000000 : _sysroot_usec; \
    } while (0)

__BEGIN_DECLS

int gettimeofday(struct timeval *_SYSROOT_RESTRICT, void *_SYSROOT_RESTRICT);
int settimeofday(const struct timeval *, const struct timezone *);
int adjtime(const struct timeval *, struct timeval *);

int getitimer(int, struct itimerval *);
int setitimer(int, const struct itimerval *_SYSROOT_RESTRICT, struct itimerval *_SYSROOT_RESTRICT);

int utimes(const char *, const struct timeval *);
int futimes(int, const struct timeval *);
int lutimes(const char *, const struct timeval *);

__END_DECLS

#endif
