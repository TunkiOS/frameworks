#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#define kABMultiValueMask 0x100

#ifdef __cplusplus
extern "C" {
#endif

enum _ABPropertyType {
    kABErrorInProperty = 0,
    kABStringProperty = 1,
    kABIntegerProperty = 2,
    kABRealProperty = 3,
    kABDateProperty = 4,
    kABArrayProperty = 5,
    kABDictionaryProperty = 6,
    kABDataProperty = 7,
    kABDateComponentsProperty = 8,
    kABMultiStringProperty = 256 | kABStringProperty,
    kABMultiIntegerProperty = 256 | kABIntegerProperty,
    kABMultiRealProperty = 256 | kABRealProperty,
    kABMultiDateProperty = 256 | kABDateProperty,
    kABMultiArrayProperty = 256 | kABArrayProperty,
    kABMultiDictionaryProperty = 256 | kABDictionaryProperty,
    kABMultiDataProperty = 256 | kABDataProperty,
    kABMultiDateComponentsProperty = 256 | kABDateComponentsProperty
};
typedef CFIndex ABPropertyType;

enum _ABSearchComparison {
    kABEqual,
    kABNotEqual,
    kABLessThan,
    kABLessThanOrEqual,
    kABGreaterThan,
    kABGreaterThanOrEqual,
    kABEqualCaseInsensitive,
    kABContainsSubString,
    kABContainsSubStringCaseInsensitive,
    kABPrefixMatch,
    kABPrefixMatchCaseInsensitive,
    kABBitsInBitFieldMatch,
    kABDoesNotContainSubString,
    kABDoesNotContainSubStringCaseInsensitive,
    kABNotEqualCaseInsensitive,
    kABSuffixMatch,
    kABSuffixMatchCaseInsensitive,
    kABWithinIntervalAroundToday,
    kABWithinIntervalAroundTodayYearless,
    kABNotWithinIntervalAroundToday,
    kABNotWithinIntervalAroundTodayYearless,
    kABWithinIntervalFromToday,
    kABWithinIntervalFromTodayYearless,
    kABNotWithinIntervalFromToday,
    kABNotWithinIntervalFromTodayYearless
};
typedef CFIndex ABSearchComparison;

enum _ABSearchConjunction {
    kABSearchAnd,
    kABSearchOr
};
typedef CFIndex ABSearchConjunction;

#ifdef __cplusplus
}
#endif
