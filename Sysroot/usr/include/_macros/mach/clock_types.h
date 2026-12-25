/* Function-like macros of <mach/clock_types.h>: arithmetic on
 * mach_timespec_t values, given by address, and a check of alarm types. */
#ifndef _SYSROOT_MACROS_MACH_CLOCK_TYPES_H_
#define _SYSROOT_MACROS_MACH_CLOCK_TYPES_H_

/* Whether the nanoseconds are outside one second. */
#define BAD_MACH_TIMESPEC(t) \
    ((t)->tv_nsec < 0 || (t)->tv_nsec >= (clock_res_t)NSEC_PER_SEC)

/* Positive when t1 is the later, negative when t2 is, zero when equal: the
 * difference in nanoseconds within one second, a whole second's worth beyond. */
#define CMP_MACH_TIMESPEC(t1, t2) \
    ((t1)->tv_sec != (t2)->tv_sec \
        ? ((t1)->tv_sec > (t2)->tv_sec ? (clock_res_t)NSEC_PER_SEC : -(clock_res_t)NSEC_PER_SEC) \
        : (t1)->tv_nsec - (t2)->tv_nsec)

/* Add t2 to t1, or take it away, carrying between the two fields. */
#define ADD_MACH_TIMESPEC(t1, t2) \
    do { \
        (t1)->tv_sec += (t2)->tv_sec; \
        (t1)->tv_nsec += (t2)->tv_nsec; \
        if ((t1)->tv_nsec >= (clock_res_t)NSEC_PER_SEC) { \
            (t1)->tv_sec++; \
            (t1)->tv_nsec -= (clock_res_t)NSEC_PER_SEC; \
        } \
    } while (0)
#define SUB_MACH_TIMESPEC(t1, t2) \
    do { \
        (t1)->tv_sec -= (t2)->tv_sec; \
        (t1)->tv_nsec -= (t2)->tv_nsec; \
        if ((t1)->tv_nsec < 0) { \
            (t1)->tv_sec--; \
            (t1)->tv_nsec += (clock_res_t)NSEC_PER_SEC; \
        } \
    } while (0)

/* Whether an alarm type has bits other than absolute or relative. */
#define BAD_ALRMTYPE(t) (((t) & ~TIME_RELATIVE) != 0)

#endif
