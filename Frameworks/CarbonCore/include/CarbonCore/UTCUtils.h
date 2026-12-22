#pragma once
#include <os/availability.h>
#include <CarbonCore/MacErrors.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.4)) {
    kUTCDefaultOptions = 0
};

#pragma pack(push, 2)
struct UTCDateTime {
    UInt16 highSeconds;
    UInt32 lowSeconds;
    UInt16 fraction;
};
#pragma pack(pop)
typedef struct UTCDateTime UTCDateTime;
typedef UTCDateTime *UTCDateTimePtr;
typedef UTCDateTimePtr *UTCDateTimeHandle;

#pragma pack(push, 2)
struct LocalDateTime {
    UInt16 highSeconds;
    UInt32 lowSeconds;
    UInt16 fraction;
};
#pragma pack(pop)
typedef struct LocalDateTime LocalDateTime;
typedef LocalDateTime *LocalDateTimePtr;
typedef LocalDateTimePtr *LocalDateTimeHandle;

#ifdef __cplusplus
}
#endif
