#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFDate.h>
#include <Availability.h>

typedef SInt16 ToggleResults;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    toggleUndefined = 0,
    toggleOK = 1,
    toggleBadField = 2,
    toggleBadDelta = 3,
    toggleBadChar = 4,
    toggleUnknown = 5,
    toggleBadNum = 6,
    toggleOutOfRange = 7,
    toggleErr3 = 7,
    toggleErr4 = 8,
    toggleErr5 = 9
};

enum {
    smallDateBit = 31,
    togChar12HourBit = 30,
    togCharZCycleBit = 29,
    togDelta12HourBit = 28,
    genCdevRangeBit = 27,
    validDateFields = -1,
    maxDateField = 10
};

enum {
    eraMask = 1,
    yearMask = 2,
    monthMask = 4,
    dayMask = 8,
    hourMask = 16,
    minuteMask = 32,
    secondMask = 64,
    dayOfWeekMask = 128,
    dayOfYearMask = 256,
    weekOfYearMask = 512,
    pmMask = 1024,
    dateStdMask = 127
};
typedef SInt8 LongDateField;

enum {
    eraField = 0,
    yearField = 1,
    monthField = 2,
    dayField = 3,
    hourField = 4,
    minuteField = 5,
    secondField = 6,
    dayOfWeekField = 7,
    dayOfYearField = 8,
    weekOfYearField = 9,
    pmField = 10,
    res1Field = 11,
    res2Field = 12,
    res3Field = 13
};
typedef SInt8 DateForm;

enum {
    shortDate = 0,
    longDate = 1,
    abbrevDate = 2
};

enum {
    fatalDateTime = 32768,
    longDateFound = 1,
    leftOverChars = 2,
    sepNotIntlSep = 4,
    fieldOrderNotIntl = 8,
    extraneousStrings = 16,
    tooManySeps = 32,
    sepNotConsistent = 64,
    tokenErr = 33024,
    cantReadUtilities = 33280,
    dateTimeNotFound = 33792,
    dateTimeInvalid = 34816
};
typedef short StringToDateStatus;
typedef StringToDateStatus String2DateStatus;

struct DateCacheRecord {
    short hidden[256];
};
typedef struct DateCacheRecord DateCacheRecord;
typedef DateCacheRecord *DateCachePtr;

struct DateTimeRec {
    short year;
    short month;
    short day;
    short hour;
    short minute;
    short second;
    short dayOfWeek;
};
typedef struct DateTimeRec DateTimeRec;
typedef SInt64 LongDateTime;

#pragma pack(push, 2)
union LongDateCvt {
    SInt64 c;
    struct {
        UInt32 lLow;
        UInt32 lHigh;
    } hl;
};
#pragma pack(pop)
typedef union LongDateCvt LongDateCvt;

union LongDateRec {
    struct {
        short era;
        short year;
        short month;
        short day;
        short hour;
        short minute;
        short second;
        short dayOfWeek;
        short dayOfYear;
        short weekOfYear;
        short pm;
        short res1;
        short res2;
        short res3;
    } ld;
    short list[14];
    struct {
        short eraAlt;
        DateTimeRec oldDate;
    } od;
};
typedef union LongDateRec LongDateRec;
typedef SInt8 DateDelta;

#pragma pack(push, 2)
struct TogglePB {
    long togFlags;
    ResType amChars;
    ResType pmChars;
    long reserved[4];
};
#pragma pack(pop)
typedef struct TogglePB TogglePB;
extern OSStatus UCConvertUTCDateTimeToCFAbsoluteTime(const UTCDateTime *iUTCDate, CFAbsoluteTime *oCFTime) API_AVAILABLE(macos(10.2));
extern OSStatus UCConvertSecondsToCFAbsoluteTime(UInt32 iSeconds, CFAbsoluteTime *oCFTime) API_AVAILABLE(macos(10.2));
extern OSStatus UCConvertLongDateTimeToCFAbsoluteTime(LongDateTime iLongTime, CFAbsoluteTime *oCFTime) API_AVAILABLE(macos(10.2));
extern OSStatus UCConvertCFAbsoluteTimeToUTCDateTime(CFAbsoluteTime iCFTime, UTCDateTime *oUTCDate) API_AVAILABLE(macos(10.2));
extern OSStatus UCConvertCFAbsoluteTimeToSeconds(CFAbsoluteTime iCFTime, UInt32 *oSeconds) API_AVAILABLE(macos(10.2));
extern OSStatus UCConvertCFAbsoluteTimeToLongDateTime(CFAbsoluteTime iCFTime, LongDateTime *oLongDate) API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
