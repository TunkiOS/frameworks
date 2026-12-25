/* Function-like macros of <sys/time.h>: arithmetic on struct timeval and
 * conversion to and from struct timespec. */
#ifndef _SYSROOT_MACROS_SYS_TIME_H_
#define _SYSROOT_MACROS_SYS_TIME_H_

/* Convert the time at one pointer into the other. Microseconds are all a
 * struct timeval keeps. */
#define TIMEVAL_TO_TIMESPEC(tv, ts) \
    do { \
        (ts)->tv_sec = (tv)->tv_sec; \
        (ts)->tv_nsec = (tv)->tv_usec * 1000; \
    } while (0)
#define TIMESPEC_TO_TIMEVAL(tv, ts) \
    do { \
        (tv)->tv_sec = (ts)->tv_sec; \
        (tv)->tv_usec = (__darwin_suseconds_t)((ts)->tv_nsec / 1000); \
    } while (0)

/* Set a time to zero; ask whether it is anything else. */
#define timerclear(tvp) ((void)((tvp)->tv_sec = 0, (tvp)->tv_usec = 0))
#define timerisset(tvp) ((tvp)->tv_sec != 0 || (tvp)->tv_usec != 0)

/* Compare two times with the operator cmp: the seconds decide unless they
 * are equal. */
#define timercmp(tvp, uvp, cmp) \
    ((tvp)->tv_sec != (uvp)->tv_sec \
     ? (tvp)->tv_sec cmp (uvp)->tv_sec : (tvp)->tv_usec cmp (uvp)->tv_usec)
#define timevalcmp(l, r, cmp) timercmp(l, r, cmp)

/* Store the sum, or the difference, of the first two times in the third,
 * which may be one of them. The microseconds stay within a second. */
#define timeradd(tvp, uvp, vvp) \
    do { \
        int __sysroot_carry; \
        (vvp)->tv_usec = (tvp)->tv_usec + (uvp)->tv_usec; \
        __sysroot_carry = (vvp)->tv_usec >= 1000000; \
        if (__sysroot_carry) \
            (vvp)->tv_usec -= 1000000; \
        (vvp)->tv_sec = (tvp)->tv_sec + (uvp)->tv_sec + __sysroot_carry; \
    } while (0)
#define timersub(tvp, uvp, vvp) \
    do { \
        int __sysroot_borrow; \
        (vvp)->tv_usec = (tvp)->tv_usec - (uvp)->tv_usec; \
        __sysroot_borrow = (vvp)->tv_usec < 0; \
        if (__sysroot_borrow) \
            (vvp)->tv_usec += 1000000; \
        (vvp)->tv_sec = (tvp)->tv_sec - (uvp)->tv_sec - __sysroot_borrow; \
    } while (0)

#endif
