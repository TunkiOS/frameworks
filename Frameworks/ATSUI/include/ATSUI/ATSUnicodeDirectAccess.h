#pragma once
#include <os/availability.h>
#include <ATSUI/ATSUnicodeTypes.h>
#include <AvailabilityMacros.h>

typedef UInt32 ATSUDirectDataSelector;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kATSUDirectDataAdvanceDeltaFixedArray = 0,
    kATSUDirectDataBaselineDeltaFixedArray = 1,
    kATSUDirectDataDeviceDeltaSInt16Array = 2,
    kATSUDirectDataStyleIndexUInt16Array = 3,
    kATSUDirectDataStyleSettingATSUStyleSettingRefArray = 4,
    kATSUDirectDataLayoutRecordATSLayoutRecordVersion1 = 100,
    kATSUDirectDataLayoutRecordATSLayoutRecordCurrent = kATSUDirectDataLayoutRecordATSLayoutRecordVersion1
};
struct LLCStyleInfo;
typedef struct LLCStyleInfo *ATSUStyleSettingRef;

#ifdef __cplusplus
}
#endif
