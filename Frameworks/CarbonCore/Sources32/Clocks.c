// DriverServices.h's clock and the two words its times travel in, which a
// Swift export can't take. A tick of the clock is a nanosecond here, so a time
// and its nanoseconds are one number.
#if !defined(__APPLE__) && !defined(__LP64__)
#include "ClassicTypes.h"
#include <time.h>

// CarbonCorePrivate's arithmetic, through Durations.swift.
extern SInt32 CarbonCoreDurationOfNanoseconds(UInt64 nanoseconds);
extern UInt64 CarbonCoreNanosecondsOfDuration(SInt32 duration);

static UInt64 number(UnsignedWide wide) { return (UInt64)wide.hi << 32 | wide.lo; }
static UnsignedWide wide(UInt64 number) {
    UnsignedWide result = { .hi = (UInt32)(number >> 32), .lo = (UInt32)number };
    return result;
}
static UnsignedWide difference(UInt64 a, UInt64 b) { return wide(a > b ? a - b : 0); }

/// The time since the machine started.
AbsoluteTime UpTime(void) {
    struct timespec now;
    clock_gettime(CLOCK_MONOTONIC, &now);
    return wide((UInt64)now.tv_sec * 1000000000u + (UInt64)now.tv_nsec);
}

/// A time as nanoseconds, and nanoseconds as a time.
Nanoseconds AbsoluteToNanoseconds(AbsoluteTime time) { return time; }
AbsoluteTime NanosecondsToAbsolute(Nanoseconds nanoseconds) { return nanoseconds; }

/// Times and nanoseconds as durations: microseconds below 0, milliseconds above.
Duration AbsoluteToDuration(AbsoluteTime time) { return CarbonCoreDurationOfNanoseconds(number(time)); }
Duration NanosecondsToDuration(Nanoseconds nanoseconds) { return CarbonCoreDurationOfNanoseconds(number(nanoseconds)); }

/// Durations as times and as nanoseconds.
AbsoluteTime DurationToAbsolute(Duration duration) { return wide(CarbonCoreNanosecondsOfDuration(duration)); }
Nanoseconds DurationToNanoseconds(Duration duration) { return wide(CarbonCoreNanosecondsOfDuration(duration)); }

/// A time later by another, by nanoseconds or by a duration.
AbsoluteTime AddAbsoluteToAbsolute(AbsoluteTime a, AbsoluteTime b) { return wide(number(a) + number(b)); }
AbsoluteTime AddNanosecondsToAbsolute(Nanoseconds nanoseconds, AbsoluteTime time) { return AddAbsoluteToAbsolute(nanoseconds, time); }
AbsoluteTime AddDurationToAbsolute(Duration duration, AbsoluteTime time) { return AddAbsoluteToAbsolute(DurationToAbsolute(duration), time); }

/// A time earlier by another, by nanoseconds or by a duration, or 0.
AbsoluteTime SubAbsoluteFromAbsolute(AbsoluteTime a, AbsoluteTime b) { return difference(number(a), number(b)); }
AbsoluteTime SubNanosecondsFromAbsolute(Nanoseconds nanoseconds, AbsoluteTime time) { return difference(number(time), number(nanoseconds)); }
AbsoluteTime SubDurationFromAbsolute(Duration duration, AbsoluteTime time) { return SubNanosecondsFromAbsolute(DurationToNanoseconds(duration), time); }

/// What there is from the second time to the first, or 0.
Nanoseconds AbsoluteDeltaToNanoseconds(AbsoluteTime a, AbsoluteTime b) { return difference(number(a), number(b)); }
Duration AbsoluteDeltaToDuration(AbsoluteTime a, AbsoluteTime b) { return AbsoluteToDuration(difference(number(a), number(b))); }
#endif
