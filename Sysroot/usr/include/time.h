/* Dates and clocks: C11 7.27, ctime(3), strftime(3), clock_gettime(3),
 * nanosleep(2). */
#ifndef _SYSROOT_TIME_H
#define _SYSROOT_TIME_H

#include <_darwin/timespec.h>
#include <_darwin/types.h>
#define __need_NULL
#include <stddef.h>

typedef __darwin_size_t size_t;
typedef __darwin_time_t time_t;
typedef __darwin_clock_t clock_t;

/* The ticks of clock() in a second. */
#define CLOCKS_PER_SEC ((clock_t)1000000)

/* A date by the calendar. */
struct tm {
    int tm_sec;
    int tm_min;
    int tm_hour;
    int tm_mday; /* from 1 */
    int tm_mon;  /* from 0 */
    int tm_year; /* since 1900 */
    int tm_wday; /* from Sunday, 0 */
    int tm_yday; /* from 0 */
    int tm_isdst;
    long tm_gmtoff; /* seconds east of UTC */
    char *tm_zone;
};

#define _SYSROOT_CLOCK(name) __attribute__((swift_name(#name)))

/* Clocks. Those with RAW in the name are not adjusted, and UPTIME stops
 * while the system sleeps. */
typedef enum {
    _CLOCK_REALTIME _SYSROOT_CLOCK(CLOCK_REALTIME) = 0,
    _CLOCK_MONOTONIC _SYSROOT_CLOCK(CLOCK_MONOTONIC) = 6,
    _CLOCK_MONOTONIC_RAW _SYSROOT_CLOCK(CLOCK_MONOTONIC_RAW) = 4,
    _CLOCK_MONOTONIC_RAW_APPROX _SYSROOT_CLOCK(CLOCK_MONOTONIC_RAW_APPROX) = 5,
    _CLOCK_UPTIME_RAW _SYSROOT_CLOCK(CLOCK_UPTIME_RAW) = 8,
    _CLOCK_UPTIME_RAW_APPROX _SYSROOT_CLOCK(CLOCK_UPTIME_RAW_APPROX) = 9,
    _CLOCK_PROCESS_CPUTIME_ID _SYSROOT_CLOCK(CLOCK_PROCESS_CPUTIME_ID) = 12,
    _CLOCK_THREAD_CPUTIME_ID _SYSROOT_CLOCK(CLOCK_THREAD_CPUTIME_ID) = 16
} clockid_t;

/* The public names are macros, which programs test for with #ifdef. Swift
 * does not see such a macro, so it has the name from the enumerator. */
#define CLOCK_REALTIME _CLOCK_REALTIME
#define CLOCK_MONOTONIC _CLOCK_MONOTONIC
#define CLOCK_MONOTONIC_RAW _CLOCK_MONOTONIC_RAW
#define CLOCK_MONOTONIC_RAW_APPROX _CLOCK_MONOTONIC_RAW_APPROX
#define CLOCK_UPTIME_RAW _CLOCK_UPTIME_RAW
#define CLOCK_UPTIME_RAW_APPROX _CLOCK_UPTIME_RAW_APPROX
#define CLOCK_PROCESS_CPUTIME_ID _CLOCK_PROCESS_CPUTIME_ID
#define CLOCK_THREAD_CPUTIME_ID _CLOCK_THREAD_CPUTIME_ID

/* timespec_get's base. */
#define TIME_UTC 1

__BEGIN_DECLS

/* The clocks. */
time_t time(time_t *result);
clock_t clock(void);
int timespec_get(struct timespec *result, int base);
int clock_gettime(clockid_t clock, struct timespec *result);
int clock_settime(clockid_t clock, const struct timespec *value);
int clock_getres(clockid_t clock, struct timespec *result);
__uint64_t clock_gettime_nsec_np(clockid_t clock);
int nanosleep(const struct timespec *interval, struct timespec *left);

/* Seconds and calendar dates. */
double difftime(time_t later, time_t earlier);
struct tm *gmtime(const time_t *seconds);
struct tm *gmtime_r(const time_t *_SYSROOT_RESTRICT seconds, struct tm *_SYSROOT_RESTRICT date);
struct tm *localtime(const time_t *seconds);
struct tm *localtime_r(const time_t *_SYSROOT_RESTRICT seconds, struct tm *_SYSROOT_RESTRICT date);
time_t mktime(struct tm *date);
time_t timegm(struct tm *const date);
time_t timelocal(struct tm *const date);

/* Dates as text. */
char *asctime(const struct tm *date);
char *asctime_r(const struct tm *_SYSROOT_RESTRICT date, char *_SYSROOT_RESTRICT text);
char *ctime(const time_t *seconds);
char *ctime_r(const time_t *seconds, char *text);
size_t strftime(char *_SYSROOT_RESTRICT text, size_t size, const char *_SYSROOT_RESTRICT format, const struct tm *_SYSROOT_RESTRICT date);
char *strptime(const char *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, struct tm *_SYSROOT_RESTRICT date);

/* The time zone, from TZ or the system's setting. */
extern char *tzname[];
extern long timezone;
extern int daylight;
void tzset(void);

__END_DECLS

#endif
