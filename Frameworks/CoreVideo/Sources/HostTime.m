// The clock that the times of pictures are counted with.
#import "Internal.h"
#import <mach/mach_time.h>

uint64_t CVGetCurrentHostTime(void) { return mach_absolute_time(); }

double CVGetHostClockFrequency(void) {
    static double frequency;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        mach_timebase_info_data_t base = {1, 1};
        mach_timebase_info(&base);
        frequency = 1e9 * base.denom / base.numer;
    });
    return frequency;
}

uint32_t CVGetHostClockMinimumTimeDelta(void) { return 1; }
