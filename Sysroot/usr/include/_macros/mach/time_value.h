/* Function-like macros of <mach/time_value.h>. The time values are given by
 * address, and stay normalized: under a million microseconds. */
#ifndef _SYSROOT_MACROS_MACH_TIME_VALUE_H_
#define _SYSROOT_MACROS_MACH_TIME_VALUE_H_

/* Add less than a second, in microseconds, carrying into the seconds. */
#define time_value_add_usec(val, micros) \
    do { \
        (val)->microseconds += (micros); \
        if ((val)->microseconds >= TIME_MICROS_MAX) { \
            (val)->seconds++; \
            (val)->microseconds -= TIME_MICROS_MAX; \
        } \
    } while (0)

/* Add one time value to another. */
#define time_value_add(result, addend) \
    do { \
        (result)->seconds += (addend)->seconds; \
        time_value_add_usec(result, (addend)->microseconds); \
    } while (0)

#endif
